(* lib/codegen.ml — RISC-V 代码生成器 *)

(* ============ 全局变量跟踪 ============ *)

let global_vars = ref []

let is_global var =
  List.mem var !global_vars

(* ============ 辅助函数 ============ *)

let is_imm12 n =
  n >= -2048 && n <= 2047

let rec emit_add_sp delta =
  if delta = 0 then ""
  else if delta > 2047 then
    "  addi sp, sp, 2047\n" ^ emit_add_sp (delta - 2047)
  else if delta < -2048 then
    "  addi sp, sp, -2048\n" ^ emit_add_sp (delta + 2048)
  else
    Printf.sprintf "  addi sp, sp, %d\n" delta

let load_from_sp reg offset =
  if is_imm12 offset then
    Printf.sprintf "  lw %s, %d(sp)\n" reg offset
  else
    Printf.sprintf "  li t3, %d\n  add t3, sp, t3\n  lw %s, 0(t3)\n" offset reg

let store_to_sp reg offset =
  if is_imm12 offset then
    Printf.sprintf "  sw %s, %d(sp)\n" reg offset
  else
    Printf.sprintf "  li t3, %d\n  add t3, sp, t3\n  sw %s, 0(t3)\n" offset reg

let temp_offset n = 4 * (n + 1)

let load_temp_to temp_regs reg n shift =
  match Hashtbl.find_opt temp_regs n with
  | Some r when r = reg -> ""
  | Some r -> Printf.sprintf "  mv %s, %s\n" reg r
  | None -> load_from_sp reg (temp_offset n + shift)

let store_temp_from temp_regs reg n =
  match Hashtbl.find_opt temp_regs n with
  | Some r when r = reg -> ""
  | Some r -> Printf.sprintf "  mv %s, %s\n" r reg
  | None -> store_to_sp reg (temp_offset n)

let load_temp temp_regs n =
  load_temp_to temp_regs "a0" n 0

let store_temp temp_regs n =
  store_temp_from temp_regs "a0" n

let temp_reg temp_regs n =
  Hashtbl.find_opt temp_regs n

(* 消除紧邻的 sw r,N(sp) ; lw r,N(sp) — sw 不修改源寄存器，lw 是冗余的 *)
let peephole_asm asm =
  let lines = String.split_on_char '\n' asm in
  let arr   = Array.of_list lines in
  let n     = Array.length arr in
  let buf   = Buffer.create (String.length asm) in
  let i     = ref 0 in
  while !i < n do
    let line = arr.(!i) in
    let cur  = String.trim line in
    let clen = String.length cur in
    let next = if !i + 1 < n then String.trim arr.(!i + 1) else "" in
    let add_line s = Buffer.add_string buf (s ^ "\n") in
    if clen > 3 && String.sub cur 0 3 = "mv " then (
      let rest = String.sub cur 3 (clen - 3) in
      match String.split_on_char ',' rest with
      | [dst; src] when String.trim dst = String.trim src ->
          i := !i + 1
      | _ -> add_line line; i := !i + 1
    ) else if !i + 1 < n && clen > 3 && String.sub cur 0 3 = "sw " &&
              String.length next > 3 && String.sub next 0 3 = "lw " &&
              String.sub cur 3 (clen - 3) = String.sub next 3 (String.length next - 3) then (
      add_line line;
      i := !i + 2
    ) else (
      add_line line;
      i := !i + 1
    )
  done;
  Buffer.contents buf

(* ============ 带变量支持的指令生成 ============ *)

