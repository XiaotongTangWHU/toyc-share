open Ir

let def_of_instr = function
  | IrConst (t, _) -> Some t
  | IrCopy (t, _) -> Some t
  | IrBinop (t, _, _, _) -> Some t
  | IrUnop (t, _, _) -> Some t
  | IrLoad (t, _) -> Some t
  | IrCall (Some t, _, _) -> Some t
  | _ -> None

let uses_of_instr = function
  | IrConst _ -> []
  | IrCopy (_, s) -> [s]
  | IrBinop (_, _, a, b) -> [a; b]
  | IrUnop (_, _, s) -> [s]
  | IrLoad _ -> []
  | IrStore (_, t) -> [t]
  | IrBeqz (t, _) -> [t]
  | IrBnez (t, _) -> [t]
  | IrCall (_, _, args) -> args
  | IrReturn (Some t) -> [t]
  | _ -> []

let is_cf_boundary = function
  | IrLabel _ | IrJump _ | IrBeqz _ | IrBnez _ | IrReturn _ -> true
  | _ -> false

let is_global_var globals var =
  List.exists (fun g -> g.g_name = var) globals

let normalize_binop = function
  | "+" -> "add"
  | "-" -> "sub"
  | "*" -> "mul"
  | "/" -> "div"
  | "%" -> "mod"
  | "&&" -> "and"
  | "||" -> "or"
  | op -> op

let i32_wrap x =
  let y = Int64.logand (Int64.of_int x) 0xFFFF_FFFFL in
  if Int64.compare y 0x8000_0000L >= 0 then
    Int64.to_int (Int64.sub y 0x1_0000_0000L)
  else
    Int64.to_int y

let i32_add a b = i32_wrap (a + b)
let i32_sub a b = i32_wrap (a - b)
let i32_mul a b = i32_wrap (a * b)
let i32_neg a = i32_wrap (-a)

let eval_binop op a b =
  let a = i32_wrap a in
  let b = i32_wrap b in
  match normalize_binop op with
  | "add" -> Some (i32_add a b)
  | "sub" -> Some (i32_sub a b)
  | "mul" -> Some (i32_mul a b)
  | "div" -> if b = 0 then None else Some (i32_wrap (a / b))
  | "mod" -> if b = 0 then None else Some (i32_wrap (a mod b))
  | "lt" -> Some (if a < b then 1 else 0)
  | "gt" -> Some (if a > b then 1 else 0)
  | "le" -> Some (if a <= b then 1 else 0)
  | "ge" -> Some (if a >= b then 1 else 0)
  | "eq" -> Some (if a = b then 1 else 0)
  | "ne" -> Some (if a <> b then 1 else 0)
  | "and" -> Some (if a <> 0 && b <> 0 then 1 else 0)
  | "or" -> Some (if a <> 0 || b <> 0 then 1 else 0)
  | _ -> None

let eval_unop op a =
  let a = i32_wrap a in
  match op with
  | "neg" | "-" -> Some (i32_neg a)
  | "not" | "!" -> Some (if a = 0 then 1 else 0)
  | _ -> None

let collect_labels instrs =
  let tbl = Hashtbl.create 64 in
  List.iteri (fun i instr ->
    match instr with
    | IrLabel l -> Hashtbl.replace tbl l i
    | _ -> ()
  ) instrs;
  tbl

let collect_label_pred_count instrs =
  let arr = Array.of_list instrs in
  let n = Array.length arr in
  let preds = Hashtbl.create 64 in
  let add_pred l p =
    let old = match Hashtbl.find_opt preds l with Some xs -> xs | None -> [] in
    if List.mem p old then () else Hashtbl.replace preds l (p :: old)
  in
  for i = 0 to n - 1 do
    (match arr.(i) with
     | IrJump l -> add_pred l i
     | IrBeqz (_, l) | IrBnez (_, l) -> add_pred l i
     | _ -> ());
    if i + 1 < n then
      match arr.(i + 1), arr.(i) with
      | IrLabel _, IrJump _ -> ()
      | IrLabel _, IrReturn _ -> ()
      | IrLabel l, _ -> add_pred l i
      | _ -> ()
  done;
  let out = Hashtbl.create 64 in
  Hashtbl.iter (fun l xs -> Hashtbl.replace out l (List.length xs)) preds;
  out

let remove_unreachable instrs =
  let arr = Array.of_list instrs in
  let n = Array.length arr in
  if n = 0 then instrs else
  let labels = collect_labels instrs in
  let vis = Array.make n false in
  let rec dfs i =
    if i < 0 || i >= n || vis.(i) then ()
    else begin
      vis.(i) <- true;
      match arr.(i) with
      | IrJump l ->
          (match Hashtbl.find_opt labels l with Some t -> dfs t | None -> ())
      | IrReturn _ -> ()
      | IrBeqz (_, l) | IrBnez (_, l) ->
          (match Hashtbl.find_opt labels l with Some t -> dfs t | None -> ());
          dfs (i + 1)
      | _ -> dfs (i + 1)
    end
  in
  dfs 0;
  let out = ref [] in
  for i = n - 1 downto 0 do
    if vis.(i) then out := arr.(i) :: !out
  done;
  !out

let const_fold_and_simplify instrs =
  let temp_const = Hashtbl.create 256 in
  let var_const = Hashtbl.create 256 in
  let label_pred_count = collect_label_pred_count instrs in
  let out = ref [] in
  let emit i = out := i :: !out in
  let clear_all () =
    Hashtbl.clear temp_const;
    Hashtbl.clear var_const
  in
  let forget_def = function
    | Some t -> Hashtbl.remove temp_const t
    | None -> ()
  in
  List.iter (fun instr ->
    match instr with
    | IrConst (t, n) ->
        Hashtbl.replace temp_const t n;
        emit instr

    | IrCopy (t, s) ->
        (match Hashtbl.find_opt temp_const s with
         | Some v -> Hashtbl.replace temp_const t v; emit (IrConst (t, v))
         | None -> Hashtbl.remove temp_const t; emit instr)

    | IrBinop (t, op, a, b) ->
        let opn = normalize_binop op in
        let ca = Hashtbl.find_opt temp_const a in
        let cb = Hashtbl.find_opt temp_const b in
        (match ca, cb with
         | Some va, Some vb ->
             (match eval_binop opn va vb with
              | Some r -> Hashtbl.replace temp_const t r; emit (IrConst (t, r))
              | None -> Hashtbl.remove temp_const t; emit (IrBinop (t, opn, a, b)))
         | _ ->
             let rewritten =
               match opn, ca, cb with
               | "add", Some 0, _ -> Some (IrCopy (t, b))
               | "add", _, Some 0 -> Some (IrCopy (t, a))
               | "sub", _, Some 0 -> Some (IrCopy (t, a))
               | "mul", Some 1, _ -> Some (IrCopy (t, b))
               | "mul", _, Some 1 -> Some (IrCopy (t, a))
               | "mul", Some 0, _ -> Some (IrConst (t, 0))
               | "mul", _, Some 0 -> Some (IrConst (t, 0))
               | _ -> None
             in
             (match rewritten with
              | Some (IrConst (tt, v)) -> Hashtbl.replace temp_const tt v; emit (IrConst (tt, v))
              | Some (IrCopy (tt, ss)) ->
                  (match Hashtbl.find_opt temp_const ss with
                   | Some v -> Hashtbl.replace temp_const tt v; emit (IrConst (tt, v))
                   | None -> Hashtbl.remove temp_const tt; emit (IrCopy (tt, ss)))
              | Some i -> Hashtbl.remove temp_const t; emit i
              | None -> Hashtbl.remove temp_const t; emit (IrBinop (t, opn, a, b))))

    | IrUnop (t, op, s) ->
        (match Hashtbl.find_opt temp_const s with
         | Some v ->
             (match eval_unop op v with
              | Some r -> Hashtbl.replace temp_const t r; emit (IrConst (t, r))
              | None -> Hashtbl.remove temp_const t; emit instr)
         | None -> Hashtbl.remove temp_const t; emit instr)

    | IrLoad (t, var) ->
        (match Hashtbl.find_opt var_const var with
         | Some v -> Hashtbl.replace temp_const t v; emit (IrConst (t, v))
         | None -> Hashtbl.remove temp_const t; emit instr)

    | IrStore (var, t) ->
        (match Hashtbl.find_opt temp_const t with
         | Some v -> Hashtbl.replace var_const var v
         | None -> Hashtbl.remove var_const var);
        emit instr

    | IrBeqz (t, l) ->
        (match Hashtbl.find_opt temp_const t with
         | Some 0 -> emit (IrJump l)
         | Some _ -> ()
         | None -> emit instr);
        clear_all ()

    | IrBnez (t, l) ->
        (match Hashtbl.find_opt temp_const t with
         | Some 0 -> ()
         | Some _ -> emit (IrJump l)
         | None -> emit instr);
        clear_all ()

    | IrCall (res, f, args) ->
        Hashtbl.clear var_const;
        forget_def res;
        emit (IrCall (res, f, args))

    | IrLabel l ->
      emit instr;
      let predn = match Hashtbl.find_opt label_pred_count l with Some c -> c | None -> 0 in
      if predn <> 1 then clear_all ()

    | IrJump _ | IrReturn _ ->
        emit instr;
        clear_all ()
  ) instrs;
  List.rev !out

let remove_fallthrough_jumps instrs =
  let rec loop acc = function
    | IrJump l :: IrLabel l2 :: tl when l = l2 -> loop acc (IrLabel l2 :: tl)
    | hd :: tl -> loop (hd :: acc) tl
    | [] -> List.rev acc
  in
  loop [] instrs

let canonicalize_jump_targets instrs =
  let arr = Array.of_list instrs in
  let n = Array.length arr in
  let labels = collect_labels instrs in
  let rec resolve visited l =
    if List.mem l visited then l
    else
      match Hashtbl.find_opt labels l with
      | None -> l
      | Some i ->
          let k = ref (i + 1) in
          while !k < n && (match arr.(!k) with IrLabel _ -> true | _ -> false) do
            incr k
          done;
          if !k < n then
            match arr.(!k) with
            | IrJump l2 -> resolve (l :: visited) l2
            | _ -> l
          else l
  in
  List.map (function
    | IrJump l -> IrJump (resolve [] l)
    (* Keep conditional targets unchanged for safety. *)
    | IrBeqz (t, l) -> IrBeqz (t, l)
    | IrBnez (t, l) -> IrBnez (t, l)
    | x -> x
  ) instrs

let remove_unused_labels instrs =
  let refs = Hashtbl.create 128 in
  List.iter (function
    | IrJump l | IrBeqz (_, l) | IrBnez (_, l) -> Hashtbl.replace refs l true
    | _ -> ()
  ) instrs;
  List.mapi (fun i instr -> (i, instr)) instrs
  |> List.filter_map (fun (i, instr) ->
      match instr with
      | IrLabel l ->
          if i = 0 || Hashtbl.find_opt refs l <> None then Some instr else None
      | _ -> Some instr)

let build_def_count instrs =
  let tbl = Hashtbl.create 256 in
  List.iter (fun instr ->
    match def_of_instr instr with
    | Some t ->
        let c = match Hashtbl.find_opt tbl t with Some v -> v | None -> 0 in
        Hashtbl.replace tbl t (c + 1)
    | None -> ()
  ) instrs;
  tbl

let is_pure_compute = function
  | IrConst _ | IrCopy _ | IrBinop _ | IrUnop _ -> true
  | _ -> false

let find_back_edges instrs =
  let labels = collect_labels instrs in
  let edges = ref [] in
  List.iteri (fun i instr ->
    match instr with
    | IrJump l | IrBeqz (_, l) | IrBnez (_, l) ->
        (match Hashtbl.find_opt labels l with
         | Some h when h < i -> edges := (h, i) :: !edges
         | _ -> ())
    | _ -> ()
  ) instrs;
  List.sort_uniq compare !edges

let has_external_jump_to_index instrs header_idx loop_tail =
  let rec loop i = function
    | [] -> false
    | instr :: tl ->
        let hit =
          if i >= header_idx || i > loop_tail then false
          else
            match instr with
            | IrJump l | IrBeqz (_, l) | IrBnez (_, l) ->
                (match List.nth_opt instrs header_idx with
                 | Some (IrLabel hl) -> l = hl
                 | _ -> false)
            | _ -> false
        in
        hit || loop (i + 1) tl
  in
  loop 0 instrs

