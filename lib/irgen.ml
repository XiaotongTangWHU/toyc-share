(* irgen.ml — AST → IR 三地址码生成 *)
open Ast
open Ir

(* ========== 生成器状态 ========== *)

type gen_state = {
  temp_count  : int;
  label_count : int;
  var_count   : int;                    (** 局部变量唯一编号计数器 *)
  var_map     : (string * string) list; (** 原名 → IR唯一名（最新声明在表头） *)
  param_names : string list;            (** 当前函数的参数名列表 *)
  loop_stack  : (string * string) list; (** (break_label, continue_label) *)
  func_name   : string;
}

let init_state fname = {
  temp_count  = 0;
  label_count = 0;
  var_count   = 0;
  var_map     = [];
  param_names = [];
  loop_stack  = [];
  func_name   = fname;
}

(* 分配新临时量编号 *)
let fresh_temp st =
  let t = st.temp_count in
  (t, { st with temp_count = t + 1 })

(* 分配新标签名 *)
let fresh_label st prefix =
  let n = st.label_count in
  let lbl = Printf.sprintf "%s_%s%d" st.func_name prefix n in
  (lbl, { st with label_count = n + 1 })

(* 为局部变量/常量分配唯一 IR 名，并压入 var_map *)
let alloc_local_var st orig_name =
  let n = st.var_count in
  let uname = Printf.sprintf "%s__v%d" orig_name n in
  let st' = { st with
    var_count = n + 1;
    var_map   = (orig_name, uname) :: st.var_map;
  } in
  (uname, st')

(* 查找变量当前的 IR 唯一名；找不到则视为全局变量，保留原名 *)
let resolve_var st name =
  (* 优先检查是否是参数 *)
  if List.mem name st.param_names then name
  else (
    match List.assoc_opt name st.var_map with
    | Some uname -> uname
    | None       -> name
  )

(* ========== 表达式生成 ========== *)
(* 返回 (result_temp, 指令列表, 新状态) *)

let rec gen_expr (st : gen_state) (e : expr)
    : int * ir_instr list * gen_state =
  match e with

  | Num n ->
      let (t, st') = fresh_temp st in
      (t, [IrConst (t, n)], st')

  | Var x ->
      let uname = resolve_var st x in
      let (t, st') = fresh_temp st in
      (t, [IrLoad (t, uname)], st')

  | Unary (Plus, e1) ->
      (* +e 与 e 等价，无需额外指令 *)
      gen_expr st e1

  | Unary (Minus, e1) ->
      let (t1, c1, st1) = gen_expr st e1 in
      let (t, st2) = fresh_temp st1 in
      (t, c1 @ [IrUnop (t, "neg", t1)], st2)

  | Unary (Not, e1) ->
      let (t1, c1, st1) = gen_expr st e1 in
      let (t, st2) = fresh_temp st1 in
      (t, c1 @ [IrUnop (t, "not", t1)], st2)

  (* ---- 短路 AND ---- *)
  | Binary (And, e1, e2) ->
      let (t,         st0) = fresh_temp st in
      let (false_lbl, st1) = fresh_label st0 "and_false" in
      let (end_lbl,   st2) = fresh_label st1 "and_end"   in
      let (t1, c1, st3) = gen_expr st2 e1 in
      let (t2, c2, st4) = gen_expr st3 e2 in
      (t,
       c1 @ [IrBeqz (t1, false_lbl)] @
       c2 @ [IrBeqz (t2, false_lbl);
             IrConst (t, 1); IrJump end_lbl;
             IrLabel false_lbl; IrConst (t, 0);
             IrLabel end_lbl],
       st4)

  (* ---- 短路 OR ---- *)
  | Binary (Or, e1, e2) ->
      let (t,        st0) = fresh_temp st in
      let (true_lbl, st1) = fresh_label st0 "or_true" in
      let (end_lbl,  st2) = fresh_label st1 "or_end"  in
      let (t1, c1, st3) = gen_expr st2 e1 in
      let (t2, c2, st4) = gen_expr st3 e2 in
      (t,
       c1 @ [IrBnez (t1, true_lbl)] @
       c2 @ [IrBnez (t2, true_lbl);
             IrConst (t, 0); IrJump end_lbl;
             IrLabel true_lbl; IrConst (t, 1);
             IrLabel end_lbl],
       st4)

  (* ---- 普通二元运算 ---- *)
  | Binary (op, e1, e2) ->
      let (t1, c1, st1) = gen_expr st  e1 in
      let (t2, c2, st2) = gen_expr st1 e2 in
      let (t,  st3)     = fresh_temp st2 in
      let op_str = match op with
        | Add -> "add" | Sub -> "sub" | Mul -> "mul"
        | Div -> "div" | Mod -> "mod"
        | Lt  -> "lt"  | Gt  -> "gt"
        | Leq -> "le"  | Geq -> "ge"
        | Eq  -> "eq"  | Neq -> "ne"
        | And | Or -> assert false
      in
      (t, c1 @ c2 @ [IrBinop (t, op_str, t1, t2)], st3)

  (* ---- 函数调用 ---- *)
  | Call (fname, args) ->
      (* 按顺序求值各实参 *)
      let (arg_temps, arg_code, st') =
        List.fold_left (fun (ts, codes, s) a ->
          let (ta, ca, s') = gen_expr s a in
          (ts @ [ta], codes @ ca, s')
        ) ([], [], st) args
      in
      let (t, st'') = fresh_temp st' in
      (t, arg_code @ [IrCall (Some t, fname, arg_temps)], st'')


(* ========== 语句生成 ========== *)
(* 返回 (指令列表, 新状态) *)

let rec gen_stmt (st : gen_state) (s : stmt)
    : ir_instr list * gen_state =
  match s with

  | EmptyStmt -> ([], st)

  | ExprStmt e ->
      let (_t, code, st') = gen_expr st e in
      (code, st')

  | DeclStmt d ->
      (* 先求初始化表达式，再分配唯一变量名并 Store *)
      let (t, code, st') = gen_expr st d.init in
      let (uname, st'')  = alloc_local_var st' d.name in
      (code @ [IrStore (uname, t)], st'')

  | AssignStmt (x, e) ->
      let (t, code, st') = gen_expr st e in
      let uname = resolve_var st' x in
      (code @ [IrStore (uname, t)], st')

  | BlockStmt b ->
      gen_block st b

  | IfStmt (cond, then_s, None) ->
      let (t, cond_code, st1) = gen_expr st cond in
      let (end_lbl, st2)      = fresh_label st1 "if_end" in
      let (then_code, st3)    = gen_stmt st2 then_s in
      (cond_code @ [IrBeqz (t, end_lbl)] @ then_code @ [IrLabel end_lbl],
       st3)

  | IfStmt (cond, then_s, Some else_s) ->
      let (t, cond_code, st1) = gen_expr st cond in
      let (else_lbl, st2)     = fresh_label st1 "else"   in
      let (end_lbl,  st3)     = fresh_label st2 "if_end" in
      let (then_code, st4)    = gen_stmt st3 then_s in
      let (else_code, st5)    = gen_stmt st4 else_s in
      (cond_code @
       [IrBeqz (t, else_lbl)] @
       then_code @
       [IrJump end_lbl; IrLabel else_lbl] @
       else_code @
       [IrLabel end_lbl],
       st5)

  | WhileStmt (cond, body) ->
      let (loop_lbl, st1) = fresh_label st  "while_cond" in
      let (end_lbl,  st2) = fresh_label st1 "while_end"  in
      (* 将当前循环的出口/继续标签压栈，供 break/continue 使用 *)
      let st3 = { st2 with loop_stack = (end_lbl, loop_lbl) :: st2.loop_stack } in
      let (t,         cond_code, st4) = gen_expr st3 cond in
      let (body_code, st5)            = gen_stmt st4 body in
      let st6 = { st5 with loop_stack = List.tl st5.loop_stack } in
      ([IrLabel loop_lbl] @
       cond_code @ [IrBeqz (t, end_lbl)] @
       body_code @ [IrJump loop_lbl; IrLabel end_lbl],
       st6)

  | BreakStmt ->
      (match st.loop_stack with
       | (end_lbl, _) :: _ -> ([IrJump end_lbl], st)
       | [] -> failwith "break outside loop")

  | ContinueStmt ->
      (match st.loop_stack with
       | (_, loop_lbl) :: _ -> ([IrJump loop_lbl], st)
       | [] -> failwith "continue outside loop")

  | ReturnStmt None ->
      ([IrReturn None], st)

  | ReturnStmt (Some e) ->
      let (t, code, st') = gen_expr st e in
      (code @ [IrReturn (Some t)], st')


(* ---- 语句块：进入时保存 var_map，离开时恢复（模拟作用域） ---- *)
and gen_block (st : gen_state) (b : block) : ir_instr list * gen_state =
  let saved_var_map = st.var_map in
  let saved_param_names = st.param_names in
  let (code, st') =
    List.fold_left (fun (acc, s) stmt ->
      let (c, s') = gen_stmt s stmt in
      (acc @ c, s')
    ) ([], st) b.stmts
  in
  (* 离开作用域：var_map 回滚到块入口，但保留参数 *)
  let final_var_map =
    List.filter (fun (name, _) -> List.mem name saved_param_names) st'.var_map
  in
  (code, { st' with var_map = saved_var_map @ final_var_map })


(* ========== 全局初始化表达式编译期求值 ========== *)
(* const_env: 已知全局常量名 -> 值，用于支持常量引用已声明的其他全局常量 *)
(* 语义分析已确保全局初始化表达式是编译期常量 *)

let rec eval_const (const_env : (string * int) list) (e : expr) : int =
  let i32_wrap x =
    let y = Int64.logand (Int64.of_int x) 0xFFFF_FFFFL in
    if Int64.compare y 0x8000_0000L >= 0 then
      Int64.to_int (Int64.sub y 0x1_0000_0000L)
    else
      Int64.to_int y
  in
  let i32_add a b = i32_wrap (a + b) in
  let i32_sub a b = i32_wrap (a - b) in
  let i32_mul a b = i32_wrap (a * b) in
  let i32_div a b = i32_wrap (a / b) in
  let i32_mod a b = i32_wrap (a mod b) in
  let i32_neg a = i32_wrap (-a) in
  let ev e = eval_const const_env e in
  match e with
  | Num n   -> i32_wrap n
  | Var x   ->
      (match List.assoc_opt x const_env with
       | Some v -> v
       | None   -> failwith ("non-const variable '" ^ x ^ "' in global initializer"))
  | Unary (Plus,  e1)     -> i32_wrap (ev e1)
  | Unary (Minus, e1)     -> i32_neg (ev e1)
  | Unary (Not,   e1)     -> if i32_wrap (ev e1) = 0 then 1 else 0
  | Binary (Add,  e1, e2) -> i32_add (ev e1) (ev e2)
  | Binary (Sub,  e1, e2) -> i32_sub (ev e1) (ev e2)
  | Binary (Mul,  e1, e2) -> i32_mul (ev e1) (ev e2)
  | Binary (Div,  e1, e2) -> i32_div (ev e1) (ev e2)
  | Binary (Mod,  e1, e2) -> i32_mod (ev e1) (ev e2)
  | Binary (Lt,   e1, e2) -> if i32_wrap (ev e1) <  i32_wrap (ev e2) then 1 else 0
  | Binary (Gt,   e1, e2) -> if i32_wrap (ev e1) >  i32_wrap (ev e2) then 1 else 0
  | Binary (Leq,  e1, e2) -> if i32_wrap (ev e1) <= i32_wrap (ev e2) then 1 else 0
  | Binary (Geq,  e1, e2) -> if i32_wrap (ev e1) >= i32_wrap (ev e2) then 1 else 0
  | Binary (Eq,   e1, e2) -> if i32_wrap (ev e1) =  i32_wrap (ev e2) then 1 else 0
  | Binary (Neq,  e1, e2) -> if i32_wrap (ev e1) <> i32_wrap (ev e2) then 1 else 0
  | Binary (And,  e1, e2) ->
      if i32_wrap (ev e1) <> 0 && i32_wrap (ev e2) <> 0 then 1 else 0
  | Binary (Or,   e1, e2) ->
      if i32_wrap (ev e1) <> 0 || i32_wrap (ev e2) <> 0 then 1 else 0
  | _ -> failwith "not a compile-time constant"


(* ========== 函数生成 ========== *)

let gen_func (f : func_def) : ir_func =
  let st = init_state f.name in
  (* 将形参名加入 param_names 和 var_map *)
  let param_names = List.map (fun (p : param) -> p.name) f.params in
  let param_var_map = List.map (fun name -> (name, name)) param_names in
  let st_with_params = {
    st with
      param_names = param_names;
      var_map = param_var_map @ st.var_map;
  } in
  (* 生成函数体 *)
  let (body_code, _) =
    List.fold_left (fun (acc, s) stmt ->
      let (c, s') = gen_stmt s stmt in
      (acc @ c, s')
    ) ([], st_with_params) f.body.stmts
  in
  {
    ir_name   = f.name;
    ir_params = param_names;
    ir_body   = body_code;
  }


(* ========== 编译单元生成 ========== *)

let gen_prog (cu : comp_unit) : ir_prog =
  (* 顺序处理全局声明，边求值边把已知常量值加入 const_env，
     以支持后续全局常量的初始化表达式引用前面的全局常量 *)
  let (globals, _const_env) =
    List.fold_left (fun (acc, env) top ->
      match top with
      | Ast.GlobalDecl d ->
          let v = eval_const env d.init in
          let g = { g_name = d.name; g_init = v; g_is_const = d.is_const } in
          (* 无论 var 还是 const，都放入 env，方便后续常量引用 *)
          (acc @ [g], (d.name, v) :: env)
      | Ast.FuncDef _ ->
          (acc, env)
    ) ([], []) cu
  in
  let funcs =
    List.filter_map (function
      | Ast.GlobalDecl _ -> None
      | Ast.FuncDef f    -> Some (gen_func f)
    ) cu
  in
  { ir_globals = globals; ir_funcs = funcs }

(* ========== -opt 专用 IR 重写（保守 mem2reg 风格） ========== *)

let is_cf_boundary = function
  | IrLabel _ | IrJump _ | IrBeqz _ | IrBnez _ | IrReturn _ -> true
  | _ -> false

let collect_jump_targets (instrs : ir_instr list) : (string, bool) Hashtbl.t =
  let tbl = Hashtbl.create 64 in
  List.iter (function
    | IrJump l | IrBeqz (_, l) | IrBnez (_, l) -> Hashtbl.replace tbl l true
    | _ -> ()
  ) instrs;
  tbl

let rewrite_func_for_opt (globals : string list) (f : ir_func) : ir_func =
  let is_global_name v = List.mem v globals in
  let is_local_name v = not (is_global_name v) in
  let jump_targets = collect_jump_targets f.ir_body in
  let env = Hashtbl.create 64 in      (* local var -> current temp *)
  let pending = Hashtbl.create 64 in  (* delayed local store var -> temp *)
  let pending_order = ref [] in
  let out = ref [] in
  let emit i = out := i :: !out in
  let touch_pending v =
    if not (List.mem v !pending_order) then pending_order := !pending_order @ [v]
  in
  let barrier_label l = Hashtbl.find_opt jump_targets l <> None in
  let flush_pending () =
    List.iter (fun v ->
      match Hashtbl.find_opt pending v with
      | Some t -> emit (IrStore (v, t))
      | None -> ()
    ) !pending_order;
    Hashtbl.clear pending
    ; pending_order := []
  in
  let clear_env () = Hashtbl.clear env in

  List.iter (fun instr ->
    match instr with
    | IrStore (v, t) when is_local_name v ->
        Hashtbl.replace env v t;
      Hashtbl.replace pending v t;
      touch_pending v

    | IrLoad (t, v) when is_local_name v ->
        (match Hashtbl.find_opt env v with
         | Some s -> emit (IrCopy (t, s))
         | None -> emit instr;
                   Hashtbl.replace env v t)

    | IrCall _ ->
        (* 控制流和调用点先物化本地写入，避免跨边界不一致 *)
        flush_pending ();
        clear_env ();
        emit instr

    | IrJump _ | IrBeqz _ | IrBnez _ | IrReturn _ ->
      flush_pending ();
      clear_env ();
      emit instr

    | IrLabel l when barrier_label l ->
      (* 仅在可能有多前驱汇合的标签处保守物化 *)
      flush_pending ();
      clear_env ();
      emit instr

    | IrLabel _ ->
      emit instr

    | _ -> emit instr
  ) f.ir_body;

  flush_pending ();
  { f with ir_body = List.rev !out }

let gen_prog_opt (cu : comp_unit) : ir_prog =
  let base = gen_prog cu in
  let global_names = List.map (fun g -> g.g_name) base.ir_globals in
  let funcs = List.map (rewrite_func_for_opt global_names) base.ir_funcs in
  { base with ir_funcs = funcs }