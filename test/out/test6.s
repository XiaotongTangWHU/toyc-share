.text
.globl print
print:
  addi sp, sp, -32
  sw ra, 0(sp)
  li a0, 1
  sw a0, 4(sp)
  lw a0, 4(sp)
  sw a0, 20(sp)
  lw a0, 20(sp)
  sw a0, 8(sp)
  li a0, 1
  sw a0, 12(sp)
  lw a0, 8(sp)
  lw a1, 12(sp)
  add a0, a0, a1
  sw a0, 16(sp)
  lw a0, 16(sp)
  sw a0, 20(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
.globl main
main:
  addi sp, sp, -16
  sw ra, 0(sp)
  call print
  sw a0, 4(sp)
  li a0, 0
  sw a0, 8(sp)
  lw a0, 8(sp)
  lw ra, 0(sp)
  addi sp, sp, 16
  ret
