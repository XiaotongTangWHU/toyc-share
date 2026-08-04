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
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
.globl main
main:
  addi sp, sp, -16
  sw ra, 0(sp)
  li a0, 3
  sw a0, 4(sp)
  li a0, 4
  sw a0, 8(sp)
  lw t0, 4(sp)
  mv a0, t0
  lw t0, 8(sp)
  mv a1, t0
  call add
  sw a0, 12(sp)
  lw a0, 12(sp)
  lw ra, 0(sp)
  addi sp, sp, 16
  ret
  lw ra, 0(sp)
  addi sp, sp, 16
  ret
