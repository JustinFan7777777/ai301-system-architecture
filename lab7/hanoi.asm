# hanoi.s Bonus A Tower of Hanoi
# hanoi(n, from, to, via)
.data
prompt:  .asciiz "Input n:\n"
move_msg:.asciiz "Move disk "
from_msg:.asciiz " from "
to_msg:  .asciiz " to "
newline: .asciiz "\n"
A: .asciiz "A"
B: .asciiz "B"
C: .asciiz "C"

.text
.globl main

main:
    li $v0,4
    la $a0,prompt
    syscall
    
    li $v0,5
    syscall
    
    # hanoi(n, from=A, to=C, via=B)
    move $a0, $v0
    
    la   $a1, A
    la   $a2, C
    la   $a3, B
    
    jal hanoi

    li $v0,10
    syscall

# hanoi($a0=n, $a1=from, $a2=to, $a3=via)
hanoi:
    # ============================================================
    # 栈帧 ra s0 s1 s2 s3 → 5 words 20字节
    # ============================================================
    
    addi $sp, $sp, -20
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)



    # ============================================================
    # 保存参数 a0 - a3 到s寄存器
    # ============================================================
    
    move $s0, $a0
    # $s0 = n
    
    move $s1, $a1
    # s1 = from
    
    move $s2, $a2
    # s2 = to
    
    move $s3, $a3
    # $s3 = via



    # ============================================================
    # base case n ==1
    # ============================================================

    # judge if now is in base case or not，if not then branch to h_recur
    
    li $t0, 1
    bne $s0, $t0, h_recur
    # if n != 1 -> h_recur

    # print move disk 1 from X to Y
    
    li $v0, 4
    la $a0, move_msg
    syscall
    # print "Move disk "
    
    li $v0, 1
    li $a0, 1
    syscall
    # print disk number 1
    
    li $v0, 4
    la $a0, from_msg
    syscall
    # print " from "
    
    li $v0, 4
    move $a0, $s1
    syscall
    # print source tower
    
    li $v0, 4
    la $a0, to_msg
    syscall
    # print " to "
    
    li $v0, 4
    move $a0, $s2
    syscall
    # print destination tower
    
    li $v0, 4
    la $a0, newline
    syscall
    # print newline

    j h_exit

h_recur:
    # hanoi(n‑1, from, via, to)
    
    # original:
    # $s0 = n
    # $s1 = from
    # $s2 = to
    # $s3 = via
    
    # new:
    # $a0 = n - 1
    # $a1 = from
    # $a2 = via
    # $a3 = to
    
    addi $a0, $s0, -1
    move $a1, $s1
    move $a2, $s3
    move $a3, $s2
    
    jal hanoi



    # print move disk n from 'from' to 'to'
    
    li $v0, 4
    la $a0, move_msg
    syscall
    # print "Move disk "
    
    li $v0, 1
    move $a0, $s0
    syscall
    # print disk number n
    
    li $v0, 4
    la $a0, from_msg
    syscall
    # print " from "
    
    li $v0, 4
    move $a0, $s1
    syscall
    # print source tower
    
    li $v0, 4
    la $a0, to_msg
    syscall
    # print " to "
    
    li $v0, 4
    move $a0, $s2
    syscall
    # print destination tower
    
    li $v0, 4
    la $a0, newline
    syscall
    # print newline



    # hanoi(n‑1, via, to, from)
    
    addi $a0, $s0, -1
    move $a1, $s3
    move $a2, $s2
    move $a3, $s1
    
    jal hanoi



h_exit:
    # ============================================================
    # lw 复原stack
    # ============================================================
    
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    
    addi $sp, $sp, 20

    jr $ra
