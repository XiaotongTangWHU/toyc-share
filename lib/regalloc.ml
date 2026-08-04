(* lib/regalloc.ml — coherent constrained register allocation
   Pipeline:
   - CFG + liveness + interference graph.
   - K-color greedy coloring with copy preferences.
   - Spill selection when no color < K.
   - IR rewrite with explicit spill load/store temps.
   - Iterate a bounded number of rounds, then compact temp ids.
*)

let debug = false

let dprintf fmt =
  if debug then Printf.eprintf fmt else Printf.ifprintf stderr fmt

type block = {
  id : int;
  instrs : Ir.ir_instr list;
  preds : int list;
  succs : int list;
}

type cfg = {
  blocks : block list;
  entry : int;
}

let add_set x xs = if List.mem x xs then xs else x :: xs
let union_set a b = List.fold_left (fun acc x -> add_set x acc) a b
let diff_set a b = List.filter (fun x -> not (List.mem x b)) a
let norm_set xs = List.sort_uniq compare xs

let k_colors = 14

let uses_of_instr = function
  | Ir.IrConst _ -> []
  | Ir.IrCopy (_, s) -> [s]
  | Ir.IrBinop (_, _, a, b) -> [a; b]
  | Ir.IrUnop (_, _, s) -> [s]
  | Ir.IrLoad _ -> []
  | Ir.IrStore (_, t) -> [t]
  | Ir.IrBeqz (t, _) -> [t]
  | Ir.IrBnez (t, _) -> [t]
  | Ir.IrCall (_, _, args) -> args
  | Ir.IrReturn (Some t) -> [t]
  | _ -> []

let def_of_instr = function
  | Ir.IrConst (t, _) -> Some t
  | Ir.IrCopy (t, _) -> Some t
  | Ir.IrBinop (t, _, _, _) -> Some t
  | Ir.IrUnop (t, _, _) -> Some t
  | Ir.IrLoad (t, _) -> Some t
  | Ir.IrCall (Some t, _, _) -> Some t
  | _ -> None

let is_jump = function
  | Ir.IrJump _ | Ir.IrBeqz _ | Ir.IrBnez _ -> true
  | _ -> false

let is_return = function
  | Ir.IrReturn _ -> true
  | _ -> false

let build_blocks (instrs : Ir.ir_instr list) : block list =
  let rec split acc current =
    match current with
    | [] -> List.rev acc
    | Ir.IrLabel _ as lbl :: rest ->
        let block_id = List.length acc in
        let body, rest' = collect rest [lbl] in
        split ({ id = block_id; instrs = body; preds = []; succs = [] } :: acc) rest'
    | _ ->
        let block_id = List.length acc in
        let body, rest' = collect current [] in
        split ({ id = block_id; instrs = body; preds = []; succs = [] } :: acc) rest'
  and collect instrs body =
    match instrs with
    | [] -> (List.rev body, [])
    | Ir.IrLabel _ as instr :: rest -> (List.rev body, instr :: rest)
    | instr :: rest ->
        if is_jump instr then (List.rev (instr :: body), rest)
        else collect rest (instr :: body)
  in
  match instrs with
  | [] -> []
  | _ -> split [] instrs

let build_cfg (instrs : Ir.ir_instr list) : cfg =
  let raw_blocks = build_blocks instrs in
  let label_to_block = Hashtbl.create 64 in

  List.iter (fun b ->
    List.iter (function
      | Ir.IrLabel l -> Hashtbl.replace label_to_block l b.id
      | _ -> ()
    ) b.instrs
  ) raw_blocks;

  let blocks_with_succs =
    List.map (fun b ->
      let succ = ref [] in
      List.iter (function
        | Ir.IrJump l
        | Ir.IrBeqz (_, l)
        | Ir.IrBnez (_, l) ->
            (match Hashtbl.find_opt label_to_block l with
             | Some bid -> succ := add_set bid !succ
             | None -> ())
        | _ -> ()
      ) b.instrs;

      let last = match List.rev b.instrs with [] -> None | x :: _ -> Some x in
      (match last with
       | Some x when not (is_jump x) && not (is_return x) && b.id + 1 < List.length raw_blocks ->
           succ := add_set (b.id + 1) !succ
       | _ -> ());
      { b with succs = norm_set !succ }
    ) raw_blocks
  in

  let blocks_with_preds =
    List.map (fun b ->
      let preds =
        List.fold_left (fun acc other ->
          if List.mem b.id other.succs then add_set other.id acc else acc
        ) [] blocks_with_succs
      in
      { b with preds = norm_set preds }
    ) blocks_with_succs
  in
  { blocks = blocks_with_preds; entry = 0 }

