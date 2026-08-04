open Ast
open Symbol

let rec eval_const (st : t) (e : expr) : int option =
  let ev = eval_const st in
  match e with
  | Num n -> Some n
  | Var name ->
      (match lookup st name with
       | Some { kind = ConstKind v; _ } -> Some v
       | _ -> None)
  | Unary (op, e1) ->
      (match ev e1 with
       | Some v ->
           (match op with
            | Plus -> Some v
            | Minus -> Some (-v)
            | Not -> Some (if v = 0 then 1 else 0))
       | None -> None)
  | Binary (op, e1, e2) ->
      (match ev e1, ev e2 with
       | Some v1, Some v2 ->
           (match op with
            | Add -> Some (v1 + v2)
            | Sub -> Some (v1 - v2)
            | Mul -> Some (v1 * v2)
            | Div -> if v2 = 0 then failwith "division by zero" else Some (v1 / v2)
            | Mod -> if v2 = 0 then failwith "modulo by zero" else Some (v1 mod v2)
            | Lt  -> Some (if v1 < v2 then 1 else 0)
            | Gt  -> Some (if v1 > v2 then 1 else 0)
            | Leq -> Some (if v1 <= v2 then 1 else 0)
            | Geq -> Some (if v1 >= v2 then 1 else 0)
            | Eq  -> Some (if v1 = v2 then 1 else 0)
            | Neq -> Some (if v1 <> v2 then 1 else 0)
            | And -> Some (if v1 <> 0 && v2 <> 0 then 1 else 0)
            | Or  -> Some (if v1 <> 0 || v2 <> 0 then 1 else 0))
       | _ -> None)
  | Call _ -> None

let rec expr_type (st : t) (allow_void_result : bool) (e : expr) : typ =
  match e with
  | Num _ -> Int
  | Var name ->
      (match lookup st name with
       | None -> failwith ("undeclared identifier: " ^ name)
       | Some { kind = VarKind | ConstKind _ | ParamKind; _ } -> Int
       | Some { kind = FuncKind _; _ } -> failwith ("function used as value: " ^ name))
  | Unary (_, e1) ->
      let t1 = expr_type st allow_void_result e1 in
      if t1 <> Int then failwith "unary operator requires int operand";
      Int
  | Binary (_, e1, e2) ->
      let t1 = expr_type st allow_void_result e1 in
      let t2 = expr_type st allow_void_result e2 in
      if t1 <> Int || t2 <> Int then failwith "binary operator requires int operands";
      Int
  | Call (name, args) ->
      (match lookup st name with
       | None -> failwith ("undeclared function: " ^ name)
       | Some { kind = FuncKind { ret; param_types }; _ } ->
           if List.length args <> List.length param_types then
             failwith ("argument count mismatch in call to " ^ name);
           List.iter2 (fun arg expected_t ->
             let t = expr_type st allow_void_result arg in
             if t <> expected_t then
               failwith ("argument type mismatch in call to " ^ name)
           ) args param_types;
           if ret = Void && not allow_void_result then
             failwith ("void function used in expression: " ^ name);
           ret
       | Some _ -> failwith (name ^ " is not a function"))

let rec stmt_has_must_return (s : stmt) : bool =
  match s with
  | ReturnStmt _ -> true
  | BlockStmt b -> block_has_must_return b
  | IfStmt (_, then_s, Some else_s) ->
      stmt_has_must_return then_s && stmt_has_must_return else_s
  | _ -> false

and block_has_must_return (b : block) : bool =
  let rec go = function
    | [] -> false
    | s :: tl -> if stmt_has_must_return s then true else go tl
  in
  go b.stmts

