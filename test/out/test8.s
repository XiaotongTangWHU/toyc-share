.text
.globl fibonacci
fibonacci:
  addi sp, sp, -64
  sw ra, 0(sp)
  sw a0, 56(sp)
  lw a0, 56(sp)
  sw a0, 4(sp)
  li a0, 1
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, fibonacci_else0
  lw a0, 56(sp)
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
  j fibonacci_if_end1
fibonacci_else0:
  lw a0, 56(sp)
  sw a0, 20(sp)
  li a0, 1
  sw a0, 24(sp)
  lw a0, 20(sp)
  lw a1, 24(sp)
  sub a0, a0, a1
  sw a0, 28(sp)
  lw t0, 28(sp)
  mv a0, t0
  call fibonacci
  sw a0, 32(sp)
  lw a0, 56(sp)
  sw a0, 36(sp)
  li a0, 2
  sw a0, 40(sp)
  lw a0, 36(sp)
  lw a1, 40(sp)
  sub a0, a0, a1
  sw a0, 44(sp)
  lw t0, 44(sp)
  mv a0, t0
  call fibonacci
  sw a0, 48(sp)
  lw a0, 32(sp)
  lw a1, 48(sp)
  add a0, a0, a1
  sw a0, 52(sp)
  lw a0, 52(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
fibonacci_if_end1:
.globl gcd
gcd:
  addi sp, sp, -48
  sw ra, 0(sp)
  sw a0, 44(sp)
  sw a1, 40(sp)
  lw a0, 40(sp)
  sw a0, 4(sp)
  li a0, 0
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, gcd_if_end0
  lw a0, 44(sp)
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
gcd_if_end0:
  lw a0, 40(sp)
  sw a0, 20(sp)
  lw a0, 44(sp)
  sw a0, 24(sp)
  lw a0, 40(sp)
  sw a0, 28(sp)
  lw a0, 24(sp)
  lw a1, 28(sp)
  rem a0, a0, a1
  sw a0, 32(sp)
  lw t0, 20(sp)
  mv a0, t0
  lw t0, 32(sp)
  mv a1, t0
  call gcd
  sw a0, 36(sp)
  lw a0, 36(sp)
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
.globl isPrime
isPrime:
  addi sp, sp, -192
  sw ra, 0(sp)
  sw a0, 184(sp)
  lw a0, 184(sp)
  sw a0, 4(sp)
  li a0, 1
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, isPrime_if_end0
  li a0, 0
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
isPrime_if_end0:
  lw a0, 184(sp)
  sw a0, 20(sp)
  li a0, 3
  sw a0, 24(sp)
  lw a0, 20(sp)
  lw a1, 24(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 28(sp)
  lw a0, 28(sp)
  beqz a0, isPrime_if_end1
  li a0, 1
  sw a0, 32(sp)
  lw a0, 32(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
isPrime_if_end1:
  lw a0, 184(sp)
  sw a0, 40(sp)
  li a0, 2
  sw a0, 44(sp)
  lw a0, 40(sp)
  lw a1, 44(sp)
  rem a0, a0, a1
  sw a0, 48(sp)
  li a0, 0
  sw a0, 52(sp)
  lw a0, 48(sp)
  lw a1, 52(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 56(sp)
  lw a0, 56(sp)
  bnez a0, isPrime_or_true2
  lw a0, 184(sp)
  sw a0, 60(sp)
  li a0, 3
  sw a0, 64(sp)
  lw a0, 60(sp)
  lw a1, 64(sp)
  rem a0, a0, a1
  sw a0, 68(sp)
  li a0, 0
  sw a0, 72(sp)
  lw a0, 68(sp)
  lw a1, 72(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 76(sp)
  lw a0, 76(sp)
  bnez a0, isPrime_or_true2
  li a0, 0
  sw a0, 36(sp)
  j isPrime_or_end3
isPrime_or_true2:
  li a0, 1
  sw a0, 36(sp)
isPrime_or_end3:
  lw a0, 36(sp)
  beqz a0, isPrime_if_end4
  li a0, 0
  sw a0, 80(sp)
  lw a0, 80(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
isPrime_if_end4:
  li a0, 5
  sw a0, 84(sp)
  lw a0, 84(sp)
  sw a0, 180(sp)
isPrime_while_cond5:
  lw a0, 180(sp)
  sw a0, 88(sp)
  lw a0, 180(sp)
  sw a0, 92(sp)
  lw a0, 88(sp)
  lw a1, 92(sp)
  mul a0, a0, a1
  sw a0, 96(sp)
  lw a0, 184(sp)
  sw a0, 100(sp)
  lw a0, 96(sp)
  lw a1, 100(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 104(sp)
  lw a0, 104(sp)
  beqz a0, isPrime_while_end6
  lw a0, 184(sp)
  sw a0, 112(sp)
  lw a0, 180(sp)
  sw a0, 116(sp)
  lw a0, 112(sp)
  lw a1, 116(sp)
  rem a0, a0, a1
  sw a0, 120(sp)
  li a0, 0
  sw a0, 124(sp)
  lw a0, 120(sp)
  lw a1, 124(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 128(sp)
  lw a0, 128(sp)
  bnez a0, isPrime_or_true7
  lw a0, 184(sp)
  sw a0, 132(sp)
  lw a0, 180(sp)
  sw a0, 136(sp)
  li a0, 2
  sw a0, 140(sp)
  lw a0, 136(sp)
  lw a1, 140(sp)
  add a0, a0, a1
  sw a0, 144(sp)
  lw a0, 132(sp)
  lw a1, 144(sp)
  rem a0, a0, a1
  sw a0, 148(sp)
  li a0, 0
  sw a0, 152(sp)
  lw a0, 148(sp)
  lw a1, 152(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 156(sp)
  lw a0, 156(sp)
  bnez a0, isPrime_or_true7
  li a0, 0
  sw a0, 108(sp)
  j isPrime_or_end8
isPrime_or_true7:
  li a0, 1
  sw a0, 108(sp)
isPrime_or_end8:
  lw a0, 108(sp)
  beqz a0, isPrime_if_end9
  li a0, 0
  sw a0, 160(sp)
  lw a0, 160(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
isPrime_if_end9:
  lw a0, 180(sp)
  sw a0, 164(sp)
  li a0, 6
  sw a0, 168(sp)
  lw a0, 164(sp)
  lw a1, 168(sp)
  add a0, a0, a1
  sw a0, 172(sp)
  lw a0, 172(sp)
  sw a0, 180(sp)
  j isPrime_while_cond5
isPrime_while_end6:
  li a0, 1
  sw a0, 176(sp)
  lw a0, 176(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
.globl factorial
factorial:
  addi sp, sp, -64
  sw ra, 0(sp)
  sw a0, 52(sp)
  li a0, 1
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 48(sp)
factorial_while_cond0:
  lw a0, 52(sp)
  sw a0, 8(sp)
  li a0, 0
  sw a0, 12(sp)
  lw a0, 8(sp)
  lw a1, 12(sp)
  slt a0, a1, a0
  sw a0, 16(sp)
  lw a0, 16(sp)
  beqz a0, factorial_while_end1
  lw a0, 48(sp)
  sw a0, 20(sp)
  lw a0, 52(sp)
  sw a0, 24(sp)
  lw a0, 20(sp)
  lw a1, 24(sp)
  mul a0, a0, a1
  sw a0, 28(sp)
  lw a0, 28(sp)
  sw a0, 48(sp)
  lw a0, 52(sp)
  sw a0, 32(sp)
  li a0, 1
  sw a0, 36(sp)
  lw a0, 32(sp)
  lw a1, 36(sp)
  sub a0, a0, a1
  sw a0, 40(sp)
  lw a0, 40(sp)
  sw a0, 52(sp)
  j factorial_while_cond0
factorial_while_end1:
  lw a0, 48(sp)
  sw a0, 44(sp)
  lw a0, 44(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
.globl combination
combination:
  addi sp, sp, -112
  sw ra, 0(sp)
  sw a0, 96(sp)
  sw a1, 92(sp)
  lw a0, 92(sp)
  sw a0, 4(sp)
  lw a0, 96(sp)
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  slt a0, a1, a0
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, combination_if_end0
  li a0, 0
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 112
  ret
combination_if_end0:
  lw a0, 92(sp)
  sw a0, 24(sp)
  li a0, 0
  sw a0, 28(sp)
  lw a0, 24(sp)
  lw a1, 28(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 32(sp)
  lw a0, 32(sp)
  bnez a0, combination_or_true1
  lw a0, 92(sp)
  sw a0, 36(sp)
  lw a0, 96(sp)
  sw a0, 40(sp)
  lw a0, 36(sp)
  lw a1, 40(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 44(sp)
  lw a0, 44(sp)
  bnez a0, combination_or_true1
  li a0, 0
  sw a0, 20(sp)
  j combination_or_end2
combination_or_true1:
  li a0, 1
  sw a0, 20(sp)
combination_or_end2:
  lw a0, 20(sp)
  beqz a0, combination_if_end3
  li a0, 1
  sw a0, 48(sp)
  lw a0, 48(sp)
  lw ra, 0(sp)
  addi sp, sp, 112
  ret
combination_if_end3:
  lw a0, 96(sp)
  sw a0, 52(sp)
  lw t0, 52(sp)
  mv a0, t0
  call factorial
  sw a0, 56(sp)
  lw a0, 92(sp)
  sw a0, 60(sp)
  lw t0, 60(sp)
  mv a0, t0
  call factorial
  sw a0, 64(sp)
  lw a0, 96(sp)
  sw a0, 68(sp)
  lw a0, 92(sp)
  sw a0, 72(sp)
  lw a0, 68(sp)
  lw a1, 72(sp)
  sub a0, a0, a1
  sw a0, 76(sp)
  lw t0, 76(sp)
  mv a0, t0
  call factorial
  sw a0, 80(sp)
  lw a0, 64(sp)
  lw a1, 80(sp)
  mul a0, a0, a1
  sw a0, 84(sp)
  lw a0, 56(sp)
  lw a1, 84(sp)
  div a0, a0, a1
  sw a0, 88(sp)
  lw a0, 88(sp)
  lw ra, 0(sp)
  addi sp, sp, 112
  ret
.globl power
power:
  addi sp, sp, -96
  sw ra, 0(sp)
  sw a0, 88(sp)
  sw a1, 84(sp)
  li a0, 1
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 80(sp)
power_while_cond0:
  lw a0, 84(sp)
  sw a0, 8(sp)
  li a0, 0
  sw a0, 12(sp)
  lw a0, 8(sp)
  lw a1, 12(sp)
  slt a0, a1, a0
  sw a0, 16(sp)
  lw a0, 16(sp)
  beqz a0, power_while_end1
  lw a0, 84(sp)
  sw a0, 20(sp)
  li a0, 2
  sw a0, 24(sp)
  lw a0, 20(sp)
  lw a1, 24(sp)
  rem a0, a0, a1
  sw a0, 28(sp)
  li a0, 1
  sw a0, 32(sp)
  lw a0, 28(sp)
  lw a1, 32(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 36(sp)
  lw a0, 36(sp)
  beqz a0, power_if_end2
  lw a0, 80(sp)
  sw a0, 40(sp)
  lw a0, 88(sp)
  sw a0, 44(sp)
  lw a0, 40(sp)
  lw a1, 44(sp)
  mul a0, a0, a1
  sw a0, 48(sp)
  lw a0, 48(sp)
  sw a0, 80(sp)
power_if_end2:
  lw a0, 88(sp)
  sw a0, 52(sp)
  lw a0, 88(sp)
  sw a0, 56(sp)
  lw a0, 52(sp)
  lw a1, 56(sp)
  mul a0, a0, a1
  sw a0, 60(sp)
  lw a0, 60(sp)
  sw a0, 88(sp)
  lw a0, 84(sp)
  sw a0, 64(sp)
  li a0, 2
  sw a0, 68(sp)
  lw a0, 64(sp)
  lw a1, 68(sp)
  div a0, a0, a1
  sw a0, 72(sp)
  lw a0, 72(sp)
  sw a0, 84(sp)
  j power_while_cond0
power_while_end1:
  lw a0, 80(sp)
  sw a0, 76(sp)
  lw a0, 76(sp)
  lw ra, 0(sp)
  addi sp, sp, 96
  ret
.globl complexFunction
complexFunction:
  addi sp, sp, -576
  sw ra, 0(sp)
  sw a0, 572(sp)
  sw a1, 568(sp)
  sw a2, 564(sp)
  li a0, 0
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 560(sp)
  lw a0, 572(sp)
  sw a0, 12(sp)
  lw a0, 568(sp)
  sw a0, 16(sp)
  lw a0, 12(sp)
  lw a1, 16(sp)
  slt a0, a1, a0
  sw a0, 20(sp)
  lw a0, 20(sp)
  beqz a0, complexFunction_and_false0
  lw a0, 568(sp)
  sw a0, 24(sp)
  lw a0, 564(sp)
  sw a0, 28(sp)
  lw a0, 24(sp)
  lw a1, 28(sp)
  slt a0, a1, a0
  sw a0, 32(sp)
  lw a0, 32(sp)
  beqz a0, complexFunction_and_false0
  li a0, 1
  sw a0, 8(sp)
  j complexFunction_and_end1
complexFunction_and_false0:
  li a0, 0
  sw a0, 8(sp)
complexFunction_and_end1:
  lw a0, 8(sp)
  seqz a0, a0
  sw a0, 36(sp)
  lw a0, 36(sp)
  beqz a0, complexFunction_else2
  lw a0, 572(sp)
  sw a0, 40(sp)
  lw a0, 568(sp)
  sw a0, 44(sp)
  lw a0, 40(sp)
  lw a1, 44(sp)
  mul a0, a0, a1
  sw a0, 48(sp)
  lw a0, 564(sp)
  sw a0, 52(sp)
  li a0, 1
  sw a0, 56(sp)
  lw a0, 56(sp)
  neg a0, a0
  sw a0, 60(sp)
  lw a0, 52(sp)
  lw a1, 60(sp)
  add a0, a0, a1
  sw a0, 64(sp)
  lw a0, 64(sp)
  neg a0, a0
  sw a0, 68(sp)
  lw a0, 48(sp)
  lw a1, 68(sp)
  sub a0, a0, a1
  sw a0, 72(sp)
  lw a0, 72(sp)
  sw a0, 560(sp)
  j complexFunction_if_end3
complexFunction_else2:
  lw a0, 572(sp)
  sw a0, 80(sp)
  lw a0, 564(sp)
  sw a0, 84(sp)
  lw a0, 80(sp)
  lw a1, 84(sp)
  slt a0, a0, a1
  sw a0, 88(sp)
  lw a0, 88(sp)
  seqz a0, a0
  sw a0, 92(sp)
  lw a0, 92(sp)
  bnez a0, complexFunction_or_true4
  lw a0, 564(sp)
  sw a0, 96(sp)
  lw a0, 568(sp)
  sw a0, 100(sp)
  lw a0, 96(sp)
  lw a1, 100(sp)
  slt a0, a0, a1
  sw a0, 104(sp)
  lw a0, 104(sp)
  bnez a0, complexFunction_or_true4
  li a0, 0
  sw a0, 76(sp)
  j complexFunction_or_end5
complexFunction_or_true4:
  li a0, 1
  sw a0, 76(sp)
complexFunction_or_end5:
  lw a0, 76(sp)
  beqz a0, complexFunction_else6
  lw a0, 572(sp)
  sw a0, 108(sp)
  lw a0, 564(sp)
  sw a0, 112(sp)
  lw a0, 568(sp)
  sw a0, 116(sp)
  lw a0, 112(sp)
  lw a1, 116(sp)
  sub a0, a0, a1
  sw a0, 120(sp)
  li a0, 2
  sw a0, 124(sp)
  lw a0, 124(sp)
  neg a0, a0
  sw a0, 128(sp)
  lw a0, 120(sp)
  lw a1, 128(sp)
  sub a0, a0, a1
  sw a0, 132(sp)
  lw a0, 108(sp)
  lw a1, 132(sp)
  mul a0, a0, a1
  sw a0, 136(sp)
  lw a0, 136(sp)
  sw a0, 560(sp)
  j complexFunction_if_end7
complexFunction_else6:
  lw a0, 568(sp)
  sw a0, 148(sp)
  lw a0, 572(sp)
  sw a0, 152(sp)
  lw a0, 148(sp)
  lw a1, 152(sp)
  slt a0, a0, a1
  xori a0, a0, 1
  sw a0, 156(sp)
  lw a0, 156(sp)
  beqz a0, complexFunction_and_false10
  lw a0, 572(sp)
  sw a0, 160(sp)
  lw a0, 564(sp)
  sw a0, 164(sp)
  lw a0, 160(sp)
  lw a1, 164(sp)
  slt a0, a0, a1
  xori a0, a0, 1
  sw a0, 168(sp)
  lw a0, 168(sp)
  beqz a0, complexFunction_and_false10
  li a0, 1
  sw a0, 144(sp)
  j complexFunction_and_end11
complexFunction_and_false10:
  li a0, 0
  sw a0, 144(sp)
complexFunction_and_end11:
  lw a0, 144(sp)
  bnez a0, complexFunction_or_true8
  lw a0, 568(sp)
  sw a0, 172(sp)
  lw a0, 564(sp)
  sw a0, 176(sp)
  lw a0, 172(sp)
  lw a1, 176(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 180(sp)
  lw a0, 180(sp)
  bnez a0, complexFunction_or_true8
  li a0, 0
  sw a0, 140(sp)
  j complexFunction_or_end9
complexFunction_or_true8:
  li a0, 1
  sw a0, 140(sp)
complexFunction_or_end9:
  lw a0, 140(sp)
  beqz a0, complexFunction_else12
  lw a0, 568(sp)
  sw a0, 184(sp)
  lw a0, 572(sp)
  sw a0, 188(sp)
  lw a0, 184(sp)
  lw a1, 188(sp)
  mul a0, a0, a1
  sw a0, 192(sp)
  lw a0, 564(sp)
  sw a0, 196(sp)
  li a0, 3
  sw a0, 200(sp)
  lw a0, 200(sp)
  neg a0, a0
  sw a0, 204(sp)
  lw a0, 196(sp)
  lw a1, 204(sp)
  add a0, a0, a1
  sw a0, 208(sp)
  lw a0, 208(sp)
  neg a0, a0
  sw a0, 212(sp)
  lw a0, 192(sp)
  lw a1, 212(sp)
  sub a0, a0, a1
  sw a0, 216(sp)
  lw a0, 216(sp)
  sw a0, 560(sp)
  j complexFunction_if_end13
complexFunction_else12:
  lw a0, 568(sp)
  sw a0, 224(sp)
  lw a0, 564(sp)
  sw a0, 228(sp)
  lw a0, 224(sp)
  lw a1, 228(sp)
  slt a0, a1, a0
  sw a0, 232(sp)
  lw a0, 232(sp)
  bnez a0, complexFunction_or_true14
  lw a0, 564(sp)
  sw a0, 240(sp)
  lw a0, 572(sp)
  sw a0, 244(sp)
  lw a0, 240(sp)
  lw a1, 244(sp)
  slt a0, a1, a0
  sw a0, 248(sp)
  lw a0, 248(sp)
  beqz a0, complexFunction_and_false16
  lw a0, 572(sp)
  sw a0, 252(sp)
  lw a0, 568(sp)
  sw a0, 256(sp)
  lw a0, 252(sp)
  lw a1, 256(sp)
  slt a0, a1, a0
  xori a0, a0, 1
  sw a0, 260(sp)
  lw a0, 260(sp)
  beqz a0, complexFunction_and_false16
  li a0, 1
  sw a0, 236(sp)
  j complexFunction_and_end17
complexFunction_and_false16:
  li a0, 0
  sw a0, 236(sp)
complexFunction_and_end17:
  lw a0, 236(sp)
  bnez a0, complexFunction_or_true14
  li a0, 0
  sw a0, 220(sp)
  j complexFunction_or_end15
complexFunction_or_true14:
  li a0, 1
  sw a0, 220(sp)
complexFunction_or_end15:
  lw a0, 220(sp)
  beqz a0, complexFunction_else18
  lw a0, 568(sp)
  sw a0, 264(sp)
  lw a0, 564(sp)
  sw a0, 268(sp)
  lw a0, 572(sp)
  sw a0, 272(sp)
  lw a0, 268(sp)
  lw a1, 272(sp)
  sub a0, a0, a1
  sw a0, 276(sp)
  li a0, 4
  sw a0, 280(sp)
  lw a0, 280(sp)
  neg a0, a0
  sw a0, 284(sp)
  lw a0, 276(sp)
  lw a1, 284(sp)
  sub a0, a0, a1
  sw a0, 288(sp)
  lw a0, 264(sp)
  lw a1, 288(sp)
  mul a0, a0, a1
  sw a0, 292(sp)
  lw a0, 292(sp)
  sw a0, 560(sp)
  j complexFunction_if_end19
complexFunction_else18:
  lw a0, 564(sp)
  sw a0, 304(sp)
  lw a0, 572(sp)
  sw a0, 308(sp)
  lw a0, 304(sp)
  lw a1, 308(sp)
  slt a0, a1, a0
  sw a0, 312(sp)
  lw a0, 312(sp)
  bnez a0, complexFunction_or_true22
  lw a0, 568(sp)
  sw a0, 316(sp)
  lw a0, 572(sp)
  sw a0, 320(sp)
  lw a0, 316(sp)
  lw a1, 320(sp)
  sub a0, a1, a0
  snez a0, a0
  sw a0, 324(sp)
  lw a0, 324(sp)
  bnez a0, complexFunction_or_true22
  li a0, 0
  sw a0, 300(sp)
  j complexFunction_or_end23
complexFunction_or_true22:
  li a0, 1
  sw a0, 300(sp)
complexFunction_or_end23:
  lw a0, 300(sp)
  seqz a0, a0
  sw a0, 328(sp)
  lw a0, 328(sp)
  beqz a0, complexFunction_and_false20
  lw a0, 572(sp)
  sw a0, 332(sp)
  lw a0, 568(sp)
  sw a0, 336(sp)
  lw a0, 332(sp)
  lw a1, 336(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 340(sp)
  lw a0, 340(sp)
  beqz a0, complexFunction_and_false20
  li a0, 1
  sw a0, 296(sp)
  j complexFunction_and_end21
complexFunction_and_false20:
  li a0, 0
  sw a0, 296(sp)
complexFunction_and_end21:
  lw a0, 296(sp)
  beqz a0, complexFunction_else24
  lw a0, 564(sp)
  sw a0, 344(sp)
  lw a0, 572(sp)
  sw a0, 348(sp)
  lw a0, 344(sp)
  lw a1, 348(sp)
  mul a0, a0, a1
  sw a0, 352(sp)
  lw a0, 568(sp)
  sw a0, 356(sp)
  li a0, 5
  sw a0, 360(sp)
  lw a0, 360(sp)
  neg a0, a0
  sw a0, 364(sp)
  lw a0, 356(sp)
  lw a1, 364(sp)
  add a0, a0, a1
  sw a0, 368(sp)
  lw a0, 352(sp)
  lw a1, 368(sp)
  sub a0, a0, a1
  sw a0, 372(sp)
  lw a0, 372(sp)
  sw a0, 560(sp)
  j complexFunction_if_end25
complexFunction_else24:
  lw a0, 564(sp)
  sw a0, 376(sp)
  lw a0, 568(sp)
  sw a0, 380(sp)
  lw a0, 572(sp)
  sw a0, 384(sp)
  lw a0, 384(sp)
  neg a0, a0
  sw a0, 388(sp)
  lw a0, 380(sp)
  lw a1, 388(sp)
  sub a0, a0, a1
  sw a0, 392(sp)
  li a0, 6
  sw a0, 396(sp)
  lw a0, 396(sp)
  neg a0, a0
  sw a0, 400(sp)
  lw a0, 392(sp)
  lw a1, 400(sp)
  sub a0, a0, a1
  sw a0, 404(sp)
  lw a0, 376(sp)
  lw a1, 404(sp)
  mul a0, a0, a1
  sw a0, 408(sp)
  lw a0, 408(sp)
  sw a0, 560(sp)
complexFunction_if_end25:
complexFunction_if_end19:
complexFunction_if_end13:
complexFunction_if_end7:
complexFunction_if_end3:
  li a0, 0
  sw a0, 412(sp)
  lw a0, 412(sp)
  sw a0, 556(sp)
complexFunction_while_cond26:
  lw a0, 556(sp)
  sw a0, 416(sp)
  li a0, 10
  sw a0, 420(sp)
  lw a0, 416(sp)
  lw a1, 420(sp)
  slt a0, a0, a1
  sw a0, 424(sp)
  lw a0, 424(sp)
  beqz a0, complexFunction_while_end27
  lw a0, 556(sp)
  sw a0, 428(sp)
  li a0, 1
  sw a0, 432(sp)
  lw a0, 428(sp)
  lw a1, 432(sp)
  add a0, a0, a1
  sw a0, 436(sp)
  lw a0, 436(sp)
  sw a0, 556(sp)
  lw a0, 556(sp)
  sw a0, 440(sp)
  li a0, 3
  sw a0, 444(sp)
  lw a0, 440(sp)
  lw a1, 444(sp)
  rem a0, a0, a1
  sw a0, 448(sp)
  li a0, 0
  sw a0, 452(sp)
  lw a0, 448(sp)
  lw a1, 452(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 456(sp)
  lw a0, 456(sp)
  beqz a0, complexFunction_else28
  lw a0, 560(sp)
  sw a0, 460(sp)
  lw a0, 556(sp)
  sw a0, 464(sp)
  lw a0, 460(sp)
  lw a1, 464(sp)
  add a0, a0, a1
  sw a0, 468(sp)
  lw a0, 468(sp)
  sw a0, 560(sp)
  j complexFunction_if_end29
complexFunction_else28:
  lw a0, 556(sp)
  sw a0, 472(sp)
  li a0, 3
  sw a0, 476(sp)
  lw a0, 472(sp)
  lw a1, 476(sp)
  rem a0, a0, a1
  sw a0, 480(sp)
  li a0, 1
  sw a0, 484(sp)
  lw a0, 480(sp)
  lw a1, 484(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 488(sp)
  lw a0, 488(sp)
  beqz a0, complexFunction_else30
  lw a0, 560(sp)
  sw a0, 492(sp)
  lw a0, 556(sp)
  sw a0, 496(sp)
  lw a0, 492(sp)
  lw a1, 496(sp)
  sub a0, a0, a1
  sw a0, 500(sp)
  lw a0, 500(sp)
  sw a0, 560(sp)
  j complexFunction_if_end31
complexFunction_else30:
  lw a0, 560(sp)
  sw a0, 504(sp)
  li a0, 2
  sw a0, 508(sp)
  lw a0, 504(sp)
  lw a1, 508(sp)
  mul a0, a0, a1
  sw a0, 512(sp)
  lw a0, 512(sp)
  sw a0, 560(sp)
  lw a0, 560(sp)
  sw a0, 516(sp)
  li a0, 50
  sw a0, 520(sp)
  lw a0, 516(sp)
  lw a1, 520(sp)
  slt a0, a0, a1
  sw a0, 524(sp)
  lw a0, 524(sp)
  beqz a0, complexFunction_if_end32
  j complexFunction_while_cond26
complexFunction_if_end32:
  lw a0, 560(sp)
  sw a0, 528(sp)
  li a0, 1
  sw a0, 532(sp)
  lw a0, 528(sp)
  lw a1, 532(sp)
  add a0, a0, a1
  sw a0, 536(sp)
  lw a0, 536(sp)
  sw a0, 560(sp)
  lw a0, 560(sp)
  sw a0, 540(sp)
  li a0, 100
  sw a0, 544(sp)
  lw a0, 540(sp)
  lw a1, 544(sp)
  slt a0, a1, a0
  sw a0, 548(sp)
  lw a0, 548(sp)
  beqz a0, complexFunction_if_end33
  j complexFunction_while_end27
complexFunction_if_end33:
complexFunction_if_end31:
complexFunction_if_end29:
  j complexFunction_while_cond26
complexFunction_while_end27:
  lw a0, 560(sp)
  sw a0, 552(sp)
  lw a0, 552(sp)
  lw ra, 0(sp)
  addi sp, sp, 576
  ret
.globl shortCircuit
shortCircuit:
  addi sp, sp, -144
  sw ra, 0(sp)
  sw a0, 132(sp)
  sw a1, 128(sp)
  li a0, 0
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 124(sp)
  lw a0, 132(sp)
  sw a0, 12(sp)
  li a0, 0
  sw a0, 16(sp)
  lw a0, 12(sp)
  lw a1, 16(sp)
  slt a0, a1, a0
  sw a0, 20(sp)
  lw a0, 20(sp)
  beqz a0, shortCircuit_and_false0
  lw a0, 128(sp)
  sw a0, 24(sp)
  lw a0, 132(sp)
  sw a0, 28(sp)
  lw a0, 24(sp)
  lw a1, 28(sp)
  div a0, a0, a1
  sw a0, 32(sp)
  li a0, 2
  sw a0, 36(sp)
  lw a0, 32(sp)
  lw a1, 36(sp)
  slt a0, a1, a0
  sw a0, 40(sp)
  lw a0, 40(sp)
  beqz a0, shortCircuit_and_false0
  li a0, 1
  sw a0, 8(sp)
  j shortCircuit_and_end1
shortCircuit_and_false0:
  li a0, 0
  sw a0, 8(sp)
shortCircuit_and_end1:
  lw a0, 8(sp)
  beqz a0, shortCircuit_if_end2
  lw a0, 124(sp)
  sw a0, 44(sp)
  li a0, 12
  sw a0, 48(sp)
  lw a0, 44(sp)
  lw a1, 48(sp)
  add a0, a0, a1
  sw a0, 52(sp)
  lw a0, 52(sp)
  sw a0, 124(sp)
shortCircuit_if_end2:
  lw a0, 132(sp)
  sw a0, 60(sp)
  li a0, 0
  sw a0, 64(sp)
  lw a0, 60(sp)
  lw a1, 64(sp)
  slt a0, a0, a1
  sw a0, 68(sp)
  lw a0, 68(sp)
  bnez a0, shortCircuit_or_true3
  lw a0, 128(sp)
  sw a0, 72(sp)
  lw a0, 132(sp)
  sw a0, 76(sp)
  lw a0, 132(sp)
  sw a0, 80(sp)
  lw a0, 76(sp)
  lw a1, 80(sp)
  sub a0, a0, a1
  sw a0, 84(sp)
  li a0, 1
  sw a0, 88(sp)
  lw a0, 84(sp)
  lw a1, 88(sp)
  add a0, a0, a1
  sw a0, 92(sp)
  lw a0, 72(sp)
  lw a1, 92(sp)
  div a0, a0, a1
  sw a0, 96(sp)
  li a0, 0
  sw a0, 100(sp)
  lw a0, 96(sp)
  lw a1, 100(sp)
  slt a0, a0, a1
  sw a0, 104(sp)
  lw a0, 104(sp)
  bnez a0, shortCircuit_or_true3
  li a0, 0
  sw a0, 56(sp)
  j shortCircuit_or_end4
shortCircuit_or_true3:
  li a0, 1
  sw a0, 56(sp)
shortCircuit_or_end4:
  lw a0, 56(sp)
  beqz a0, shortCircuit_if_end5
  lw a0, 124(sp)
  sw a0, 108(sp)
  li a0, 30
  sw a0, 112(sp)
  lw a0, 108(sp)
  lw a1, 112(sp)
  add a0, a0, a1
  sw a0, 116(sp)
  lw a0, 116(sp)
  sw a0, 124(sp)
shortCircuit_if_end5:
  lw a0, 124(sp)
  sw a0, 120(sp)
  lw a0, 120(sp)
  lw ra, 0(sp)
  addi sp, sp, 144
  ret
.globl nestedLoopsAndConditions
nestedLoopsAndConditions:
  addi sp, sp, -192
  sw ra, 0(sp)
  sw a0, 188(sp)
  li a0, 0
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 184(sp)
  li a0, 0
  sw a0, 8(sp)
  lw a0, 8(sp)
  sw a0, 180(sp)
nestedLoopsAndConditions_while_cond0:
  lw a0, 180(sp)
  sw a0, 12(sp)
  lw a0, 188(sp)
  sw a0, 16(sp)
  lw a0, 12(sp)
  lw a1, 16(sp)
  slt a0, a0, a1
  sw a0, 20(sp)
  lw a0, 20(sp)
  beqz a0, nestedLoopsAndConditions_while_end1
  li a0, 0
  sw a0, 24(sp)
  lw a0, 24(sp)
  sw a0, 176(sp)
nestedLoopsAndConditions_while_cond2:
  lw a0, 176(sp)
  sw a0, 28(sp)
  lw a0, 180(sp)
  sw a0, 32(sp)
  lw a0, 28(sp)
  lw a1, 32(sp)
  slt a0, a0, a1
  sw a0, 36(sp)
  lw a0, 36(sp)
  beqz a0, nestedLoopsAndConditions_while_end3
  lw a0, 180(sp)
  sw a0, 40(sp)
  lw a0, 176(sp)
  sw a0, 44(sp)
  lw a0, 40(sp)
  lw a1, 44(sp)
  add a0, a0, a1
  sw a0, 48(sp)
  li a0, 2
  sw a0, 52(sp)
  lw a0, 48(sp)
  lw a1, 52(sp)
  rem a0, a0, a1
  sw a0, 56(sp)
  li a0, 0
  sw a0, 60(sp)
  lw a0, 56(sp)
  lw a1, 60(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 64(sp)
  lw a0, 64(sp)
  beqz a0, nestedLoopsAndConditions_else4
  lw a0, 184(sp)
  sw a0, 68(sp)
  lw a0, 180(sp)
  sw a0, 72(sp)
  lw a0, 176(sp)
  sw a0, 76(sp)
  lw a0, 72(sp)
  lw a1, 76(sp)
  mul a0, a0, a1
  sw a0, 80(sp)
  lw a0, 68(sp)
  lw a1, 80(sp)
  sub a0, a0, a1
  sw a0, 84(sp)
  lw a0, 84(sp)
  sw a0, 184(sp)
  j nestedLoopsAndConditions_if_end5
nestedLoopsAndConditions_else4:
  lw a0, 184(sp)
  sw a0, 88(sp)
  lw a0, 180(sp)
  sw a0, 92(sp)
  lw a0, 176(sp)
  sw a0, 96(sp)
  lw a0, 92(sp)
  lw a1, 96(sp)
  mul a0, a0, a1
  sw a0, 100(sp)
  lw a0, 88(sp)
  lw a1, 100(sp)
  add a0, a0, a1
  sw a0, 104(sp)
  lw a0, 104(sp)
  sw a0, 184(sp)
  lw a0, 184(sp)
  sw a0, 108(sp)
  li a0, 0
  sw a0, 112(sp)
  lw a0, 108(sp)
  lw a1, 112(sp)
  slt a0, a0, a1
  sw a0, 116(sp)
  lw a0, 116(sp)
  beqz a0, nestedLoopsAndConditions_if_end6
  li a0, 0
  sw a0, 120(sp)
  lw a0, 120(sp)
  sw a0, 184(sp)
  j nestedLoopsAndConditions_while_cond2
nestedLoopsAndConditions_if_end6:
nestedLoopsAndConditions_if_end5:
  lw a0, 184(sp)
  sw a0, 124(sp)
  li a0, 1053
  sw a0, 128(sp)
  lw a0, 124(sp)
  lw a1, 128(sp)
  slt a0, a1, a0
  sw a0, 132(sp)
  lw a0, 132(sp)
  beqz a0, nestedLoopsAndConditions_if_end7
  j nestedLoopsAndConditions_while_end3
nestedLoopsAndConditions_if_end7:
  lw a0, 176(sp)
  sw a0, 136(sp)
  li a0, 1
  sw a0, 140(sp)
  lw a0, 136(sp)
  lw a1, 140(sp)
  add a0, a0, a1
  sw a0, 144(sp)
  lw a0, 144(sp)
  sw a0, 176(sp)
  j nestedLoopsAndConditions_while_cond2
nestedLoopsAndConditions_while_end3:
  lw a0, 184(sp)
  sw a0, 148(sp)
  li a0, 913
  sw a0, 152(sp)
  lw a0, 148(sp)
  lw a1, 152(sp)
  slt a0, a1, a0
  sw a0, 156(sp)
  lw a0, 156(sp)
  beqz a0, nestedLoopsAndConditions_if_end8
  j nestedLoopsAndConditions_while_end1
nestedLoopsAndConditions_if_end8:
  lw a0, 180(sp)
  sw a0, 160(sp)
  li a0, 1
  sw a0, 164(sp)
  lw a0, 160(sp)
  lw a1, 164(sp)
  add a0, a0, a1
  sw a0, 168(sp)
  lw a0, 168(sp)
  sw a0, 180(sp)
  j nestedLoopsAndConditions_while_cond0
nestedLoopsAndConditions_while_end1:
  lw a0, 184(sp)
  sw a0, 172(sp)
  lw a0, 172(sp)
  lw ra, 0(sp)
  addi sp, sp, 192
  ret
.globl func1
func1:
  addi sp, sp, -64
  sw ra, 0(sp)
  sw a0, 60(sp)
  sw a1, 56(sp)
  sw a2, 52(sp)
  lw a0, 52(sp)
  sw a0, 4(sp)
  li a0, 0
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, func1_else0
  lw a0, 60(sp)
  sw a0, 16(sp)
  lw a0, 56(sp)
  sw a0, 20(sp)
  lw a0, 16(sp)
  lw a1, 20(sp)
  mul a0, a0, a1
  sw a0, 24(sp)
  lw a0, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
  j func1_if_end1
func1_else0:
  lw a0, 60(sp)
  sw a0, 28(sp)
  lw a0, 56(sp)
  sw a0, 32(sp)
  lw a0, 52(sp)
  sw a0, 36(sp)
  lw a0, 32(sp)
  lw a1, 36(sp)
  sub a0, a0, a1
  sw a0, 40(sp)
  li a0, 0
  sw a0, 44(sp)
  lw t0, 28(sp)
  mv a0, t0
  lw t0, 40(sp)
  mv a1, t0
  lw t0, 44(sp)
  mv a2, t0
  call func1
  sw a0, 48(sp)
  lw a0, 48(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
func1_if_end1:
.globl func2
func2:
  addi sp, sp, -48
  sw ra, 0(sp)
  sw a0, 36(sp)
  sw a1, 32(sp)
  lw a0, 32(sp)
  sw a0, 4(sp)
  lw a0, 4(sp)
  beqz a0, func2_else0
  lw a0, 36(sp)
  sw a0, 8(sp)
  lw a0, 32(sp)
  sw a0, 12(sp)
  lw a0, 8(sp)
  lw a1, 12(sp)
  rem a0, a0, a1
  sw a0, 16(sp)
  li a0, 0
  sw a0, 20(sp)
  lw t0, 16(sp)
  mv a0, t0
  lw t0, 20(sp)
  mv a1, t0
  call func2
  sw a0, 24(sp)
  lw a0, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
  j func2_if_end1
func2_else0:
  lw a0, 36(sp)
  sw a0, 28(sp)
  lw a0, 28(sp)
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
func2_if_end1:
.globl func3
func3:
  addi sp, sp, -64
  sw ra, 0(sp)
  sw a0, 52(sp)
  sw a1, 48(sp)
  lw a0, 48(sp)
  sw a0, 4(sp)
  li a0, 0
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, func3_else0
  lw a0, 52(sp)
  sw a0, 16(sp)
  li a0, 1
  sw a0, 20(sp)
  lw a0, 16(sp)
  lw a1, 20(sp)
  add a0, a0, a1
  sw a0, 24(sp)
  lw a0, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
  j func3_if_end1
func3_else0:
  lw a0, 52(sp)
  sw a0, 28(sp)
  lw a0, 48(sp)
  sw a0, 32(sp)
  lw a0, 28(sp)
  lw a1, 32(sp)
  add a0, a0, a1
  sw a0, 36(sp)
  li a0, 0
  sw a0, 40(sp)
  lw t0, 36(sp)
  mv a0, t0
  lw t0, 40(sp)
  mv a1, t0
  call func3
  sw a0, 44(sp)
  lw a0, 44(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret
func3_if_end1:
.globl func4
func4:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw a0, 24(sp)
  sw a1, 20(sp)
  sw a2, 16(sp)
  lw a0, 24(sp)
  sw a0, 4(sp)
  lw a0, 4(sp)
  beqz a0, func4_else0
  lw a0, 20(sp)
  sw a0, 8(sp)
  lw a0, 8(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
  j func4_if_end1
func4_else0:
  lw a0, 16(sp)
  sw a0, 12(sp)
  lw a0, 12(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
func4_if_end1:
.globl func5
func5:
  addi sp, sp, -16
  sw ra, 0(sp)
  sw a0, 12(sp)
  lw a0, 12(sp)
  sw a0, 4(sp)
  lw a0, 4(sp)
  neg a0, a0
  sw a0, 8(sp)
  lw a0, 8(sp)
  lw ra, 0(sp)
  addi sp, sp, 16
  ret
.globl func6
func6:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw a0, 28(sp)
  sw a1, 24(sp)
  lw a0, 28(sp)
  sw a0, 8(sp)
  lw a0, 8(sp)
  beqz a0, func6_and_false0
  lw a0, 24(sp)
  sw a0, 12(sp)
  lw a0, 12(sp)
  beqz a0, func6_and_false0
  li a0, 1
  sw a0, 4(sp)
  j func6_and_end1
func6_and_false0:
  li a0, 0
  sw a0, 4(sp)
func6_and_end1:
  lw a0, 4(sp)
  beqz a0, func6_else2
  li a0, 1
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
  j func6_if_end3
func6_else2:
  li a0, 0
  sw a0, 20(sp)
  lw a0, 20(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
func6_if_end3:
.globl func7
func7:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw a0, 20(sp)
  lw a0, 20(sp)
  sw a0, 4(sp)
  lw a0, 4(sp)
  seqz a0, a0
  sw a0, 8(sp)
  lw a0, 8(sp)
  beqz a0, func7_else0
  li a0, 1
  sw a0, 12(sp)
  lw a0, 12(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
  j func7_if_end1
func7_else0:
  li a0, 0
  sw a0, 16(sp)
  lw a0, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
func7_if_end1:
.globl nestedCalls
nestedCalls:
  addi sp, sp, -336
  sw ra, 0(sp)
  sw a0, 332(sp)
  sw a1, 328(sp)
  sw a2, 324(sp)
  sw a3, 320(sp)
  sw a4, 316(sp)
  sw a5, 312(sp)
  sw a6, 308(sp)
  sw a7, 304(sp)
  lw t0, 336(sp)
  sw t0, 300(sp)
  lw t0, 340(sp)
  sw t0, 296(sp)
  li a0, 2
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 292(sp)
  li a0, 8
  sw a0, 8(sp)
  lw a0, 8(sp)
  sw a0, 288(sp)
  li a0, 8
  sw a0, 12(sp)
  lw a0, 12(sp)
  sw a0, 284(sp)
  li a0, 9
  sw a0, 16(sp)
  lw a0, 16(sp)
  sw a0, 280(sp)
  lw a0, 292(sp)
  sw a0, 20(sp)
  lw t0, 20(sp)
  mv a0, t0
  call func7
  sw a0, 24(sp)
  lw a0, 288(sp)
  sw a0, 28(sp)
  lw t0, 28(sp)
  mv a0, t0
  call func5
  sw a0, 32(sp)
  lw t0, 24(sp)
  mv a0, t0
  lw t0, 32(sp)
  mv a1, t0
  call func6
  sw a0, 36(sp)
  lw a0, 284(sp)
  sw a0, 40(sp)
  lw t0, 36(sp)
  mv a0, t0
  lw t0, 40(sp)
  mv a1, t0
  call func2
  sw a0, 44(sp)
  lw a0, 280(sp)
  sw a0, 48(sp)
  lw t0, 44(sp)
  mv a0, t0
  lw t0, 48(sp)
  mv a1, t0
  call func3
  sw a0, 52(sp)
  lw t0, 52(sp)
  mv a0, t0
  call func5
  sw a0, 56(sp)
  lw a0, 332(sp)
  sw a0, 60(sp)
  lw a0, 328(sp)
  sw a0, 64(sp)
  lw t0, 64(sp)
  mv a0, t0
  call func5
  sw a0, 68(sp)
  lw a0, 324(sp)
  sw a0, 72(sp)
  lw a0, 320(sp)
  sw a0, 76(sp)
  lw t0, 76(sp)
  mv a0, t0
  call func7
  sw a0, 80(sp)
  lw t0, 72(sp)
  mv a0, t0
  lw t0, 80(sp)
  mv a1, t0
  call func6
  sw a0, 84(sp)
  lw a0, 316(sp)
  sw a0, 88(sp)
  lw a0, 312(sp)
  sw a0, 92(sp)
  lw t0, 92(sp)
  mv a0, t0
  call func7
  sw a0, 96(sp)
  lw t0, 88(sp)
  mv a0, t0
  lw t0, 96(sp)
  mv a1, t0
  call func2
  sw a0, 100(sp)
  lw t0, 68(sp)
  mv a0, t0
  lw t0, 84(sp)
  mv a1, t0
  lw t0, 100(sp)
  mv a2, t0
  call func4
  sw a0, 104(sp)
  lw a0, 308(sp)
  sw a0, 108(sp)
  lw t0, 104(sp)
  mv a0, t0
  lw t0, 108(sp)
  mv a1, t0
  call func3
  sw a0, 112(sp)
  lw a0, 304(sp)
  sw a0, 116(sp)
  lw t0, 112(sp)
  mv a0, t0
  lw t0, 116(sp)
  mv a1, t0
  call func2
  sw a0, 120(sp)
  lw a0, 300(sp)
  sw a0, 124(sp)
  lw a0, 296(sp)
  sw a0, 128(sp)
  lw t0, 128(sp)
  mv a0, t0
  call func7
  sw a0, 132(sp)
  lw t0, 124(sp)
  mv a0, t0
  lw t0, 132(sp)
  mv a1, t0
  call func3
  sw a0, 136(sp)
  lw a0, 292(sp)
  sw a0, 140(sp)
  lw t0, 120(sp)
  mv a0, t0
  lw t0, 136(sp)
  mv a1, t0
  lw t0, 140(sp)
  mv a2, t0
  call func1
  sw a0, 144(sp)
  lw t0, 56(sp)
  mv a0, t0
  lw t0, 60(sp)
  mv a1, t0
  lw t0, 144(sp)
  mv a2, t0
  call func4
  sw a0, 148(sp)
  lw a0, 288(sp)
  sw a0, 152(sp)
  lw a0, 284(sp)
  sw a0, 156(sp)
  lw t0, 156(sp)
  mv a0, t0
  call func7
  sw a0, 160(sp)
  lw a0, 280(sp)
  sw a0, 164(sp)
  lw t0, 160(sp)
  mv a0, t0
  lw t0, 164(sp)
  mv a1, t0
  call func3
  sw a0, 168(sp)
  lw t0, 152(sp)
  mv a0, t0
  lw t0, 168(sp)
  mv a1, t0
  call func2
  sw a0, 172(sp)
  lw t0, 148(sp)
  mv a0, t0
  lw t0, 172(sp)
  mv a1, t0
  call func3
  sw a0, 176(sp)
  lw a0, 332(sp)
  sw a0, 180(sp)
  lw a0, 328(sp)
  sw a0, 184(sp)
  lw t0, 176(sp)
  mv a0, t0
  lw t0, 180(sp)
  mv a1, t0
  lw t0, 184(sp)
  mv a2, t0
  call func1
  sw a0, 188(sp)
  lw a0, 324(sp)
  sw a0, 192(sp)
  lw t0, 188(sp)
  mv a0, t0
  lw t0, 192(sp)
  mv a1, t0
  call func2
  sw a0, 196(sp)
  lw a0, 320(sp)
  sw a0, 200(sp)
  lw a0, 316(sp)
  sw a0, 204(sp)
  lw a0, 312(sp)
  sw a0, 208(sp)
  lw t0, 208(sp)
  mv a0, t0
  call func5
  sw a0, 212(sp)
  lw t0, 204(sp)
  mv a0, t0
  lw t0, 212(sp)
  mv a1, t0
  call func3
  sw a0, 216(sp)
  lw a0, 308(sp)
  sw a0, 220(sp)
  lw t0, 220(sp)
  mv a0, t0
  call func5
  sw a0, 224(sp)
  lw t0, 216(sp)
  mv a0, t0
  lw t0, 224(sp)
  mv a1, t0
  call func2
  sw a0, 228(sp)
  lw a0, 304(sp)
  sw a0, 232(sp)
  lw a0, 300(sp)
  sw a0, 236(sp)
  lw t0, 236(sp)
  mv a0, t0
  call func7
  sw a0, 240(sp)
  lw t0, 228(sp)
  mv a0, t0
  lw t0, 232(sp)
  mv a1, t0
  lw t0, 240(sp)
  mv a2, t0
  call func1
  sw a0, 244(sp)
  lw a0, 296(sp)
  sw a0, 248(sp)
  lw t0, 248(sp)
  mv a0, t0
  call func5
  sw a0, 252(sp)
  lw t0, 244(sp)
  mv a0, t0
  lw t0, 252(sp)
  mv a1, t0
  call func2
  sw a0, 256(sp)
  lw a0, 292(sp)
  sw a0, 260(sp)
  lw t0, 256(sp)
  mv a0, t0
  lw t0, 260(sp)
  mv a1, t0
  call func3
  sw a0, 264(sp)
  lw t0, 196(sp)
  mv a0, t0
  lw t0, 200(sp)
  mv a1, t0
  lw t0, 264(sp)
  mv a2, t0
  call func1
  sw a0, 268(sp)
  lw a0, 268(sp)
  sw a0, 276(sp)
  lw a0, 276(sp)
  sw a0, 272(sp)
  lw a0, 272(sp)
  lw ra, 0(sp)
  addi sp, sp, 336
  ret
.globl main
main:
  addi sp, sp, -272
  sw ra, 0(sp)
  li a0, 0
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 256(sp)
  li a0, 12
  sw a0, 8(sp)
  lw t0, 8(sp)
  mv a0, t0
  call fibonacci
  sw a0, 12(sp)
  lw a0, 12(sp)
  sw a0, 252(sp)
  li a0, 22
  sw a0, 16(sp)
  li a0, 15
  sw a0, 20(sp)
  lw t0, 16(sp)
  mv a0, t0
  lw t0, 20(sp)
  mv a1, t0
  call gcd
  sw a0, 24(sp)
  lw a0, 24(sp)
  sw a0, 248(sp)
  li a0, 17
  sw a0, 28(sp)
  lw t0, 28(sp)
  mv a0, t0
  call isPrime
  sw a0, 32(sp)
  lw a0, 32(sp)
  sw a0, 244(sp)
  li a0, 8
  sw a0, 36(sp)
  lw t0, 36(sp)
  mv a0, t0
  call factorial
  sw a0, 40(sp)
  lw a0, 40(sp)
  sw a0, 240(sp)
  li a0, 7
  sw a0, 44(sp)
  li a0, 3
  sw a0, 48(sp)
  lw t0, 44(sp)
  mv a0, t0
  lw t0, 48(sp)
  mv a1, t0
  call combination
  sw a0, 52(sp)
  lw a0, 52(sp)
  sw a0, 236(sp)
  li a0, 3
  sw a0, 56(sp)
  li a0, 11
  sw a0, 60(sp)
  lw t0, 56(sp)
  mv a0, t0
  lw t0, 60(sp)
  mv a1, t0
  call power
  sw a0, 64(sp)
  lw a0, 64(sp)
  sw a0, 232(sp)
  li a0, 3
  sw a0, 68(sp)
  li a0, 5
  sw a0, 72(sp)
  li a0, 1
  sw a0, 76(sp)
  lw t0, 68(sp)
  mv a0, t0
  lw t0, 72(sp)
  mv a1, t0
  lw t0, 76(sp)
  mv a2, t0
  call complexFunction
  sw a0, 80(sp)
  lw a0, 80(sp)
  sw a0, 228(sp)
  li a0, 5
  sw a0, 84(sp)
  lw a0, 84(sp)
  neg a0, a0
  sw a0, 88(sp)
  li a0, 10
  sw a0, 92(sp)
  lw t0, 88(sp)
  mv a0, t0
  lw t0, 92(sp)
  mv a1, t0
  call shortCircuit
  sw a0, 96(sp)
  lw a0, 96(sp)
  sw a0, 224(sp)
  li a0, 10
  sw a0, 100(sp)
  lw t0, 100(sp)
  mv a0, t0
  call nestedLoopsAndConditions
  sw a0, 104(sp)
  lw a0, 104(sp)
  sw a0, 220(sp)
  li a0, 1
  sw a0, 108(sp)
  li a0, 2
  sw a0, 112(sp)
  li a0, 3
  sw a0, 116(sp)
  li a0, 4
  sw a0, 120(sp)
  li a0, 5
  sw a0, 124(sp)
  li a0, 6
  sw a0, 128(sp)
  li a0, 7
  sw a0, 132(sp)
  li a0, 8
  sw a0, 136(sp)
  li a0, 9
  sw a0, 140(sp)
  li a0, 10
  sw a0, 144(sp)
  addi sp, sp, -8
  lw t0, 116(sp)
  mv a0, t0
  lw t0, 120(sp)
  mv a1, t0
  lw t0, 124(sp)
  mv a2, t0
  lw t0, 128(sp)
  mv a3, t0
  lw t0, 132(sp)
  mv a4, t0
  lw t0, 136(sp)
  mv a5, t0
  lw t0, 140(sp)
  mv a6, t0
  lw t0, 144(sp)
  mv a7, t0
  lw t0, 148(sp)
  sw t0, 0(sp)
  lw t0, 152(sp)
  sw t0, 4(sp)
  call nestedCalls
  addi sp, sp, 8
  sw a0, 148(sp)
  lw a0, 148(sp)
  sw a0, 216(sp)
  lw a0, 252(sp)
  sw a0, 152(sp)
  lw a0, 248(sp)
  sw a0, 156(sp)
  lw a0, 152(sp)
  lw a1, 156(sp)
  add a0, a0, a1
  sw a0, 160(sp)
  lw a0, 244(sp)
  sw a0, 164(sp)
  lw a0, 160(sp)
  lw a1, 164(sp)
  add a0, a0, a1
  sw a0, 168(sp)
  lw a0, 240(sp)
  sw a0, 172(sp)
  lw a0, 168(sp)
  lw a1, 172(sp)
  add a0, a0, a1
  sw a0, 176(sp)
  lw a0, 236(sp)
  sw a0, 180(sp)
  lw a0, 176(sp)
  lw a1, 180(sp)
  sub a0, a0, a1
  sw a0, 184(sp)
  lw a0, 232(sp)
  sw a0, 188(sp)
  lw a0, 184(sp)
  lw a1, 188(sp)
  add a0, a0, a1
  sw a0, 192(sp)
  lw a0, 220(sp)
  sw a0, 196(sp)
  lw a0, 192(sp)
  lw a1, 196(sp)
  sub a0, a0, a1
  sw a0, 200(sp)
  li a0, 256
  sw a0, 204(sp)
  lw a0, 200(sp)
  lw a1, 204(sp)
  rem a0, a0, a1
  sw a0, 208(sp)
  lw a0, 208(sp)
  sw a0, 256(sp)
  lw a0, 256(sp)
  sw a0, 212(sp)
  lw a0, 212(sp)
  lw ra, 0(sp)
  addi sp, sp, 272
  ret