let block_use_def (b : block) : int list * int list =
  let use = ref [] in
  let def = ref [] in
  List.iter (fun instr ->
    List.iter (fun t ->
      if not (List.mem t !def) then use := add_set t !use
    ) (uses_of_instr instr);
    match def_of_instr instr with
    | Some t -> def := add_set t !def
    | None -> ()
  ) b.instrs;
  (norm_set !use, norm_set !def)

let liveness_analysis (cfg : cfg) : (int, int list * int list) Hashtbl.t =
  let use_tbl = Hashtbl.create 64 in
  let def_tbl = Hashtbl.create 64 in
  let in_tbl = Hashtbl.create 64 in
  let out_tbl = Hashtbl.create 64 in

  List.iter (fun b ->
    let u, d = block_use_def b in
    Hashtbl.replace use_tbl b.id u;
    Hashtbl.replace def_tbl b.id d;
    Hashtbl.replace in_tbl b.id [];
    Hashtbl.replace out_tbl b.id []
  ) cfg.blocks;

  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun b ->
      let old_in = norm_set (match Hashtbl.find_opt in_tbl b.id with Some x -> x | None -> []) in
      let old_out = norm_set (match Hashtbl.find_opt out_tbl b.id with Some x -> x | None -> []) in

      let new_out =
        List.fold_left (fun acc sid ->
          let sin = match Hashtbl.find_opt in_tbl sid with Some x -> x | None -> [] in
          union_set acc sin
        ) [] b.succs
        |> norm_set
      in

      let use_b = match Hashtbl.find_opt use_tbl b.id with Some x -> x | None -> [] in
      let def_b = match Hashtbl.find_opt def_tbl b.id with Some x -> x | None -> [] in
      let new_in = union_set use_b (diff_set new_out def_b) |> norm_set in

      if new_in <> old_in || new_out <> old_out then changed := true;
      Hashtbl.replace in_tbl b.id new_in;
      Hashtbl.replace out_tbl b.id new_out
    ) cfg.blocks
  done;

  let tbl = Hashtbl.create 64 in
  List.iter (fun b ->
    let i = match Hashtbl.find_opt in_tbl b.id with Some x -> x | None -> [] in
    let o = match Hashtbl.find_opt out_tbl b.id with Some x -> x | None -> [] in
    Hashtbl.replace tbl b.id (i, o)
  ) cfg.blocks;
  tbl

let add_edge graph a b =
  if a <> b then begin
    let adj_a = match Hashtbl.find_opt graph a with Some x -> x | None -> [] in
    let adj_b = match Hashtbl.find_opt graph b with Some x -> x | None -> [] in
    Hashtbl.replace graph a (add_set b adj_a);
    Hashtbl.replace graph b (add_set a adj_b)
  end