let hoist_loop_invariants_lite instrs =
  let arr = Array.of_list instrs in
  let n = Array.length arr in
  if n = 0 then instrs else
  let def_count = build_def_count instrs in
  let loops =
    find_back_edges instrs
    |> List.sort (fun (h1, _) (h2, _) -> compare h2 h1)
  in
  let keep = Array.make n true in
  let hoist_at = Hashtbl.create 32 in

  let add_hoist h idx =
    let old = match Hashtbl.find_opt hoist_at h with Some xs -> xs | None -> [] in
    Hashtbl.replace hoist_at h (old @ [idx])
  in

  List.iter (fun (h, t) ->
    if h >= 0 && t < n then begin
      let header_is_label =
        match arr.(h) with
        | IrLabel _ -> true
        | _ -> false
      in
      let has_external_jump_entry = has_external_jump_to_index instrs h t in
      let has_inner_label =
        let rec scan i =
          if i >= t then false
          else
            match arr.(i) with
            | IrLabel _ -> true
            | _ -> scan (i + 1)
        in
        scan (h + 1)
      in
      let has_inner_cf =
        let rec scan i =
          if i >= t then false
          else
            match arr.(i) with
            | IrJump _ | IrBeqz _ | IrBnez _ | IrReturn _ -> true
            | _ -> scan (i + 1)
        in
        scan (h + 1)
      in
      if (not header_is_label) || has_external_jump_entry || has_inner_label || has_inner_cf then () else begin
      let defs_in_loop = Hashtbl.create 128 in
      for i = h to t do
        match def_of_instr arr.(i) with
        | Some d -> Hashtbl.replace defs_in_loop d true
        | None -> ()
      done;

      let invariant = Hashtbl.create 128 in
      let changed = ref true in
      while !changed do
        changed := false;
        for i = h to t do
          match arr.(i), def_of_instr arr.(i) with
          | instr, Some d when is_pure_compute instr && keep.(i) ->
              if Hashtbl.find_opt invariant d = None then begin
                let single_def = (match Hashtbl.find_opt def_count d with Some c -> c = 1 | None -> false) in
                if single_def then begin
                  let uses = uses_of_instr instr in
                  let ok_uses =
                    List.for_all (fun u ->
                      Hashtbl.find_opt defs_in_loop u = None || Hashtbl.find_opt invariant u <> None
                    ) uses
                  in
                  if ok_uses then begin
                    Hashtbl.replace invariant d true;
                    changed := true
                  end
                end
              end
          | _ -> ()
        done
      done;

      for i = h to t do
        match def_of_instr arr.(i) with
        | Some d when Hashtbl.find_opt invariant d <> None && is_pure_compute arr.(i) ->
            keep.(i) <- false;
            add_hoist h i
        | _ -> ()
      done
      end
    end
  ) loops;

  let out = ref [] in
  for i = 0 to n - 1 do
    (match Hashtbl.find_opt hoist_at i with
     | Some idxs -> List.iter (fun idx -> out := arr.(idx) :: !out) idxs
     | None -> ());
    if keep.(i) then out := arr.(i) :: !out
  done;
  List.rev !out

let can_run_licm_lite instrs =
  let has_cond =
    List.exists (function IrBeqz _ | IrBnez _ -> true | _ -> false) instrs
  in
  let has_call =
    List.exists (function IrCall _ -> true | _ -> false) instrs
  in
  (* Keep LICM-lite on simpler loops only; complex CFGs stay on safer passes. *)
  not has_call && has_cond

let remove_trivial_copies instrs =
  List.filter (function IrCopy (t, s) when t = s -> false | _ -> true) instrs

