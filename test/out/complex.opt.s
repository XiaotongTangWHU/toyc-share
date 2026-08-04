.text
.globl add
add:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw s6, 12(sp)
  sw s5, 16(sp)
  mv s5, a0
  mv s6, a1
  mv a3, s5
  mv a2, s6
  mv a0, a3
  mv a1, a2
  add a0, a0, a1
  mv a2, a0
  mv a0, a2
  lw s6, 12(sp)
  lw s5, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret
.globl main
main:
  addi sp, sp, -32
  sw ra, 0(sp)
  sw s6, 12(sp)
  sw s5, 16(sp)
  sw s2, 20(sp)
  sw s1, 24(sp)
  li s1, 7
  mv s5, s1
  li s1, 0
  mv s6, s1
main_while_cond2:
  mv s1, s5
  li s2, 100
  mv a0, s1
  mv a1, s2
  slt a0, a0, a1
  mv s1, a0
  mv a0, s1
  beqz a0, main_while_end3
  mv s1, s5
  li s2, 1
  mv a0, s1
  mv a1, s2
  add a0, a0, a1
  mv s1, a0
  li s2, 50
  mv a0, s1
  mv a1, s2
  sub a0, a1, a0
  seqz a0, a0
  mv s2, a0
  mv s5, s1
  mv a0, s2
  beqz a0, main_if_end4
  j main_while_end3
main_if_end4:
  j main_while_cond2
main_while_end3:
  mv s1, s5
  mv s2, s6
  mv t0, s1
  mv a0, t0
  mv t0, s2
  mv a1, t0
  call add
  li s1, 0
  mv a0, s1
  lw s6, 12(sp)
  lw s5, 16(sp)
  lw s2, 20(sp)
  lw s1, 24(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret

