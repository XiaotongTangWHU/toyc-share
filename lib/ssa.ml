(* lib/ssa.ml — SSA transform with conservative correctness
   - Build CFG over basic blocks.
   - For acyclic CFGs, perform SSA-style renaming.
   - Handle joins by edge-copy based phi elimination.
   - Split critical edges when needed for copy placement.
   - Fallback to no-op only when shape is unsafe.
*)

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

let debug = false

let dprintf fmt =
  if debug then Printf.eprintf fmt else Printf.ifprintf stderr fmt

let add_set x xs = if List.mem x xs then xs else x :: xs
let norm_set xs = List.sort_uniq compare xs

let is_jump = function
  | Ir.IrJump _ | Ir.IrBeqz _ | Ir.IrBnez _ -> true
  | _ -> false

let is_return = function
  | Ir.IrReturn _ -> true
  | _ -> false

let def_of_instr = function
  | Ir.IrConst (t, _) -> Some t
  | Ir.IrCopy (t, _) -> Some t
  | Ir.IrBinop (t, _, _, _) -> Some t
  | Ir.IrUnop (t, _, _) -> Some t
  | Ir.IrLoad (t, _) -> Some t
  | Ir.IrCall (Some t, _, _) -> Some t
  | _ -> None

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

let build_blocks (instrs : Ir.ir_instr list) : block list =
  let rec split acc current =
    match current with
    | [] -> List.rev acc
    | Ir.IrLabel _ as lbl :: rest ->
        let bid = List.length acc in
        let body, rest' = collect rest [lbl] in
        split ({ id = bid; instrs = body; preds = []; succs = [] } :: acc) rest'
    | _ ->
        let bid = List.length acc in
        let body, rest' = collect current [] in
        split ({ id = bid; instrs = body; preds = []; succs = [] } :: acc) rest'
  and collect ins body =
    match ins with
    | [] -> (List.rev body, [])
    | Ir.IrLabel _ as i :: rest -> (List.rev body, i :: rest)
    | i :: rest ->
        if is_jump i then (List.rev (i :: body), rest)
        else collect rest (i :: body)
  in
  match instrs with
  | [] -> []
  | _ -> split [] instrs

let cfg_block_map (cfg : cfg) : (int, block) Hashtbl.t =
  let tbl = Hashtbl.create (List.length cfg.blocks) in
  List.iter (fun b -> Hashtbl.replace tbl b.id b) cfg.blocks;
  tbl

let build_cfg (instrs : Ir.ir_instr list) : cfg =
  let raw = build_blocks instrs in
  let l2b = Hashtbl.create 64 in

  List.iter (fun b ->
    List.iter (function
      | Ir.IrLabel l -> Hashtbl.replace l2b l b.id
      | _ -> ()
    ) b.instrs
  ) raw;

  let with_succ =
    List.map (fun b ->
      let succ = ref [] in
      List.iter (function
        | Ir.IrJump l
        | Ir.IrBeqz (_, l)
        | Ir.IrBnez (_, l) ->
            (match Hashtbl.find_opt l2b l with
             | Some id -> succ := add_set id !succ
             | None -> ())
        | _ -> ()
      ) b.instrs;

      let last = match List.rev b.instrs with [] -> None | x :: _ -> Some x in
      (match last with
       | Some x when not (is_jump x) && not (is_return x) && b.id + 1 < List.length raw ->
           succ := add_set (b.id + 1) !succ
       | _ -> ());
      { b with succs = norm_set !succ }
    ) raw
  in

  let with_pred =
    List.map (fun b ->
      let preds =
        List.fold_left (fun acc other ->
          if List.mem b.id other.succs then add_set other.id acc else acc
        ) [] with_succ
      in
      { b with preds = norm_set preds }
    ) with_succ
  in

  { blocks = with_pred; entry = 0 }

