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
  add a2, a3, a2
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
  li a2, 7
  mv s5, a2
  li a2, 0
  mv s6, a2
main_while_cond2:
  mv a2, s5
  li a3, 100
  slt a2, a2, a3
  beqz a2, main_while_end3
  mv a2, s5
  li a3, 1
  add a2, a2, a3
  li a3, 50
  sub a3, a2, a3
  seqz a3, a3
  mv s5, a2
  beqz a3, main_if_end4
  j main_while_end3
main_if_end4:
  j main_while_cond2
main_while_end3:
  mv a2, s5
  mv a3, s6
  mv a0, a2
  mv a1, a3
  call add
  li a2, 0
  mv a0, a2
  lw s6, 12(sp)
  lw s5, 16(sp)
  lw ra, 0(sp)
  addi sp, sp, 32
  ret

