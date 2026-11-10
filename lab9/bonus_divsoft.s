# bonus_divsoft.s -- Lab 09 Bonus (唯一可选挑战): 用软件实现"恢复余数除法" (框架)
#
# Lecture 4 p22 (本讲义 p15):
#   Dividend = Quotient x Divisor + Remainder
#   每轮把余数左移一位拉入被除数的一位 -> 试减除数
#     够减  : 保留差值, 商位 = 1
#     不够减: 恢复原余数, 商位 = 0   (restoring division)
#   两种写法等价: "先减, 为负再加回除数" 或 "先用 sltu 比较, 够减才减";
#     下面的提示采用后者, 不够减时根本没减, 自然不需要真的加回。
#
# 思路提示:
#   1) 余数寄存器是 64(+1) 位 = (carry : R_hi : R_lo), 初始 R_lo = 被除数
#      carry 是第 33 位: 除数 > 2^31 时 R_hi 左移会溢出, 必须靠它
#   2) 判断够不够减: carry = 1 一定够减; 否则用 sltu 比较 R_hi 与除数
#   3) 够减时 subu 自动抵消第 33 位的借位, 记得清 carry 并置商位 1
#   4) 共 32 轮; 结束时 R_hi 就是余数
#
# 接口: divSoft(a0 = dividend, a1 = divisor != 0) -> v0 = quotient, v1 = remainder
#   driver 会用 divu 逐项对照 (7/2, 100/7, 12345/67, 0xFFFFFFFF/3,
#   0x80000000/0x80000001 等边界用例), 全部 [OK] 才算完成
#   注意: 打印过程改过 $a0/$a1, 调用 divSoft 前必须恢复两个参数
#
# 只允许使用 li / move / sll / srl / andi / ori / or / addu / addi /
#            subu / sltu / beq / bne   (禁止 div / divu)
# 需要补全的位置以 # TODO 标出 (共 3 处)

.data
head: .asciiz "=== Lab 09 Bonus: restoring division ===\n"
cM:   .asciiz "\nCase: "
divM: .asciiz " / "
swM:  .asciiz "\n  software: q = "
hwM:  .asciiz "\n  hardware: q = "
rM:   .asciiz "   r = "
okM:  .asciiz "   [OK]\n"
badM: .asciiz "   [MISMATCH]\n"

.text
.globl main
main:
    li   $v0,4
    la   $a0,head
    syscall

    li   $a0,7
    li   $a1,2
    jal  run_case

    li   $a0,100
    li   $a1,7
    jal  run_case

    li   $a0,12345
    li   $a1,67
    jal  run_case

    li   $a0,0xFFFFFFFF
    li   $a1,3
    jal  run_case

    # 除数 > 2^31: 考察第 33 位进位是否处理正确
    li   $a0,0x80000000
    li   $a1,0x80000001
    jal  run_case

    li   $a0,0xFFFFFFFF
    li   $a1,1
    jal  run_case

    li   $v0,10
    syscall

# run_case(a0 = dividend, a1 = divisor): 打印软件结果与 divu 结果并比较
run_case:
    addi $sp,$sp,-12
    sw   $ra,0($sp)
    sw   $s0,4($sp)
    sw   $s1,8($sp)
    move $s0,$a0
    move $s1,$a1

    li   $v0,4
    la   $a0,cM
    syscall
    li   $v0,36               # 无符号十进制
    move $a0,$s0
    syscall
    li   $v0,4
    la   $a0,divM
    syscall
    li   $v0,36
    move $a0,$s1
    syscall

    move $a0,$s0             # 恢复 dividend / divisor 两个参数
    move $a1,$s1
    jal  divSoft             # 注意: 上面的打印改过 $a0, 调用前必须恢复参数
    move $t4,$v0             # q_soft
    move $t5,$v1             # r_soft

    divu $s0,$s1             # 硬件: LO = quotient, HI = remainder
    mflo $t6                 # q_hard
    mfhi $t7                 # r_hard

    li   $v0,4
    la   $a0,swM
    syscall
    li   $v0,36
    move $a0,$t4
    syscall
    li   $v0,4
    la   $a0,rM
    syscall
    li   $v0,36
    move $a0,$t5
    syscall

    li   $v0,4
    la   $a0,hwM
    syscall
    li   $v0,36
    move $a0,$t6
    syscall
    li   $v0,4
    la   $a0,rM
    syscall
    li   $v0,36
    move $a0,$t7
    syscall

    bne  $t4,$t6,mismatch
    bne  $t5,$t7,mismatch
    li   $v0,4
    la   $a0,okM
    syscall
    j    rc_done
mismatch:
    li   $v0,4
    la   $a0,badM
    syscall
rc_done:
    lw   $ra,0($sp)
    lw   $s0,4($sp)
    lw   $s1,8($sp)
    addi $sp,$sp,12
    jr   $ra

# divSoft(a0 = dividend, a1 = divisor) -> v0 = quotient, v1 = remainder
# 只用 $t 寄存器与 $v0/$v1, 不调用其它过程, 无需栈帧
divSoft:
    li   $v0,0               # quotient = 0
    move $t0,$a0             # R_lo = dividend
    li   $t1,0               # R_hi = 0
    li   $t5,0               # carry = 33rd bit of R_hi
    li   $t2,32              # 32 rounds
d_loop:
    # TODO 1: (carry : R_hi : R_lo) 整体左移 1 位, 商也左移空出最低位
    #   提示: 先用 srl 取出各段最高位, 再用 sll 移位、用 or 拼接
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------

    # TODO 2: 试减除数 —— 够减 (carry=1 或 R_hi >= divisor) 就 subu
    #         并置商位 1; 不够减就保持原余数, 商位为 0
    #   提示: sltu 比较 R_hi 与 $a1; ori $v0,$v0,1 置商位
    #   说明: 若写成"先减、不够减再加回除数"的 restoring 形式, 结果相同
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------

    addi $t2,$t2,-1
    bne  $t2,$zero,d_loop

    # TODO 3: 把余数 (R_hi) 放进 $v1
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    jr   $ra
