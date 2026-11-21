# lab_task_mulcheck.s -- Lab 09 Task 1 (必做): 溢出安全的乘法 (框架)
#
# 任务: 实现 mulCheck(a, b), 判断 32x32 的乘积能否放进 32 位有符号整数
#   接口: a0 = a, a1 = b  ->  v0 = LO, v1 = 1 表示溢出, 0 表示装得下
#
# 判定规则 (Lecture 4 p20 "Can test HI value to see if product overflows"):
#   LO >= 0  ->  HI 必须是  0
#   LO <  0  ->  HI 必须是 -1 (0xFFFFFFFF, 也就是 LO 的符号扩展)
#   其它     ->  乘积超出 [-2^31, 2^31-1]
#
# 坑: "HI != 0 就溢出" 只对正数成立!  -3 x 5 = -15 时 HI = 0xFFFFFFFF 却完全合法
#
# 自测:
#   100000 x 100000   -> Overflow! HI = 2, LO = 1410065408
#   1000 x 2000       -> Fits in 32 bits: result = 2000000
#   -3 x 5            -> Fits in 32 bits: result = -15
#   2147483647 x 2    -> Overflow! (结果 4294967294 装不下)
#
# 需要补全的位置以 # TODO 标出 (共 2 处)

.data
pA:   .asciiz "Enter a: "
pB:   .asciiz "Enter b: "
okM:  .asciiz "Fits in 32 bits: result = "
ovfM: .asciiz "Overflow! HI = "
loM:  .asciiz "   LO = "
nl:   .asciiz "\n"

.text
.globl main
main:
    li   $v0,4
    la   $a0,pA
    syscall
    li   $v0,5
    syscall
    move $s0,$v0             # a
    li   $v0,4
    la   $a0,pB
    syscall
    li   $v0,5
    syscall
    move $s1,$v0             # b

    move $a0,$s0
    move $a1,$s1
    jal  mulCheck
    move $t0,$v0             # LO
    move $t1,$v1             # overflow flag

    bne  $t1,$zero,ovf_print
    li   $v0,4
    la   $a0,okM
    syscall
    li   $v0,1
    move $a0,$t0
    syscall
    li   $v0,4
    la   $a0,nl
    syscall
    j    done

ovf_print:
    mult $s0,$s1             # 重新算一次只为打印 HI (演示用)
    mfhi $s2
    li   $v0,4
    la   $a0,ovfM
    syscall
    li   $v0,1
    move $a0,$s2
    syscall
    li   $v0,4
    la   $a0,loM
    syscall
    li   $v0,1
    move $a0,$t0
    syscall
    li   $v0,4
    la   $a0,nl
    syscall
done:
    li   $v0,10
    syscall

# mulCheck: a0=a, a1=b -> v0=LO, v1=overflow flag
mulCheck:
    mult  $a0,$a1            # 64-bit product -> HI:LO
    mfhi  $t0                # high half
    mflo  $t1                # low half

    # TODO 1: LO >= 0 时, HI 必须是 0; 否则 j ovf
    # TODO 2: LO <  0 时, HI 必须是 -1 (li $t2,-1); 否则 j ovf
    #   提示: bgez / bne
    # ------------------------------------------------------------
    # (你的检查代码写在这里)
    # ------------------------------------------------------------
    
    # determine the sign of LO
    bgez $t1, check_positive
    # bgez = branch if greater than or equal to zero
    # if LO >= 0:
    # jump to check_positive
    # if LO < 0:
    # continue to check the negative case
    
    # check the negative case (LO < 0):
    li $t2, -1
    # for a valid negative 32-bit product,
    # HI must equal 0xFFFFFFFF = -1 (signed number),
    # which is the sign extension of a negative 32-bit integer.
    
    bne $t0, $t2, ovf
    # bne = branch if not equal
    # if HI != -1:
    # the upper 32 bits are not a valid sign extension,
    # therefore the overflow occurs.
    # if HI == -1:
    # the product fits in signed 32 bits.
    
    j safe
    # negative case passes the overflow check,
    # so we jump to the safe return block.
    
# now check the non-negative case (LO >= 0)
check_positive:
    
    bne $t0, $zero, ovf
    # for a valid non-negative 32-bit product,
    # HI must equal 0x00000000 = 0
    # if HI != 0,
    # the upper 32 bits are not a valid sign extension,
    # so overflow occurs.
    # if HI == 0:
    # the product fits in signed 32 bits.
    
# no overflow:
safe:

    li $v1, 0
    # set overflow flag to 0 (no overflow)
    
    move $v0, $t1
    # return LO as the 32-bit multiplication result
    
    jr $ra
    # return to the caller
    
# overflow:
ovf:

    li $v1, 1
    # set overflow flag to 1 (overflow detected)
    
    move $v0, $t1
    # LO alone does not represent the full product, we still return it.
    
    jr $ra
    # return to the caller