let reverse_postorder (cfg : cfg) : int list =
  let bmap = cfg_block_map cfg in
  let vis = Hashtbl.create 64 in
  let out = ref [] in
  let rec dfs id =
    if Hashtbl.find_opt vis id = None then begin
      Hashtbl.replace vis id true;
      (match Hashtbl.find_opt bmap id with
       | Some b -> List.iter dfs b.succs
       | None -> ());
      out := id :: !out
    end
  in
  dfs cfg.entry;
  List.rev !out

let rewrite_uses map_temp instr =
  match instr with
  | Ir.IrCopy (t, s) -> Ir.IrCopy (t, map_temp s)
  | Ir.IrBinop (t, op, a, b) -> Ir.IrBinop (t, op, map_temp a, map_temp b)
  | Ir.IrUnop (t, op, s) -> Ir.IrUnop (t, op, map_temp s)
  | Ir.IrStore (v, t) -> Ir.IrStore (v, map_temp t)
  | Ir.IrBeqz (t, l) -> Ir.IrBeqz (map_temp t, l)
  | Ir.IrBnez (t, l) -> Ir.IrBnez (map_temp t, l)
  | Ir.IrCall (res, f, args) -> Ir.IrCall (res, f, List.map map_temp args)
  | Ir.IrReturn (Some t) -> Ir.IrReturn (Some (map_temp t))
  | x -> x

let rewrite_def new_t instr =
  match instr with
  | Ir.IrConst (_, n) -> Ir.IrConst (new_t, n)
  | Ir.IrCopy (_, s) -> Ir.IrCopy (new_t, s)
  | Ir.IrBinop (_, op, a, b) -> Ir.IrBinop (new_t, op, a, b)
  | Ir.IrUnop (_, op, s) -> Ir.IrUnop (new_t, op, s)
  | Ir.IrLoad (_, v) -> Ir.IrLoad (new_t, v)
  | Ir.IrCall (Some _, f, args) -> Ir.IrCall (Some new_t, f, args)
  | x -> x

let rename_block (next : int ref) (in_map : (int, int) Hashtbl.t)
  (instrs : Ir.ir_instr list) : Ir.ir_instr list * (int, int) Hashtbl.t =
  let local = Hashtbl.copy in_map in
  let map_temp t = match Hashtbl.find_opt local t with Some v -> v | None -> t in
  let out = ref [] in
  List.iter (fun instr ->
    let i1 = rewrite_uses map_temp instr in
    match def_of_instr i1 with
    | Some old_t ->
        let nt = !next in
        incr next;
        Hashtbl.replace local old_t nt;
        out := rewrite_def nt i1 :: !out
    | None -> out := i1 :: !out
  ) instrs;
  (List.rev !out, local)

let has_cycle (cfg : cfg) : bool =
  let bmap = cfg_block_map cfg in
  let color = Hashtbl.create 64 in
  let rec dfs id =
    match Hashtbl.find_opt color id with
    | Some 1 -> true
    | Some 2 -> false
    | _ ->
        Hashtbl.replace color id 1;
        let cyc =
          match Hashtbl.find_opt bmap id with
          | None -> false
          | Some b -> List.exists dfs b.succs
        in
        Hashtbl.replace color id 2;
        cyc
  in
  dfs cfg.entry

let collect_map_keys (maps : (int, int) Hashtbl.t list) : int list =
  List.fold_left (fun acc m ->
    Hashtbl.fold (fun k _ a -> add_set k a) m acc
  ) [] maps

let block_succ_count (cfg : cfg) : (int, int) Hashtbl.t =
  let tbl = Hashtbl.create 64 in
  List.iter (fun b -> Hashtbl.replace tbl b.id (List.length b.succs)) cfg.blocks;
  tbl

let block_label (b : block) : string option =
  match b.instrs with
  | Ir.IrLabel l :: _ -> Some l
  | _ -> None

