# fib-memo.s Bonus B 记忆化递归fib
#

.data
memo:   .word -1 : 31       # memo[0..30], -1未计算
prompt: .asciiz "Enter n:\n"
outmsg: .asciiz "fib(n) = "

.text
.globl main

main:
    li $v0,4
    la $a0,prompt
    syscall
    
    li $v0,5
    syscall
    
    move $a0,$v0
    
    jal fib_memo
    
    move $t0,$v0

    li $v0,4
    la $a0,outmsg
    syscall
    
    li $v0,1
    move $a0,$t0
    syscall
    
    li $v0,10
    syscall


fib_memo:
    # ============================================================
    # 第1部分：栈帧 sw ra s0 s1 s2
    # ============================================================

    addi $sp, $sp, -16
    # allocate 16 bytes on stack
    
    sw $ra, 0($sp)
    # store return address
    
    sw $s0, 4($sp)
    # store original $s0
    
    sw $s1, 8($sp)
    # store original $s1
    
    sw $s2, 12($sp)
    # store original $s2
    


    # ============================================================
    # 第2部分：保存参数n，加载memo表基址（$s0/$s2 跨调用存活）
    # ============================================================
    
    move $s0, $a0
    # save current argument n
    # otherwise it will be modified
    
    la $s2, memo
    # $s2 = memo[0]



    # ============================================================
    # 第3部分 base case (go to m_return0 / m_return1)
    # ============================================================
    
    beq $s0, $zero, m_return0
    # n == 0 -> return 0
    
    li $t0, 1
    beq $s0, $t0, m_return1
    # n == 1 -> return 1



    # ============================================================
    # 查询memo缓存，若命中缓存直接返回
    # ============================================================
    
    sll $t0, $s0, 2
    # $t0 = n * 4
    
    add $t0, $s2, $t0
    # $t0 = address of memo[n]
    
    lw $t1, 0($t0)
    # $t1 = memo[n]
    
    li $t2, -1
    beq $t1, $t2, memo_compute
    # memo[n] = -1 -> not computed yet -> need to compute
    
    move $v0, $t1
    # cache hit -> return value = memo[n]
    
    j memo_exit



    # ============================================================
    # 若未命中，计算 fib(n-1) fib(n-2)
    # ============================================================
    
memo_compute:

    addi $a0, $s0, -1
    # $a0 = n - 1
    
    jal fib_memo
    # call fib_memo(n - 1)
    
    move $s1, $v0
    # after returning:
    # $v0 = fib(n - 1)
    
    addi $a0, $s0, -2
    # $a0 = n - 2
    
    jal fib_memo
    # call fib_memo(n - 2)
    
    # after returning
    # $v0 = fib(n - 2)
    
    add $v0, $v0, $s1
    # $v0 = fib(n - 1) + fib(n - 2)
    
    sll $t0, $s0, 2
    # $t0 = n * 4
    
    add $t0, $s2, $t0
    # $t0 = address of memo[n]
    
    sw $v0, 0($t0)
    # memo[n] = fib[n]
    
    j    memo_exit


m_return1:
    li $v0,1
    j memo_exit


m_return0:
    li $v0,0
    j memo_exit


memo_exit:
    # ============================================================
    # lw 复原stack
    # ============================================================
    
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    
    addi $sp, $sp, 16

    jr $ra
