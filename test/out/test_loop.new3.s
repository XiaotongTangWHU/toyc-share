.text
.globl main
main:
  addi sp, sp, -80
  sw ra, 0(sp)
  sw s4, 60(sp)
  sw s3, 64(sp)
  sw s2, 68(sp)
  sw s1, 72(sp)
  li s4, 0
  mv a0, s4
  sw a0, 56(sp)
  li t4, 100
  mv a0, t4
  sw a0, 52(sp)
main_while_cond0:
  lw a0, 56(sp)
  sw a0, 12(sp)
  li t5, 10
  lw a0, 12(sp)
  mv a1, t5
  slt a0, a0, a1
  mv t1, a0
  mv a0, t1
  beqz a0, main_while_end1
  lw a0, 56(sp)
  mv s2, a0
  li s1, 1
  mv a0, s2
  mv a1, s1
  add a0, a0, a1
  sw a0, 32(sp)
  sw a0, 56(sp)
  lw a0, 52(sp)
  mv t2, a0
  mv s3, t2
  mv a0, s3
  sw a0, 52(sp)
  j main_while_cond0
main_while_end1:
  lw a0, 52(sp)
  mv t6, a0
  mv a0, t6
  lw s4, 60(sp)
  lw s3, 64(sp)
  lw s2, 68(sp)
  lw s1, 72(sp)
  lw ra, 0(sp)
  addi sp, sp, 80
  ret

