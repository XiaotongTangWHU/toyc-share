(* symbol.ml — 符号表模块 *)
open Ast

(* ---------- 符号种类 ---------- *)
type symbol_kind =
  | VarKind                          (* 变量（全局/局部统一，作用域区分） *)
  | ConstKind of int                 (* 常量，带编译期确定的值 *)
  | ParamKind                        (* 函数形参 *)
  | FuncKind of {                    (* 函数 *)
      ret : typ;                     (* 返回值类型 *)
      param_types : typ list;        (* 形参类型列表 *)
    }

(* ---------- 符号条目 ---------- *)
type symbol_entry = {
  name : string;
  kind : symbol_kind;
}

(* ---------- 一层作用域 ---------- *)
module Scope = Map.Make(String)

(* ---------- 作用域栈 ---------- *)
type t =symbol_entry Scope.t list

(* ---------- 创建空符号表 ---------- *)
let init () : t = [Scope.empty]

(* ---------- 进入新作用域 ---------- *)
let enter_scope (st : t) : t =
  Scope.empty :: st

(* ---------- 离开当前作用域 ---------- *)
let leave_scope (st : t) : t =
  match st with
  | [] -> failwith "scope stack underflow"
  | _ :: rest -> rest

(* ---------- 插入符号（自动检查重复声明） ---------- *)
let insert (st : t) (entry : symbol_entry) : t =
  match st with
  | [] -> failwith "no active scope"
  | top :: rest ->
    if Scope.mem entry.name top then
      failwith ("duplicate declaration: " ^ entry.name)
    else
      Scope.add entry.name entry top :: rest

(* ---------- 查找符号（返回 option，让调用方决定如何处理） ---------- *)
let rec lookup (st : t) (name : string) : symbol_entry option =
  match st with
  | [] -> None
  | top :: rest ->
    match Scope.find_opt name top with
    | Some _ as result -> result
    | None -> lookup rest name

(* ---------- 在当前作用域查找（用于判断重复声明） ---------- *)
let lookup_current (st : t) (name : string) : symbol_entry option =
  match st with
  | [] -> None
  | top :: _ -> Scope.find_opt name top