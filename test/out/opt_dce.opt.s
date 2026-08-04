.text
.globl main
main:
  addi sp, sp, -32
  sw ra, 0(sp)
  li a0, 1
  sw a0, 24(sp)
  lw a0, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
