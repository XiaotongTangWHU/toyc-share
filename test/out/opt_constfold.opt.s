.text
.globl main
main:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw s6, 16(sp)
  sw s5, 20(sp)
  li a3, 5
  li a2, 20
  li a4, 20
  mv s6, a3
  mv s5, a2
  mv a0, a4
  lw s6, 16(sp)
  lw s5, 20(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret

