# lab_task_shiftmul.s -- Lab 09 Task 2 (必做): 优化版软件乘法, 返回 64 位积 (框架)
#
# 任务: 实现 mulSoft2(a, b), 把讲义 p10 的框图 (Lecture 4 p18 优化乘法器)
#       用两个 32 位寄存器重算 32x32 -> 64 位
#   接口: a0 = multiplicand, a1 = multiplier (按无符号解释)
#         -> v0 = LO (积低 32 位), v1 = HI (积高 32 位)
#
# 硬件思路 (讲义 p10 / Lecture 4 p18):
#   Version 1 要 64 位加法器 + 三个寄存器; 优化版让"不断长大的积"与
#   "不断缩小的乘数"合用一块 64 位寄存器 [ HI : LO ], 于是每轮
#   只需对 HI 做一次 32 位加法。
#   注意: 省下的只是【加法器的位宽】, 不是【存储的位宽】--
#         寄存器仍是 64 位, 还要额外 1 位 carry, 乘积始终是 64 位。
#   LO 初始放乘数, 32 轮后 [HI:LO] 就是完整乘积。
#
# 注意:
#   1) 32 位加法可能产生第 33 位进位, 它必须参与右移
#   2) 右移是 64(+1) 位整体逻辑右移: HI 的最低位要进入 LO 的最高位
#   3) 全程用 srl (逻辑右移), 不能用 sra
#
# 只允许使用 li / move / andi / ori / or / addu / sltu /
#            sll / srl / beq / bne / addi   (禁止 mult / mul / div)
# driver 会把 (LO, HI) 与硬件 multu 的 mflo / mfhi 逐项对照
# 自测: 1234 x 5       -> HI = 0, LO = 6170
#       65536 x 65536  -> HI = 1, LO = 0
#       -1 x 2         -> HI = 1, LO = 4294967294
#   (driver 用 syscall 5 读有符号整数: 输入 -1 即位模式 0xFFFFFFFF;
#    不要键入 4294967295, 超出 int 范围 MARS 会报错)
# 需要补全的位置以 # TODO 标出 (共 3 处)

.data
pA:   .asciiz "Enter a: "
pB:   .asciiz "Enter b: "
swM:  .asciiz "software: HI = "
sepM: .asciiz ", LO = "
hwM:  .asciiz "hardware: HI = "
okM:  .asciiz "  OK\n"
badM: .asciiz "  MISMATCH!\n"
nl:   .asciiz "\n"

.text
.globl main

main:
    li   $v0,4
    la   $a0,pA
    syscall
    li   $v0,5
    syscall
    move $s0,$v0             # a = multiplicand

    li   $v0,4
    la   $a0,pB
    syscall
    li   $v0,5
    syscall
    move $s1,$v0             # b = multiplier

    move $a0,$s0
    move $a1,$s1
    jal  mulSoft2            # v0 = LO, v1 = HI
    move $s2,$v0             # LO (software)
    move $s3,$v1             # HI (software)

    multu $s0,$s1            # hardware: HI:LO = a x b
    mfhi  $s4                # HI (hardware)
    mflo  $s5                # LO (hardware)

    li   $v0,4
    la   $a0,swM
    syscall
    li   $v0,36              # unsigned decimal
    move $a0,$s3
    syscall
    li   $v0,4
    la   $a0,sepM
    syscall
    li   $v0,36
    move $a0,$s2
    syscall
    li   $v0,4
    la   $a0,nl
    syscall

    li   $v0,4
    la   $a0,hwM
    syscall
    li   $v0,36
    move $a0,$s4
    syscall
    li   $v0,4
    la   $a0,sepM
    syscall
    li   $v0,36
    move $a0,$s5
    syscall

    bne  $s2,$s5,mismatch
    bne  $s3,$s4,mismatch
    li   $v0,4
    la   $a0,okM
    syscall
    j    done
mismatch:
    li   $v0,4
    la   $a0,badM
    syscall
done:
    li   $v0,10
    syscall

# mulSoft2(a0 = multiplicand, a1 = multiplier) -> v0 = LO, v1 = HI
# 只用 $t 寄存器与 $v0/$v1, 不调用其它过程, 无需栈帧
mulSoft2:
    li   $t0,0               # HI = 0  (product high half)
    move $t1,$a1             # LO = multiplier
    li   $t5,0               # carry out of the 32-bit adder
    li   $t2,32              # 32 rounds
ms_loop:
    # TODO 1: 若 LO 的最低位为 1, 把被乘数加到 HI 上,
    #         并把这次 32 位加法的进位记到 $t5
    #         (为 0 时跳过加法, 跳转标签自己安排)
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------

    # TODO 2: 把 (carry : HI : LO) 整体逻辑右移 1 位
    #         提示: HI 的最低位要去 LO 的最高位; srl 而不是 sra
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------

    addi $t2,$t2,-1
    bne  $t2,$zero,ms_loop

    # TODO 3: 把 (LO, HI) 放进 ($v0, $v1)
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    jr   $ra
