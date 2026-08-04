.text
.globl main
main:
  addi sp, sp, -64
  sw ra, 0(sp)
  li a0, 0
  sw a0, 4(sp)
  sw a0, 56(sp)
  li a0, 100
  sw a0, 8(sp)
  sw a0, 52(sp)
main_while_cond0:
  lw a0, 56(sp)
  sw a0, 12(sp)
  li a0, 10
  sw a0, 16(sp)
  lw a0, 12(sp)
  lw a1, 16(sp)
  slt a0, a0, a1
  sw a0, 20(sp)
  beqz a0, main_while_end1
  lw a0, 56(sp)
  sw a0, 24(sp)
  li a0, 1
  sw a0, 28(sp)
  lw a0, 24(sp)
  lw a1, 28(sp)
  add a0, a0, a1
  sw a0, 32(sp)
  sw a0, 56(sp)
  lw a0, 52(sp)
  sw a0, 36(sp)
  sw a0, 44(sp)
  sw a0, 52(sp)
  j main_while_cond0
main_while_end1:
  lw a0, 52(sp)
  sw a0, 48(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret

