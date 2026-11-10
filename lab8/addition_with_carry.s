# bonus_64bit.s -- Lab 08 Bonus B (框架): 64 位加法与进位链
#
# 一个 32 位寄存器装不下 64 位数? 用两个寄存器拼成 (hi, lo)
# 低 32 位相加可能产生进位 -- 怎么知道?
#   sltu: 无符号比较。若 sum_lo < a_lo, 说明低半段"绕圈"了, 进位 = 1
#
# Case 1 (带进位) 
# Case 2 (无进位) 
#
# 

.data
case1A: .asciiz "Case 1: A = 0x00000000_FFFFFFFF, B = 0x00000000_00000001\n"
case2A: .asciiz "\nCase 2: A = 0x00000000_12345678, B = 0x00000000_00000001\n"
carryM: .asciiz "  carry = "
hiM:    .asciiz "  hi    = "
loM:    .asciiz "  lo    = "
newline: .asciiz "\n"

.text
.globl main

main:
    # ---- Case 1: 低半段溢出, 进位进到高半段 ----
    li $s0, 0x00000000        # A_hi
    li $s1, 0xFFFFFFFF        # A_lo
    li $s2, 0x00000000        # B_hi
    li $s3, 0x00000001        # B_lo

    li   $v0, 4
    la   $a0, case1A
    syscall

    # ------------------------------------------------------------
    # (你的代码写在这里)
    # 提示: addu 算 lo_sum -> sltu 判进位 -> 两个 addu 算 hi
    # ------------------------------------------------------------
    
    # case 1: 64-bit addition with carry
    
    # note that we use 'addu' instead of 'add'
    # if we use 'add', it will trigger: arithmetic overflow exception
    # but once using 'addu', it will not trigger any exception,
    # instead, it remains the lower 32 bits of the result, for instance:
    # 0xFFFFFFFF + 0x00000001 = 0x10000_0000 -> 0x0000_0000
    
    # also, since we are using 'addu', we should also use 'sltu' in pair,
    # cuz what we are doing is to compare two unsigned number,
    # which means we do not care about the sign bit,
    # or whether the number is negative or positive
    # all we need to do is to check whether there is indeed a carry.
    
    # step 1: add lower 32 bits
    addu $t0, $s1, $s3
    # $s1 = lower part of A
    # $s3 = lower part of B
    
    # step 2: detect unsigned carry
    sltu $t2, $t0, $s1
    # $t2 = 1, if result < lower part of A
    # if carry occurs, for instance in our example:
    # result = 0x00000000 (with a carrier) < 0xFFFFFFFF
    # so that $t2 is set to 1 ($t2 = carry)
    
    # step 3: add upper 32 bits
    addu $t1, $s0, $s2
    # $s0 = upper part of A
    # $s2 = upper part of B
    
    # step 4: add carry to upper result
    addu $t1, $t1, $t2
    # $t2 is the carry we calculated before
    

    li   $v0, 4
    la   $a0, carryM
    syscall
    li   $v0, 1
    move $a0, $t2
    syscall
    li   $v0, 4
    la   $a0, hiM
    syscall
    li   $v0, 34
    move $a0, $t1
    syscall
    li   $v0, 4
    la   $a0, loM
    syscall
    li   $v0, 34
    move $a0, $t0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    # ---- Case 2: 无进位 ----
    li $s1, 0x12345678        # A_lo
    li $s3, 0x00000001        # B_lo (A_hi, B_hi 仍为 0)

    li   $v0, 4
    la   $a0, case2A
    syscall

    # ------------------------------------------------------------
    # (你的代码写在这里)
    # 提示: addu 算 lo_sum -> sltu 判进位 -> 两个 addu 算 hi
    # ------------------------------------------------------------
    
    # case 2: 64-bit addition without carry
    # note that case 2 & case 1 share exactly the same code
    
    # step 1: add lower 32 bits
    addu $t0, $s1, $s3
    
    # step 2: detect unsigned carry
    sltu $t2, $t0, $s1
    
    # step 3: add upper 32 bits
    addu $t1, $s0, $s2
    
    # step 4: add carry to upper result
    addu $t1, $t1, $t2


    li   $v0, 4
    la   $a0, carryM
    syscall
    li   $v0, 1
    move $a0, $t2
    syscall
    li   $v0, 4
    la   $a0, hiM
    syscall
    li   $v0, 34
    move $a0, $t1
    syscall
    li   $v0, 4
    la   $a0, loM
    syscall
    li   $v0, 34
    move $a0, $t0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    li   $v0, 10
    syscall