let build_interference (cfg : cfg) (live_tbl : (int, int list * int list) Hashtbl.t)
  : (int, int list) Hashtbl.t =
  let graph = Hashtbl.create 256 in
  let ensure_node t =
    if Hashtbl.find_opt graph t = None then Hashtbl.add graph t []
  in

  List.iter (fun b ->
    List.iter (fun instr ->
      (match def_of_instr instr with Some t -> ensure_node t | None -> ());
      List.iter ensure_node (uses_of_instr instr)
    ) b.instrs
  ) cfg.blocks;

  List.iter (fun b ->
    let _, out_b = match Hashtbl.find_opt live_tbl b.id with Some x -> x | None -> ([], []) in
    let rec walk rev_instrs live =
      match rev_instrs with
      | [] -> ()
      | instr :: tl ->
          let uses = uses_of_instr instr in
          (match def_of_instr instr with
           | Some d ->
               List.iter (fun t -> add_edge graph d t) live;
               let live' = union_set (diff_set live [d]) uses |> norm_set in
               walk tl live'
           | None ->
               let live' = union_set live uses |> norm_set in
               walk tl live')
    in
    walk (List.rev b.instrs) (norm_set out_b)
  ) cfg.blocks;

  graph

let build_copy_prefs (instrs : Ir.ir_instr list) : (int, int list) Hashtbl.t =
  let prefs = Hashtbl.create 256 in
  let add_pref a b =
    let old = match Hashtbl.find_opt prefs a with Some x -> x | None -> [] in
    Hashtbl.replace prefs a (add_set b old)
  in
  List.iter (function
    | Ir.IrCopy (t, s) when t <> s ->
        add_pref t s;
        add_pref s t
    | _ -> ()
  ) instrs;
  prefs

let greedy_coloring_k
  (graph : (int, int list) Hashtbl.t)
  (prefs : (int, int list) Hashtbl.t)
  : (int, int option) Hashtbl.t =
  let nodes = Hashtbl.fold (fun n adj acc -> (n, List.length adj) :: acc) graph [] in
  let order = List.sort (fun (_, d1) (_, d2) -> compare d2 d1) nodes |> List.map fst in
  let color = Hashtbl.create 256 in

  List.iter (fun n ->
    let used =
      match Hashtbl.find_opt graph n with
      | None -> []
      | Some adj ->
          List.fold_left (fun acc m ->
            match Hashtbl.find_opt color m with
            | Some (Some c) -> add_set c acc
            | _ -> acc
          ) [] adj
    in
    let preferred =
      match Hashtbl.find_opt prefs n with
      | None -> []
      | Some ps ->
          List.filter_map (fun p ->
            match Hashtbl.find_opt color p with
            | Some (Some c) -> Some c
            | _ -> None
          ) ps
    in
    let chosen =
      match List.find_opt (fun c -> c < k_colors && not (List.mem c used)) preferred with
      | Some c -> Some c
      | None ->
          let rec pick c =
            if c >= k_colors then None
            else if List.mem c used then pick (c + 1)
            else Some c
          in
          pick 0
    in
    Hashtbl.replace color n chosen
  ) order;
  color

let rewrite_instr_color (cmap : (int, int option) Hashtbl.t) instr =
  let m t =
    match Hashtbl.find_opt cmap t with
    | Some (Some c) -> c
    | _ -> t
  in
  match instr with
  | Ir.IrConst (t, n) -> Ir.IrConst (m t, n)
  | Ir.IrCopy (t, s) -> Ir.IrCopy (m t, m s)
  | Ir.IrBinop (t, op, a, b) -> Ir.IrBinop (m t, op, m a, m b)
  | Ir.IrUnop (t, op, s) -> Ir.IrUnop (m t, op, m s)
  | Ir.IrLoad (t, v) -> Ir.IrLoad (m t, v)
  | Ir.IrStore (v, t) -> Ir.IrStore (v, m t)
  | Ir.IrBeqz (t, l) -> Ir.IrBeqz (m t, l)
  | Ir.IrBnez (t, l) -> Ir.IrBnez (m t, l)
  | Ir.IrCall (res, f, args) ->
      let res' = match res with Some t -> Some (m t) | None -> None in
      Ir.IrCall (res', f, List.map m args)
  | Ir.IrReturn (Some t) -> Ir.IrReturn (Some (m t))
  | x -> x

let remove_trivial_copies instrs =
  List.filter (function Ir.IrCopy (t, s) when t = s -> false | _ -> true) instrs

let collect_temps_ordered (instrs : Ir.ir_instr list) : int list =
  let seen = Hashtbl.create 256 in
  let out = ref [] in
  let add t =
    if Hashtbl.find_opt seen t = None then begin
      Hashtbl.replace seen t true;
      out := t :: !out
    end
  in
  List.iter (fun i ->
    List.iter add (uses_of_instr i);
    match def_of_instr i with
    | Some t -> add t
    | None -> ()
  ) instrs;
  List.rev !out

let compact_temp_ids (instrs : Ir.ir_instr list) : Ir.ir_instr list =
  let ordered = collect_temps_ordered instrs in
  let cmap = Hashtbl.create 256 in
  let cmap_opt : (int, int option) Hashtbl.t = Hashtbl.create 256 in
  let next = ref 0 in
  List.iter (fun t ->
    Hashtbl.replace cmap t !next;
    Hashtbl.replace cmap_opt t (Some !next);
    incr next
  ) ordered;
  List.map (rewrite_instr_color cmap_opt) instrs

let spilled_nodes (color : (int, int option) Hashtbl.t) : int list =
  Hashtbl.fold (fun t c acc ->
    match c with
    | None -> t :: acc
    | Some _ -> acc
  ) color []

let replace_use old_t new_t = function
  | Ir.IrCopy (t, s) -> Ir.IrCopy (t, if s = old_t then new_t else s)
  | Ir.IrBinop (t, op, a, b) ->
      Ir.IrBinop (t, op, (if a = old_t then new_t else a), (if b = old_t then new_t else b))
  | Ir.IrUnop (t, op, s) -> Ir.IrUnop (t, op, if s = old_t then new_t else s)
  | Ir.IrStore (v, t) -> Ir.IrStore (v, if t = old_t then new_t else t)
  | Ir.IrBeqz (t, l) -> Ir.IrBeqz ((if t = old_t then new_t else t), l)
  | Ir.IrBnez (t, l) -> Ir.IrBnez ((if t = old_t then new_t else t), l)
  | Ir.IrCall (res, f, args) ->
      Ir.IrCall (res, f, List.map (fun t -> if t = old_t then new_t else t) args)
  | Ir.IrReturn (Some t) -> Ir.IrReturn (Some (if t = old_t then new_t else t))
  | i -> i

let rewrite_spills (instrs : Ir.ir_instr list) (spills : int list) : Ir.ir_instr list =
  let spill_set = Hashtbl.create 128 in
  List.iter (fun t -> Hashtbl.replace spill_set t true) spills;

  let max_t = ref 0 in
  List.iter (fun i ->
    List.iter (fun t -> if t + 1 > !max_t then max_t := t + 1) (uses_of_instr i);
    match def_of_instr i with Some t -> if t + 1 > !max_t then max_t := t + 1 | None -> ()
  ) instrs;
  let next = ref !max_t in
  let fresh () = let t = !next in incr next; t in

  let out = ref [] in
  let emit i = out := i :: !out in

  List.iter (fun instr ->
    let cur = ref instr in
    let pre = ref [] in
    let post = ref [] in

    let loaded_uses : (int, int) Hashtbl.t = Hashtbl.create 8 in
    List.iter (fun u ->
      if Hashtbl.find_opt spill_set u <> None then begin
        let tu =
          match Hashtbl.find_opt loaded_uses u with
          | Some t -> t
          | None ->
              let t = fresh () in
              Hashtbl.replace loaded_uses u t;
              pre := Ir.IrLoad (t, Printf.sprintf "__ra_spill_t%d" u) :: !pre;
              t
        in
        cur := replace_use u tu !cur
      end
    ) (uses_of_instr !cur);

    (match def_of_instr !cur with
     | Some d when Hashtbl.find_opt spill_set d <> None ->
         let td = fresh () in
         let cur' =
           match !cur with
           | Ir.IrConst (_, n) -> Ir.IrConst (td, n)
           | Ir.IrCopy (_, s) -> Ir.IrCopy (td, s)
           | Ir.IrBinop (_, op, a, b) -> Ir.IrBinop (td, op, a, b)
           | Ir.IrUnop (_, op, s) -> Ir.IrUnop (td, op, s)
           | Ir.IrLoad (_, v) -> Ir.IrLoad (td, v)
           | Ir.IrCall (Some _, f, args) -> Ir.IrCall (Some td, f, args)
           | x -> x
         in
         cur := cur';
         post := Ir.IrStore (Printf.sprintf "__ra_spill_t%d" d, td) :: !post
     | _ -> ());

    List.iter emit (List.rev !pre);
    emit !cur;
    List.iter emit !post
  ) instrs;
  List.rev !out

let color_and_spill (instrs : Ir.ir_instr list)
  : (int, int option) Hashtbl.t * int list =
  let cfg = build_cfg instrs in
  let live_tbl = liveness_analysis cfg in
  let graph = build_interference cfg live_tbl in
  let prefs = build_copy_prefs instrs in
  let color = greedy_coloring_k graph prefs in
  (color, spilled_nodes color)

let allocate_with_spills (instrs : Ir.ir_instr list) : Ir.ir_instr list =
  let rec loop rounds cur =
    let color, spills = color_and_spill cur in
    if spills = [] || rounds = 0 then
      List.map (rewrite_instr_color color) cur
    else
      loop (rounds - 1) (rewrite_spills cur spills)
  in
  loop 5 instrs

let allocate_func (f : Ir.ir_func) : Ir.ir_func =
  let body' =
    f.Ir.ir_body
    |> allocate_with_spills
    |> remove_trivial_copies
    |> compact_temp_ids
    |> remove_trivial_copies
  in
  { f with Ir.ir_body = body' }

let allocate (prog : Ir.ir_prog) : Ir.ir_prog =
  dprintf "Regalloc: constrained coloring + iterative spills\n%!";
  { prog with Ir.ir_funcs = List.map allocate_func prog.Ir.ir_funcs }
