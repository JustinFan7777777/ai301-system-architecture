# lab_task_satadd.s -- Lab 08 Task 2 (必做): 饱和加法 satAdd
#
# 普通加法溢出会"绕圈" (音频里 32000 + 8000 变成刺耳的负爆音);
# 饱和加法溢出时钳制到边界 (DSP/音频/图像处理的标准做法):
#
#   satAdd(a,b):  正方向溢出 (结果应为正却变负) ->  2147483647 (INT_MAX)
#                 负方向溢出 (结果应为负却变正) -> -2147483648 (INT_MIN)
#                 正常                            ->  a + b
#
# 需要补全的位置以 # TODO 标出 (共 2 处: 正/负方向溢出分支)

.data
promptA: .asciiz "Enter a: "
promptB: .asciiz "Enter b: "
wrapMsg: .asciiz "Plain addu wraps to: "
satMsg:  .asciiz "satAdd(a,b) = "
newline: .asciiz "\n"

.text
.globl main

main:
    # ---- 读入 a, b ----
    li   $v0, 4
    la   $a0, promptA
    syscall
    li   $v0, 5
    syscall
    move $t2, $v0             # t2 = a
    li   $v0, 4
    la   $a0, promptB
    syscall
    li   $v0, 5
    syscall
    move $t3, $v0             # t3 = b

    # ---- 对照组: 普通 addu 会绕圈 ----
    addu $t0, $t2, $t3
    li   $v0, 4
    la   $a0, wrapMsg
    syscall
    li   $v0, 1
    move $a0, $t0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    # ---- 实验组: 饱和加法 ----
    move $a0, $t2
    move $a1, $t3
    jal  satAdd
    move $t0, $v0
    li   $v0, 4
    la   $a0, satMsg
    syscall
    li   $v0, 1
    move $a0, $t0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    li   $v0, 10
    syscall

satAdd:
    # ---- 栈帧: 用了 s 寄存器就必须保存 (lab05 约定) ----
    addi $sp, $sp, -16
    sw   $ra, 0($sp)
    sw   $s0, 4($sp)
    sw   $s1, 8($sp)
    sw   $s2, 12($sp)

    move $s0, $a0             # a
    move $s1, $a1             # b
    addu $s2, $s0, $s1        # sum

    # TODO 1: 正方向溢出 -> $v0 = 2147483647
    #   条件: a≥0 且 b≥0 且 sum<0   (bltz / bgez 组合)

    # ------------------------------------------------------------
    # (你的检查代码写在这里)
    # ------------------------------------------------------------
    
    # positive overflow:
    # condition: a >= 0, b >= 0, sum < 0
    
    bltz $s0, check_negative
    # a < 0 -> check_negative
    
    # a >= 0:
    bltz $s1, check_negative
    # b < 0 -> check_negative
    
    # a >= 0, b >= 0:
    bgez $s2, check_negative
    # result >= 0 -> check_negative
    
    # a >= 0, b >= 0, result < 0:
    li $v0, 2147483647
    # return INT_MAX, when encountering positive overflow
    
    j sat_exit

    # TODO 2: 负方向溢出 -> $v0 = -2147483648
    #   条件: a<0 且 b<0 且 sum≥0
    #   注意: li 对 -2147483648 会展开成 lui, 不会触发异常

    # ------------------------------------------------------------
    # (你的检查代码写在这里)
    # ------------------------------------------------------------
    
check_negative:
    
    # negative overflow:
    # condition: a < 0, b < 0, sum >= 0
    
    bgez $s0, sat_normal
    # a >= 0 -> sat_normal
    
    # a < 0:
    bgez $s1, sat_normal
    # b >= 0 -> sat_normal
    
    # a < 0, b < 0:
    bltz $s2, sat_normal
    # result < 0 -> sat_normal
    
    # a < 0, b < 0, result >= 0
    li $v0, -2147483648
    # return INT_MIN, when encountering negative overflow
    
    j sat_exit
    
   sat_normal:

    move $v0, $s2             # 正常情况返回 sum

sat_exit:
    lw   $ra, 0($sp)
    lw   $s0, 4($sp)
    lw   $s1, 8($sp)
    lw   $s2, 12($sp)
    addi $sp, $sp, 16
    jr   $ra