let rec check_stmt (st : t) (ret_type : typ) (in_loop : bool) (s : stmt) : t =
  match s with
  | EmptyStmt -> st
  | ExprStmt e ->
      ignore (expr_type st true e);
      st
  | DeclStmt d ->
      if d.typ <> Int then failwith "only int declarations are supported";
      (match lookup_current st d.name with
       | Some _ -> failwith ("duplicate declaration: " ^ d.name)
       | None -> ());
      let init_t = expr_type st false d.init in
      if init_t <> Int then failwith "initializer must be int";
      let kind =
        if d.is_const then
          match eval_const st d.init with
          | Some v -> ConstKind v
          | None -> failwith ("const initializer is not compile-time constant: " ^ d.name)
        else VarKind
      in
      insert st { name = d.name; kind }
  | AssignStmt (name, e) ->
      (match lookup st name with
       | None -> failwith ("undeclared variable: " ^ name)
       | Some { kind = ConstKind _; _ } -> failwith ("cannot assign to const: " ^ name)
       | Some { kind = FuncKind _; _ } -> failwith ("cannot assign to function: " ^ name)
       | Some { kind = VarKind | ParamKind; _ } -> ());
      let t = expr_type st false e in
      if t <> Int then failwith "assignment requires int expression";
      st
  | BlockStmt b ->
      let st_in = enter_scope st in
      let st_out = check_block st_in ret_type in_loop b in
      ignore st_out;
      st
  | IfStmt (cond, then_s, else_s) ->
      let tc = expr_type st false cond in
      if tc <> Int then failwith "if condition must be int";
      ignore (check_stmt st ret_type in_loop then_s);
      Option.iter (fun s2 -> ignore (check_stmt st ret_type in_loop s2)) else_s;
      st
  | WhileStmt (cond, body) ->
      let tc = expr_type st false cond in
      if tc <> Int then failwith "while condition must be int";
      ignore (check_stmt st ret_type true body);
      st
  | BreakStmt ->
      if not in_loop then failwith "break outside loop";
      st
  | ContinueStmt ->
      if not in_loop then failwith "continue outside loop";
      st
  | ReturnStmt None ->
      if ret_type <> Void then failwith "int function must return a value";
      st
  | ReturnStmt (Some e) ->
      if ret_type <> Int then failwith "void function cannot return a value";
      let t = expr_type st false e in
      if t <> Int then failwith "return expression must be int";
      st

and check_block (st : t) (ret_type : typ) (in_loop : bool) (b : block) : t =
  List.fold_left (fun acc stmt -> check_stmt acc ret_type in_loop stmt) st b.stmts

let check_function (global_st : t) (f : func_def) : unit =
  let st0 = enter_scope global_st in
  let st1 =
    List.fold_left (fun st (p : param) ->
      if p.typ <> Int then failwith "only int parameters are supported";
      insert st { name = p.name; kind = ParamKind }
    ) st0 f.params
  in
  ignore (check_block st1 f.ret_type false f.body);
  if f.ret_type = Int && not (block_has_must_return f.body) then
    failwith ("int function must return a value: " ^ f.name)

let check (cu : comp_unit) : unit =
  let st0 = init () in

  let st1 =
    List.fold_left (fun st top ->
      match top with
      | GlobalDecl d ->
          if d.typ <> Int then failwith "only int globals are supported";
          let kind =
            if d.is_const then
              match eval_const st d.init with
              | Some v -> ConstKind v
              | None -> failwith ("global const initializer is not compile-time constant: " ^ d.name)
            else VarKind
          in
          insert st { name = d.name; kind }
      | FuncDef f ->
          let param_types = List.map (fun (p : param) -> p.typ) f.params in
          let kind = FuncKind { ret = f.ret_type; param_types } in
          insert st { name = f.name; kind }
    ) st0 cu
  in

  (match lookup st1 "main" with
   | Some { kind = FuncKind { ret = Int; param_types = [] }; _ } -> ()
   | Some { kind = FuncKind _; _ } -> failwith "main must be 'int main()'"
   | _ -> failwith "missing main function");

  List.iter (function
    | GlobalDecl _ -> ()
    | FuncDef f -> check_function st1 f
  ) cu
