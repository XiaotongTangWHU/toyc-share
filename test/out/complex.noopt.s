.text
.globl add
add:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw a0, 20(sp)
  sw a1, 16(sp)
  lw a0, 20(sp)
  sw a0, 4(sp)
  lw a0, 16(sp)
  sw a0, 8(sp)
  lw a0, 4(sp)
  lw a1, 8(sp)
  add a0, a0, a1
  sw a0, 12(sp)
  lw a0, 12(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
.globl main
main:
  addi sp, sp, -112
  sw ra, 0(sp)
  li a0, 1
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 108(sp)
  li a0, 2
  sw a0, 8(sp)
  lw a0, 8(sp)
  sw a0, 104(sp)
  lw a0, 108(sp)
  sw a0, 12(sp)
  lw a0, 104(sp)
  sw a0, 16(sp)
  li a0, 3
  sw a0, 20(sp)
  lw a0, 16(sp)
  lw a1, 20(sp)
  mul a0, a0, a1
  sw a0, 24(sp)
  lw a0, 12(sp)
  lw a1, 24(sp)
  add a0, a0, a1
  sw a0, 28(sp)
  lw a0, 28(sp)
  sw a0, 108(sp)
  lw a0, 108(sp)
  sw a0, 32(sp)
  li a0, 10
  sw a0, 36(sp)
  lw a0, 32(sp)
  lw a1, 36(sp)
  slt a0, a1, a0
  sw a0, 40(sp)
  lw a0, 40(sp)
  beqz a0, main_else0
  lw a0, 108(sp)
  sw a0, 44(sp)
  lw a0, 44(sp)
  sw a0, 104(sp)
  j main_if_end1
main_else0:
  li a0, 0
  sw a0, 48(sp)
  lw a0, 48(sp)
  sw a0, 104(sp)
main_if_end1:
main_while_cond2:
  lw a0, 108(sp)
  sw a0, 52(sp)
  li a0, 100
  sw a0, 56(sp)
  lw a0, 52(sp)
  lw a1, 56(sp)
  slt a0, a0, a1
  sw a0, 60(sp)
  lw a0, 60(sp)
  beqz a0, main_while_end3
  lw a0, 108(sp)
  sw a0, 64(sp)
  li a0, 1
  sw a0, 68(sp)
  lw a0, 64(sp)
  lw a1, 68(sp)
  add a0, a0, a1
  sw a0, 72(sp)
  lw a0, 72(sp)
  sw a0, 108(sp)
  lw a0, 108(sp)
  sw a0, 76(sp)
  li a0, 50
  sw a0, 80(sp)
  lw a0, 76(sp)
  lw a1, 80(sp)
  sub a0, a1, a0
  seqz a0, a0
  sw a0, 84(sp)
  lw a0, 84(sp)
  beqz a0, main_if_end4
  j main_while_end3
main_if_end4:
  j main_while_cond2
  j main_while_cond2
main_while_end3:
  lw a0, 108(sp)
  sw a0, 88(sp)
  lw a0, 104(sp)
  sw a0, 92(sp)
  lw t0, 88(sp)
  mv a0, t0
  lw t0, 92(sp)
  mv a1, t0
  call add
  sw a0, 96(sp)
  li a0, 0
  sw a0, 100(sp)
  lw a0, 100(sp)
  lw ra, 0(sp)
  addi sp, sp, 112
  ret