let rewrite_edge_target (instrs : Ir.ir_instr list) (old_label : string) (new_label : string)
  : Ir.ir_instr list option =
  match List.rev instrs with
  | [] -> None
  | last :: rev_tl ->
      let last' =
        match last with
        | Ir.IrJump l when l = old_label -> Some (Ir.IrJump new_label)
        | Ir.IrBeqz (t, l) when l = old_label -> Some (Ir.IrBeqz (t, new_label))
        | Ir.IrBnez (t, l) when l = old_label -> Some (Ir.IrBnez (t, new_label))
        | _ -> None
      in
      (match last' with
       | Some x -> Some (List.rev rev_tl @ [x])
       | None -> None)

let lower_parallel_copies (next : int ref) (copies : (int * int) list) : Ir.ir_instr list =
  let staged =
    List.filter (fun (dst, src) -> dst <> src) copies
    |> List.map (fun (dst, src) ->
        let tmp = !next in
        incr next;
        (dst, src, tmp)
      )
  in
  let loads = List.map (fun (_, src, tmp) -> Ir.IrCopy (tmp, src)) staged in
  let stores = List.map (fun (dst, _, tmp) -> Ir.IrCopy (dst, tmp)) staged in
  loads @ stores

let insert_copies_before_terminator
  (next : int ref)
  (copies : (int * int) list)
  (instrs : Ir.ir_instr list)
  : Ir.ir_instr list =
  let copies_ir = lower_parallel_copies next copies in
  if copies_ir = [] then instrs
  else
    match List.rev instrs with
    | [] -> copies_ir
    | last :: rev_tl ->
        (match last with
         | Ir.IrJump _ | Ir.IrBeqz _ | Ir.IrBnez _ | Ir.IrReturn _ ->
             List.rev rev_tl @ copies_ir @ [last]
         | _ -> instrs @ copies_ir)

let max_temp_in_func (f : Ir.ir_func) : int =
  let m = ref 0 in
  List.iter (fun i ->
    List.iter (fun t -> if t + 1 > !m then m := t + 1) (uses_of_instr i);
    match def_of_instr i with
    | Some t -> if t + 1 > !m then m := t + 1
    | None -> ()
  ) f.Ir.ir_body;
  !m

