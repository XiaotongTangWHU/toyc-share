(* bin/main.ml — 调试/分步主程序 (restored debug version, structured steps) *)
open Toyc

let run_frontend input =
  let lexbuf = Lexing.from_string input in
  try Parser.comp_unit Lexer.token lexbuf with
  | Lexer.LexicalError msg ->
      Printf.eprintf "词法错误: %s\n%!" msg;
      exit 1
  | Parser.Error ->
      Printf.eprintf "语法错误\n%!";
      exit 1

let run_semant ast =
  try Semant.check ast with
  | Failure msg ->
      Printf.eprintf "语义错误: %s\n%!" msg;
      exit 1

let compile_non_opt ast =
  let ir = Irgen.gen_prog ast in
  Codegen.generate ~aggressive:false ir

let compile_opt ast =
  ast
  |> Irgen.gen_prog_opt
  |> Opt.optimize
  |> Ssa.to_ssa_prog
  |> Ssa.from_ssa_prog
  |> Regalloc.allocate
  |> Codegen.generate ~aggressive:true

let () =
  (* 解析命令行开关 *)
  let args = Array.to_list Sys.argv in
  let enable_opt = List.exists ((=) "-opt") args in
  let debug = List.exists ((=) "--debug") args in

  if debug then Printf.eprintf "===== COMPILER STARTED =====\n%!";

  (* 0. 读取输入 *)
  if debug then Printf.eprintf "Step 0: 读取输入（从 stdin）\n%!";
  let input = In_channel.input_all stdin in
  if debug then Printf.eprintf "Input length: %d\n%!" (String.length input);

  (* 1. 词法分析 + 语法分析 *)
  if debug then Printf.eprintf "Step 1: 词法/语法分析\n%!";
  let ast = run_frontend input in
  if debug then Printf.eprintf "Step 1: 分析完成\n%!";

  (* 2. 语义分析 *)
  if debug then Printf.eprintf "Step 2: 语义分析\n%!";
  run_semant ast;
  if debug then Printf.eprintf "Step 2: 语义分析通过\n%!";

  if debug then Printf.eprintf "Step 3: 后端通道选择 %s\n%!" (if enable_opt then "opt" else "non-opt");
  let asm = if enable_opt then compile_opt ast else compile_non_opt ast in
  if debug then Printf.eprintf "Step 4: 生成 RISC-V 汇编\n%!";
  if debug then Printf.eprintf "Step 5: 汇编生成完成，长度=%d\n%!" (String.length asm);

  (* 输出汇编到 stdout *)
  print_string asm
