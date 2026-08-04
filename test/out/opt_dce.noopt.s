.text
.globl main
main:
  addi sp, sp, -48
  sw ra, 0(sp)
  li a0, 1
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 32(sp)
  li a0, 2
  sw a0, 8(sp)
  lw a0, 8(sp)
  sw a0, 28(sp)
  lw a0, 32(sp)
  sw a0, 12(sp)
  li a0, 0
  sw a0, 16(sp)
  lw a0, 12(sp)
  lw a1, 16(sp)
  add a0, a0, a1
  sw a0, 20(sp)
  lw a0, 20(sp)
  sw a0, 32(sp)
  lw a0, 32(sp)
  sw a0, 24(sp)
  lw a0, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
  lw ra, 0(sp)
  addi sp, sp, 48
  ret