let gen_instr_with_vars instr var_map var_regs temp_regs =
  match instr with
  | Ir.IrConst (t, n) ->
      (match Hashtbl.find_opt temp_regs t with
       | Some r -> Printf.sprintf "  li %s, %d\n" r n
       | None -> Printf.sprintf "  li a0, %d\n%s" n (store_temp temp_regs t))

  | Ir.IrCopy (t, s) ->
      if t = s then ""
      else
        (match Hashtbl.find_opt temp_regs t, Hashtbl.find_opt temp_regs s with
         | Some rt, Some rs when rt = rs -> ""
         | Some rt, Some rs -> Printf.sprintf "  mv %s, %s\n" rt rs
         | Some rt, None -> load_from_sp "a0" (temp_offset s) ^ Printf.sprintf "  mv %s, a0\n" rt
         | None, Some rs -> store_to_sp rs (temp_offset t)
         | None, None -> load_from_sp "a0" (temp_offset s) ^ store_to_sp "a0" (temp_offset t))

  | Ir.IrBinop (t, op, a, b) ->
    (match temp_reg temp_regs t, temp_reg temp_regs a, temp_reg temp_regs b with
     | Some rt, Some ra, Some rb ->
         (match op with
          | "+" | "add" -> Printf.sprintf "  add %s, %s, %s\n" rt ra rb
          | "-" | "sub" -> Printf.sprintf "  sub %s, %s, %s\n" rt ra rb
          | "*" | "mul" -> Printf.sprintf "  mul %s, %s, %s\n" rt ra rb
          | "/" | "div" -> Printf.sprintf "  div %s, %s, %s\n" rt ra rb
          | "%" | "mod" -> Printf.sprintf "  rem %s, %s, %s\n" rt ra rb
          | "gt" -> Printf.sprintf "  slt %s, %s, %s\n" rt rb ra
          | "lt" -> Printf.sprintf "  slt %s, %s, %s\n" rt ra rb
          | "ge" -> Printf.sprintf "  slt %s, %s, %s\n  xori %s, %s, 1\n" rt ra rb rt rt
          | "le" -> Printf.sprintf "  slt %s, %s, %s\n  xori %s, %s, 1\n" rt rb ra rt rt
          | "eq" -> Printf.sprintf "  sub %s, %s, %s\n  seqz %s, %s\n" rt ra rb rt rt
          | "ne" -> Printf.sprintf "  sub %s, %s, %s\n  snez %s, %s\n" rt ra rb rt rt
          | "&&" | "and" -> Printf.sprintf "  snez %s, %s\n  snez t3, %s\n  and %s, %s, t3\n" rt ra rb rt rt
          | "||" | "or" -> Printf.sprintf "  or %s, %s, %s\n  snez %s, %s\n" rt ra rb rt rt
          | _ -> failwith ("Unknown binary operator: " ^ op))
     | _ ->
         let asm =
           load_temp_to temp_regs "a0" a 0 ^
           load_temp_to temp_regs "a1" b 0 ^
           (match op with
            | "+" | "add" -> "  add a0, a0, a1\n"
            | "-" | "sub" -> "  sub a0, a0, a1\n"
            | "*" | "mul" -> "  mul a0, a0, a1\n"
            | "/" | "div" -> "  div a0, a0, a1\n"
            | "%" | "mod" -> "  rem a0, a0, a1\n"
            | "gt" -> "  slt a0, a1, a0\n"
            | "lt" -> "  slt a0, a0, a1\n"
            | "ge" -> "  slt a0, a0, a1\n  xori a0, a0, 1\n"
            | "le" -> "  slt a0, a1, a0\n  xori a0, a0, 1\n"
            | "eq" -> "  sub a0, a1, a0\n  seqz a0, a0\n"
            | "ne" -> "  sub a0, a1, a0\n  snez a0, a0\n"
            | "&&" | "and" ->
                "  snez a0, a0\n  snez a1, a1\n  and a0, a0, a1\n"
            | "||" | "or" ->
                "  or a0, a0, a1\n  snez a0, a0\n"
            | _ -> failwith ("Unknown binary operator: " ^ op)) ^
           store_temp temp_regs t
         in
         asm)

  | Ir.IrUnop (t, op, s) ->
      (match temp_reg temp_regs t, temp_reg temp_regs s with
       | Some rt, Some rs ->
           (match op with
            | "neg" -> Printf.sprintf "  neg %s, %s\n" rt rs
            | "not" -> Printf.sprintf "  seqz %s, %s\n" rt rs
            | _ -> failwith ("Unknown unary operator: " ^ op))
       | _ ->
           load_temp temp_regs s ^
           (match op with
            | "neg" -> "  neg a0, a0\n"
            | "not" -> "  seqz a0, a0\n"
            | _ -> failwith ("Unknown unary operator: " ^ op)) ^
           store_temp temp_regs t)

  | Ir.IrLoad (t, var) ->
      if is_global var then
        Printf.sprintf "  la a0, %s\n  lw a0, 0(a0)\n%s" var (store_temp temp_regs t)
      else
        (match Hashtbl.find_opt var_regs var with
         | Some vr ->
             (match Hashtbl.find_opt temp_regs t with
              | Some tr when tr = vr -> ""
              | Some tr -> Printf.sprintf "  mv %s, %s\n" tr vr
              | None -> Printf.sprintf "  mv a0, %s\n%s" vr (store_temp temp_regs t))
         | None ->
             let offset =
               try Hashtbl.find var_map var
               with Not_found -> failwith ("未找到变量: " ^ var)
             in
             load_from_sp "a0" offset ^ store_temp temp_regs t)

  | Ir.IrStore (var, t) ->
      if is_global var then
        load_temp temp_regs t ^ Printf.sprintf "  la a1, %s\n  sw a0, 0(a1)\n" var
      else
        (match Hashtbl.find_opt var_regs var with
         | Some vr ->
             (match Hashtbl.find_opt temp_regs t with
              | Some tr when tr = vr -> ""
              | Some tr -> Printf.sprintf "  mv %s, %s\n" vr tr
              | None -> load_temp temp_regs t ^ Printf.sprintf "  mv %s, a0\n" vr)
         | None ->
             let offset =
               try Hashtbl.find var_map var
               with Not_found -> failwith ("未找到变量: " ^ var)
             in
             load_temp temp_regs t ^ store_to_sp "a0" offset)

  | Ir.IrLabel label ->
      label ^ ":\n"

  | Ir.IrJump label ->
      "  j " ^ label ^ "\n"

  | Ir.IrBeqz (t, label) ->
      (match temp_reg temp_regs t with
       | Some rt -> "  beqz " ^ rt ^ ", " ^ label ^ "\n"
       | None -> load_temp temp_regs t ^ "  beqz a0, " ^ label ^ "\n")

  | Ir.IrBnez (t, label) ->
      (match temp_reg temp_regs t with
       | Some rt -> "  bnez " ^ rt ^ ", " ^ label ^ "\n"
       | None -> load_temp temp_regs t ^ "  bnez a0, " ^ label ^ "\n")

  | Ir.IrCall (res, func, args) ->
      let asm = ref "" in
      let argc = List.length args in
      let extra = max 0 (argc - 8) in
      let shift = 4 * extra in
      let regs = ["a0"; "a1"; "a2"; "a3"; "a4"; "a5"; "a6"; "a7"] in
      if extra > 0 then
        asm := !asm ^ emit_add_sp (-shift);
      List.iteri (fun i arg ->
        if i < 8 then begin
          let ai = List.nth regs i in
          match temp_reg temp_regs arg with
          | Some r when r = ai -> ()
          | Some r -> asm := !asm ^ Printf.sprintf "  mv %s, %s\n" ai r
          | None ->
              asm := !asm ^ load_temp_to temp_regs "t0" arg shift;
              asm := !asm ^ Printf.sprintf "  mv %s, t0\n" ai
        end else begin
          asm := !asm ^ load_temp_to temp_regs "t0" arg shift;
          asm := !asm ^ store_to_sp "t0" (4 * (i - 8))
        end
      ) args;
      asm := !asm ^ "  call " ^ func ^ "\n";
      if extra > 0 then
        asm := !asm ^ emit_add_sp shift;
      (match res with
       | Some t -> asm := !asm ^ store_temp temp_regs t
       | None -> ()
      );
      !asm

  | Ir.IrReturn None ->
      "  ret\n"

  | Ir.IrReturn (Some t) ->
      load_temp temp_regs t ^ "  ret\n"

(* ============ 函数生成 ============ *)

let gen_func ~aggressive (f : Ir.ir_func) =
  let asm = ref "" in
  asm := !asm ^ ".globl " ^ f.Ir.ir_name ^ "\n";
  asm := !asm ^ f.Ir.ir_name ^ ":\n";

  let var_names = ref [] in
  let add_var var =
    if not (is_global var) && not (List.mem var !var_names) then
      var_names := var :: !var_names
  in
  List.iter add_var f.Ir.ir_params;
  let num_temps = ref 0 in
  let temp_use_count = Hashtbl.create 128 in
  let var_use_count = Hashtbl.create 128 in
  let bump_temp t =
    let c = match Hashtbl.find_opt temp_use_count t with Some v -> v | None -> 0 in
    Hashtbl.replace temp_use_count t (c + 1)
  in
  let bump_var v =
    let c = match Hashtbl.find_opt var_use_count v with Some x -> x | None -> 0 in
    Hashtbl.replace var_use_count v (c + 1)
  in

  List.iter (fun instr ->
    match instr with
    | Ir.IrConst (t, _) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t
    | Ir.IrCopy (t, s) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t; bump_temp s
    | Ir.IrBinop (t, _, a, b) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t; bump_temp a; bump_temp b
    | Ir.IrUnop (t, _, s) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t; bump_temp s
    | Ir.IrLoad (t, var) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t;
      add_var var;
      if not (is_global var) then bump_var var
    | Ir.IrStore (var, t) ->
        if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t;
        add_var var;
        if not (is_global var) then bump_var var
    | Ir.IrReturn (Some t) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t
    | Ir.IrBeqz (t, _) | Ir.IrBnez (t, _) ->
      if t + 1 > !num_temps then num_temps := t + 1;
      bump_temp t
    | Ir.IrCall (res, _, args) ->
      List.iter (fun t -> if t + 1 > !num_temps then num_temps := t + 1; bump_temp t) args;
      (match res with
       | Some t -> if t + 1 > !num_temps then num_temps := t + 1; bump_temp t
       | None -> ())
    | Ir.IrReturn None -> ()
    | _ -> ()
  ) f.Ir.ir_body;

    let has_call =
      List.exists (function Ir.IrCall _ -> true | _ -> false) f.Ir.ir_body
    in
    let fast_leaf_regs = ["a2"; "a3"; "a4"; "a5"; "a6"; "a7"; "t1"; "t2"; "t4"; "t5"; "t6"] in
    let temp_saved_regs = ["s1"; "s2"; "s3"; "s4"; "s9"; "s10"; "s11"] in
    let var_saved_regs = ["s5"; "s6"; "s7"; "s8"; "s0"] in
    let promotable_regs =
      if not aggressive then []
      else if has_call then temp_saved_regs else (fast_leaf_regs @ temp_saved_regs)
    in
    let hot_temps =
    Hashtbl.fold (fun t c acc -> (t, c) :: acc) temp_use_count []
    |> List.sort (fun (_, c1) (_, c2) -> compare c2 c1)
    in
    let temp_regs = Hashtbl.create 32 in
    let var_regs = Hashtbl.create 32 in
    let used_saved_regs = ref [] in
    let rec assign regs temps =
    match regs, temps with
    | r :: rs, (t, _) :: ts when aggressive ->
      Hashtbl.replace temp_regs t r;
      if String.length r >= 1 && r.[0] = 's' && not (List.mem r !used_saved_regs) then
        used_saved_regs := r :: !used_saved_regs;
      assign rs ts
    | _ -> ()
    in
    assign promotable_regs hot_temps;

    let hot_vars =
      Hashtbl.fold (fun v c acc -> (v, c) :: acc) var_use_count []
      |> List.sort (fun (_, c1) (_, c2) -> compare c2 c1)
    in
    let rec assign_vars regs vars =
      match regs, vars with
        | r :: rs, (v, _) :: vs when aggressive ->
          Hashtbl.replace var_regs v r;
          if not (List.mem r !used_saved_regs) then used_saved_regs := r :: !used_saved_regs;
          assign_vars rs vs
      | _ -> ()
    in
    assign_vars var_saved_regs hot_vars;

  let var_map = Hashtbl.create 16 in
  let spilled_vars = List.filter (fun v -> Hashtbl.find_opt var_regs v = None) !var_names in
  let num_vars = List.length spilled_vars in
  let var_offset_base = 4 * (!num_temps + 1) in
  
  List.iteri (fun i var ->
    let offset = var_offset_base + 4 * i in
    Hashtbl.add var_map var offset
  ) spilled_vars;

  let save_area_words = List.length !used_saved_regs in
  let stack_size = (1 + !num_temps + num_vars + save_area_words) * 4 in
  let stack_size = ((stack_size + 15) / 16) * 16 in  (* 对齐到 16 字节 *)
  asm := !asm ^ emit_add_sp (-stack_size);
  asm := !asm ^ store_to_sp "ra" 0;

  let save_base = var_offset_base + 4 * num_vars in
  List.iteri (fun i reg ->
    asm := !asm ^ store_to_sp reg (save_base + 4 * i)
  ) !used_saved_regs;

  (* 保存形参到局部槽，统一通过 IrLoad/IrStore 访问 *)
  List.iteri (fun i p ->
    match Hashtbl.find_opt var_regs p, Hashtbl.find_opt var_map p with
    | Some vr, _ ->
        if i < 8 then
          asm := !asm ^ Printf.sprintf "  mv %s, a%d\n" vr i
        else (
          let src_off = stack_size + 4 * (i - 8) in
          asm := !asm ^ load_from_sp "t0" src_off;
          asm := !asm ^ Printf.sprintf "  mv %s, t0\n" vr
        )
    | None, Some dst_off ->
        if i < 8 then
          asm := !asm ^ store_to_sp (Printf.sprintf "a%d" i) dst_off
        else (
          let src_off = stack_size + 4 * (i - 8) in
          asm := !asm ^ load_from_sp "t0" src_off;
          asm := !asm ^ store_to_sp "t0" dst_off
        )
    | None, None -> ()
  ) f.Ir.ir_params;

  let epilogue () =
    let restore_saved =
      List.mapi (fun i reg -> load_from_sp reg (save_base + 4 * i)) !used_saved_regs
      |> String.concat ""
    in
    restore_saved ^
    load_from_sp "ra" 0 ^
    emit_add_sp stack_size ^
    "  ret\n"
  in

  (* 遍历指令，直接处理 IrLabel 确保标签被输出 *)
  List.iter (fun instr ->
    match instr with
    | Ir.IrLabel label ->
        (* 直接输出标签 *)
        asm := !asm ^ label ^ ":\n"
    | Ir.IrReturn (Some t) ->
        (* 从栈加载返回值到 a0 *)
      asm := !asm ^ load_temp_to temp_regs "a0" t 0;
      asm := !asm ^ epilogue ()
    | Ir.IrReturn None ->
      asm := !asm ^ epilogue ()
    | _ ->
        asm := !asm ^ gen_instr_with_vars instr var_map var_regs temp_regs
  ) f.Ir.ir_body;

  (* 只有函数末尾没有 ret 时才补 epilogue（void 函数缺 return 的情况） *)
  let body_ends_with_ret =
    let s = String.trim !asm in
    String.length s >= 3 &&
    String.sub s (String.length s - 3) 3 = "ret"
  in
  if not body_ends_with_ret then
    asm := !asm ^ epilogue ();

  !asm

(* ============ 程序生成 ============ *)

let generate ?(aggressive=false) (prog : Ir.ir_prog) =
  (* 收集全局变量名 *)
  global_vars := List.map (fun g -> g.Ir.g_name) prog.Ir.ir_globals;

  let asm = ref "" in

  (* 全局变量 *)
  if prog.Ir.ir_globals <> [] then
    asm := !asm ^ ".data\n";
  List.iter (fun g ->
    asm := !asm ^ ".globl " ^ g.Ir.g_name ^ "\n";
    asm := !asm ^ g.Ir.g_name ^ ":\n";
    asm := !asm ^ "  .word " ^ string_of_int g.Ir.g_init ^ "\n"
  ) prog.Ir.ir_globals;

  (* 代码段 *)
  asm := !asm ^ ".text\n";

  (* 函数 *)
  List.iter (fun f ->
    asm := !asm ^ gen_func ~aggressive f
  ) prog.Ir.ir_funcs;

  if aggressive then peephole_asm !asm else !asm