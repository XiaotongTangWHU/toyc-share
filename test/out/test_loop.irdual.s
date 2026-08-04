.text
.globl main
main:
  addi sp, sp, -64
  sw ra, 0(sp)
  sw s6, 52(sp)
  sw s5, 56(sp)
  li t4, 0
  li a4, 100
  mv s6, a4
  mv s5, t4
main_while_cond0:
  mv t6, s5
  li a5, 10
  mv a0, t6
  mv a1, a5
  slt a0, a0, a1
  mv a2, a0
  mv a0, a2
  beqz a0, main_while_end1
  mv t1, s5
  li a7, 1
  mv a0, t1
  mv a1, a7
  add a0, a0, a1
  mv t5, a0
  mv a3, s6
  mv t2, a3
  mv s6, t2
  mv s5, t5
  j main_while_cond0
main_while_end1:
  mv a6, s6
  mv a0, a6
  lw s6, 52(sp)
  lw s5, 56(sp)
  lw ra, 0(sp)
  addi sp, sp, 64
  ret