let propagate_temp_copies instrs =
  let alias = Hashtbl.create 256 in
  let clear_alias () = Hashtbl.clear alias in
  let rec root t =
    match Hashtbl.find_opt alias t with
    | Some p when p <> t -> root p
    | _ -> t
  in
  let map_use t = root t in
  let out = ref [] in
  let emit i = out := i :: !out in
  List.iter (fun instr ->
    let rewrite =
      match instr with
      | IrCopy (t, s) -> IrCopy (t, map_use s)
      | IrBinop (t, op, a, b) -> IrBinop (t, op, map_use a, map_use b)
      | IrUnop (t, op, s) -> IrUnop (t, op, map_use s)
      | IrStore (v, t) -> IrStore (v, map_use t)
      | IrBeqz (t, l) -> IrBeqz (map_use t, l)
      | IrBnez (t, l) -> IrBnez (map_use t, l)
      | IrCall (res, f, args) -> IrCall (res, f, List.map map_use args)
      | IrReturn (Some t) -> IrReturn (Some (map_use t))
      | x -> x
    in
    (match rewrite with
     | IrCopy (t, s) ->
         if t = s then emit (IrCopy (t, s))
         else (Hashtbl.replace alias t s; emit (IrCopy (t, s)))
     | _ ->
         (match def_of_instr rewrite with
          | Some t -> Hashtbl.remove alias t
          | None -> ());
         (match rewrite with
          | IrCall _ -> clear_alias ()
          | _ when is_cf_boundary rewrite -> clear_alias ()
          | _ -> ());
         emit rewrite)
  ) instrs;
  List.rev !out

let local_cse instrs =
  let bin_tbl = Hashtbl.create 256 in
  let un_tbl = Hashtbl.create 256 in
  let clear_tbls () =
    Hashtbl.clear bin_tbl;
    Hashtbl.clear un_tbl
  in
  let norm_bin op a b =
    (* 交换律运算归一化 key，提升命中率 *)
    match op with
    | "add" | "mul" | "eq" | "ne" | "and" | "or" ->
        if a <= b then (op, a, b) else (op, b, a)
    | _ -> (op, a, b)
  in
  let out = ref [] in
  let emit i = out := i :: !out in
  let kill_temp t =
    let dead_bin = ref [] in
    Hashtbl.iter (fun (op, a, b) dst ->
      if a = t || b = t || dst = t then dead_bin := (op, a, b) :: !dead_bin
    ) bin_tbl;
    List.iter (Hashtbl.remove bin_tbl) !dead_bin;
    let dead_un = ref [] in
    Hashtbl.iter (fun (op, s) dst ->
      if s = t || dst = t then dead_un := (op, s) :: !dead_un
    ) un_tbl;
    List.iter (Hashtbl.remove un_tbl) !dead_un
  in
  List.iter (fun instr ->
    (match def_of_instr instr with
     | Some t -> kill_temp t
     | None -> ());
    match instr with
    | IrBinop (t, op, a, b) ->
        let k = norm_bin op a b in
        (match Hashtbl.find_opt bin_tbl k with
         | Some src -> emit (IrCopy (t, src))
         | None ->
             Hashtbl.replace bin_tbl k t;
             emit instr)
    | IrUnop (t, op, s) ->
        let k = (op, s) in
        (match Hashtbl.find_opt un_tbl k with
         | Some src -> emit (IrCopy (t, src))
         | None ->
             Hashtbl.replace un_tbl k t;
             emit instr)
    | IrCall _ ->
        clear_tbls ();
        emit instr
    | _ when is_cf_boundary instr ->
        clear_tbls ();
        emit instr
    | _ -> emit instr
  ) instrs;
  List.rev !out

let forward_local_store_to_load instrs =
  let env = Hashtbl.create 128 in
  let clear_env () = Hashtbl.clear env in
  let drop_by_temp t =
    let dead = ref [] in
    Hashtbl.iter (fun var src -> if src = t then dead := var :: !dead) env;
    List.iter (Hashtbl.remove env) !dead
  in
  let out = ref [] in
  let emit i = out := i :: !out in
  List.iter (fun instr ->
    (match def_of_instr instr with
     | Some t -> drop_by_temp t
     | None -> ());
    match instr with
    | IrStore (var, t) ->
        Hashtbl.replace env var t;
        emit instr
    | IrLoad (t2, var) ->
        (match Hashtbl.find_opt env var with
         | Some t -> emit (IrCopy (t2, t))
         | None -> emit instr)
    | IrCall _ ->
        clear_env ();
        emit instr
    | _ when is_cf_boundary instr ->
        clear_env ();
        emit instr
    | _ -> emit instr
  ) instrs;
  List.rev !out

let reuse_redundant_loads instrs =
  let last_load = Hashtbl.create 128 in
  let clear_state () = Hashtbl.clear last_load in
  let drop_by_temp t =
    let dead = ref [] in
    Hashtbl.iter (fun var src -> if src = t then dead := var :: !dead) last_load;
    List.iter (Hashtbl.remove last_load) !dead
  in
  let out = ref [] in
  let emit i = out := i :: !out in
  List.iter (fun instr ->
    (match def_of_instr instr with
     | Some t -> drop_by_temp t
     | None -> ());
    match instr with
    | IrLoad (t, var) ->
      (match Hashtbl.find_opt last_load var with
       | Some src -> emit (IrCopy (t, src))
       | None -> emit instr);
      Hashtbl.replace last_load var t
    | IrStore (var, _) ->
      Hashtbl.remove last_load var;
      emit instr
    | IrCall _ ->
      clear_state ();
      emit instr
    | _ when is_cf_boundary instr ->
      clear_state ();
      emit instr
    | _ -> emit instr
  ) instrs;
  List.rev !out

let remove_local_dead_stores globals instrs =
  let arr = Array.of_list instrs in
  let n = Array.length arr in
  let keep = Array.make n true in
  let pending = Hashtbl.create 128 in
  let clear_pending () = Hashtbl.clear pending in
  for i = 0 to n - 1 do
    match arr.(i) with
    | IrStore (var, _) when not (is_global_var globals var) ->
        (match Hashtbl.find_opt pending var with
         | Some prev -> keep.(prev) <- false
         | None -> ());
        Hashtbl.replace pending var i
    | IrLoad (_, var) ->
        Hashtbl.remove pending var
    | IrCall _ -> clear_pending ()
    | _ when is_cf_boundary arr.(i) -> clear_pending ()
    | _ -> ()
  done;
  let out = ref [] in
  for i = 0 to n - 1 do
    if keep.(i) then out := arr.(i) :: !out
  done;
  List.rev !out

let dce_temps instrs =
  let live = Hashtbl.create 256 in
  let add_live t = Hashtbl.replace live t true in
  let is_live t = Hashtbl.find_opt live t <> None in
  let remove_live t = Hashtbl.remove live t in
  let pure_def = function
    | IrConst _ | IrCopy _ | IrBinop _ | IrUnop _ | IrLoad _ -> true
    | _ -> false
  in
  let rec walk acc rev_instrs =
    match rev_instrs with
    | [] -> acc
    | instr :: tl ->
        let uses = uses_of_instr instr in
        let def = def_of_instr instr in
        let keep_instr =
          match instr, def with
          | IrCall (Some t, f, args), Some d when d = t && not (is_live t) ->
              Some (IrCall (None, f, args))
          | _, Some t when pure_def instr && not (is_live t) ->
              None
          | _ -> Some instr
        in
        (match keep_instr with
         | Some i ->
             (match def with Some t -> remove_live t | None -> ());
             List.iter add_live uses;
             walk (i :: acc) tl
         | None ->
             List.iter add_live uses;
             walk acc tl)
  in
  walk [] (List.rev instrs)

let run_opt_round globals instrs =
  let p1 = const_fold_and_simplify instrs in
  let p2 = propagate_temp_copies p1 in
  let p2b = remove_trivial_copies p2 in
  let p3 = local_cse p2b in
  let p3b = if can_run_licm_lite p3 then hoist_loop_invariants_lite p3 else p3 in
  let p4 = reuse_redundant_loads p3b in
  let p5 = forward_local_store_to_load p4 in
  let p6 = remove_local_dead_stores globals p5 in
  let p7 = dce_temps p6 in
  let p7b = remove_trivial_copies p7 in
  let p8 = remove_fallthrough_jumps p7b in
  let p8b = canonicalize_jump_targets p8 in
  let p9 = remove_unreachable p8b in
  let p9b = remove_unused_labels p9 in
  let p10 = dce_temps p9b in
  p10

let optimize_func globals (f : ir_func) : ir_func =
  let rec loop n cur =
    if n = 0 then cur
    else
      let nxt = run_opt_round globals cur in
      if nxt = cur then cur else loop (n - 1) nxt
  in
  { f with ir_body = loop 10 f.ir_body }

let optimize_prog (p : ir_prog) : ir_prog =
  let funcs = List.map (optimize_func p.ir_globals) p.ir_funcs in
  { p with ir_funcs = funcs }

let optimize = optimize_prog