let to_ssa (func : Ir.ir_func) : Ir.ir_func =
  let cfg = build_cfg func.Ir.ir_body in
  if has_cycle cfg then begin
    dprintf "SSA: fallback(cycle) %s blocks=%d\n%!" func.Ir.ir_name (List.length cfg.blocks);
    func
  end else begin
    let rpo = reverse_postorder cfg in
    let bmap = cfg_block_map cfg in
    let succ_count = block_succ_count cfg in

    let next = ref (max_temp_in_func func) in
    let out_map : (int, (int, int) Hashtbl.t) Hashtbl.t = Hashtbl.create 64 in
    let body_map : (int, Ir.ir_instr list) Hashtbl.t = Hashtbl.create 64 in
    let edge_copies : ((int * int), (int * int) list) Hashtbl.t = Hashtbl.create 128 in
    let unsafe = ref false in

    List.iter (fun bid ->
      match Hashtbl.find_opt bmap bid with
      | None -> ()
      | Some b ->
          let missing_pred =
            List.exists (fun p -> Hashtbl.find_opt out_map p = None) b.preds
          in
          if missing_pred then unsafe := true;

          let pred_maps =
            List.filter_map (fun p ->
              match Hashtbl.find_opt out_map p with
              | Some m -> Some (p, m)
              | None -> None
            ) b.preds
          in

          let in_map = Hashtbl.create 256 in
          let keys = collect_map_keys (List.map snd pred_maps) in

          List.iter (fun k ->
            let vals = List.map (fun (_, m) -> Hashtbl.find_opt m k) pred_maps in
            if vals <> [] then begin
              let all_some = List.for_all (function Some _ -> true | None -> false) vals in
              if all_some then begin
                let ivals = List.map (function Some v -> v | None -> assert false) vals in
                match ivals with
                | [] -> ()
                | hd :: tl ->
                    if List.for_all ((=) hd) tl then
                      Hashtbl.replace in_map k hd
                    else begin
                      let phi_t = !next in
                      incr next;
                      Hashtbl.replace in_map k phi_t;
                      List.iter2 (fun (pid, _) src ->
                        let src_t = match src with Some v -> v | None -> assert false in
                        let ek = (pid, bid) in
                        let old = match Hashtbl.find_opt edge_copies ek with Some xs -> xs | None -> [] in
                        Hashtbl.replace edge_copies ek ((phi_t, src_t) :: old)
                      ) pred_maps vals
                    end
              end else unsafe := true
            end
          ) keys;

          if not !unsafe then begin
            let body', outm = rename_block next in_map b.instrs in
            Hashtbl.replace body_map bid body';
            Hashtbl.replace out_map bid outm
          end
    ) rpo;

    if !unsafe then begin
      dprintf "SSA: fallback(unsafe-join) %s blocks=%d\n%!" func.Ir.ir_name (List.length cfg.blocks);
      func
    end else begin
      let post_blocks : (int, Ir.ir_instr list list) Hashtbl.t = Hashtbl.create 64 in
      Hashtbl.iter (fun (pid, sid) copies_rev ->
        let copies = List.rev copies_rev in
        match Hashtbl.find_opt bmap pid, Hashtbl.find_opt bmap sid with
        | Some pred_b, Some succ_b ->
            let pred_body =
              match Hashtbl.find_opt body_map pid with
              | Some x -> x
              | None -> pred_b.instrs
            in
            let pred_succ_n = match Hashtbl.find_opt succ_count pid with Some n -> n | None -> 0 in
            if pred_succ_n <= 1 then begin
              let pred_body' = insert_copies_before_terminator next copies pred_body in
              Hashtbl.replace body_map pid pred_body'
            end else begin
              match block_label succ_b with
              | None -> unsafe := true
              | Some succ_label ->
                  let bridge_label = Printf.sprintf "__ssa_edge_%d_%d" pid sid in
                  (match rewrite_edge_target pred_body succ_label bridge_label with
                   | None -> unsafe := true
                   | Some pred_body' ->
                       Hashtbl.replace body_map pid pred_body';
                       let bridge_instrs =
                         [Ir.IrLabel bridge_label]
                         @ lower_parallel_copies next copies
                         @ [Ir.IrJump succ_label]
                       in
                       let old = match Hashtbl.find_opt post_blocks pid with Some xs -> xs | None -> [] in
                       Hashtbl.replace post_blocks pid (old @ [bridge_instrs]))
            end
        | _ -> unsafe := true
      ) edge_copies;

      if !unsafe then begin
        dprintf "SSA: fallback(edge-split-failed) %s blocks=%d\n%!" func.Ir.ir_name (List.length cfg.blocks);
        func
      end else
        let new_body =
          List.concat (List.map (fun b ->
            let body0 = match Hashtbl.find_opt body_map b.id with Some x -> x | None -> b.instrs in
            let posts = match Hashtbl.find_opt post_blocks b.id with Some xs -> xs | None -> [] in
            body0 @ List.concat posts
          ) cfg.blocks)
        in
        dprintf "SSA: ok %s blocks=%d temps=%d\n%!" func.Ir.ir_name (List.length cfg.blocks) !next;
        { func with Ir.ir_body = new_body }
    end
  end

let from_ssa (func : Ir.ir_func) : Ir.ir_func =
  func

let to_ssa_prog (prog : Ir.ir_prog) : Ir.ir_prog =
  { prog with Ir.ir_funcs = List.map to_ssa prog.Ir.ir_funcs }

let from_ssa_prog (prog : Ir.ir_prog) : Ir.ir_prog =
  { prog with Ir.ir_funcs = List.map from_ssa prog.Ir.ir_funcs }
