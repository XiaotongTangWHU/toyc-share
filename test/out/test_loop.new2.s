.text
.globl main
main:
  addi sp, sp, -96
  sw ra, 0(sp)
  sw s5, 60(sp)
  sw s4, 64(sp)
  sw s3, 68(sp)
  sw s2, 72(sp)
  sw s1, 76(sp)
  sw s0, 80(sp)
  li s3, 0
  mv a0, s3
  sw a0, 56(sp)
  li t4, 100
  mv a0, t4
  sw a0, 52(sp)
main_while_cond0:
  lw a0, 56(sp)
  mv s5, a0
  li t5, 10
  mv a0, s5
  mv a1, t5
  slt a0, a0, a1
  mv t1, a0
  mv a0, t1
  beqz a0, main_while_end1
  lw a0, 56(sp)
  mv s1, a0
  li s0, 1
  mv a0, s1
  mv a1, s0
  add s4, a0, a1
  mv a0, s4
  sw a0, 56(sp)
  lw a0, 52(sp)
  mv t2, a0
  mv s2, t2
  mv a0, s2
  sw a0, 52(sp)
  j main_while_cond0
main_while_end1:
  lw a0, 52(sp)
  mv t6, a0
  mv a0, t6
  lw s5, 60(sp)
  lw s4, 64(sp)
  lw s3, 68(sp)
  lw s2, 72(sp)
  lw s1, 76(sp)
  lw s0, 80(sp)
  lw ra, 0(sp)
  addi sp, sp, 96
  ret

