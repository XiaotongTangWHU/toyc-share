.text
.globl main
main:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw s6, 16(sp)
  sw s5, 20(sp)
  li a3, 0
  li a2, 0
  mv s6, a3
  mv s5, a2
main_while_cond0:
  mv a3, s6
  li a2, 10
  mv a0, a3
  mv a1, a2
  slt a0, a0, a1
  mv a2, a0
  mv a0, a2
  beqz a0, main_while_end1
  mv a2, s5
  mv a3, s6
  mv a0, a2
  mv a1, a3
  add a0, a0, a1
  mv a2, a0
  li a4, 1
  mv a0, a3
  mv a1, a4
  add a0, a0, a1
  mv a3, a0
  mv s5, a2
  mv s6, a3
  j main_while_cond0
main_while_end1:
  mv a2, s5
  mv a0, a2
  lw s6, 16(sp)
  lw s5, 20(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret

