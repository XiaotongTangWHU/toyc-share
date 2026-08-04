(* ir.ml — 中间表示（三地址码 Three-Address Code） *)

(** IR 指令集
    所有变量（局部/参数/全局）统一用字符串名引用，
    通过 IrLoad/IrStore 访问；运算结果存入编号临时量 t_n。 *)
type ir_instr =
  | IrConst  of int * int                      (** t_n = imm          立即数赋值 *)
  | IrCopy   of int * int                      (** t_n = t_m          寄存器复制 *)
  | IrBinop  of int * string * int * int       (** t_n = t_m op t_k   二元运算   *)
  | IrUnop   of int * string * int             (** t_n = op t_m       一元运算   *)
  | IrLoad   of int * string                   (** t_n = load(var)    加载变量   *)
  | IrStore  of string * int                   (** var = t_n          存储变量   *)
  | IrLabel  of string                         (** label:             标签定义   *)
  | IrJump   of string                         (** goto label         无条件跳转 *)
  | IrBeqz   of int * string                   (** if t_n==0 goto l   为零跳转   *)
  | IrBnez   of int * string                   (** if t_n!=0 goto l   非零跳转   *)
  | IrCall   of int option * string * int list (** [t_n =] call f(…)  函数调用   *)
  | IrReturn of int option                     (** return [t_n]       函数返回   *)

(** IR 函数 *)
type ir_func = {
  ir_name   : string;       (** 函数名 *)
  ir_params : string list;  (** 形参名列表（顺序与声明一致） *)
  ir_body   : ir_instr list;(** 指令序列 *)
}

(** 全局变量 / 常量条目 *)
type ir_global = {
  g_name     : string;
  g_init     : int;         (** 编译期初值 *)
  g_is_const : bool;
}

(** IR 程序 *)
type ir_prog = {
  ir_globals : ir_global list;
  ir_funcs   : ir_func list;
}

(* ========== 打印工具 ========== *)

let string_of_instr = function
  | IrConst (t, n)            -> Printf.sprintf "  t%d = %d" t n
  | IrCopy  (t, s)            -> Printf.sprintf "  t%d = t%d" t s
  | IrBinop (t, op, s1, s2)  -> Printf.sprintf "  t%d = t%d %s t%d" t s1 op s2
  | IrUnop  (t, op, s)        -> Printf.sprintf "  t%d = %s t%d" t op s
  | IrLoad  (t, x)            -> Printf.sprintf "  t%d = load(%s)" t x
  | IrStore (x, t)            -> Printf.sprintf "  store(%s) = t%d" x t
  | IrLabel l                 -> l ^ ":"
  | IrJump  l                 -> Printf.sprintf "  jump %s" l
  | IrBeqz  (t, l)            -> Printf.sprintf "  if t%d == 0 goto %s" t l
  | IrBnez  (t, l)            -> Printf.sprintf "  if t%d != 0 goto %s" t l
  | IrCall  (res, f, args)    ->
      let as_ = String.concat ", " (List.map (Printf.sprintf "t%d") args) in
      (match res with
       | Some t -> Printf.sprintf "  t%d = call %s(%s)" t f as_
       | None   -> Printf.sprintf "  call %s(%s)" f as_)
  | IrReturn None             -> "  return"
  | IrReturn (Some t)         -> Printf.sprintf "  return t%d" t

let print_prog (p : ir_prog) =
  if p.ir_globals <> [] then begin
    List.iter (fun g ->
      if g.g_is_const then
        Printf.printf "const %s = %d\n" g.g_name g.g_init
      else
        Printf.printf "global %s = %d\n" g.g_name g.g_init
    ) p.ir_globals;
    print_newline ()
  end;
  List.iter (fun f ->
    Printf.printf "func %s(%s):\n" f.ir_name
      (String.concat ", " f.ir_params);
    List.iter (fun i ->
      Printf.printf "%s\n" (string_of_instr i)
    ) f.ir_body;
    print_newline ()
  ) p.ir_funcs
