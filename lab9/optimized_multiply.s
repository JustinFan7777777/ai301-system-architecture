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
    
    # extract the least significant bit of LO
    andi $t3, $t1, 1
    # $t3 = LO (element-wise &) 0x00000001
    # $t3 = LO[0].
    
    beq $t3, $zero, skip_add
    # if LO[0] = 0 -> skip the addition
    # if LO[0] = 1 -> add multiplicand to HI
    
    move $t4, $t0
    # save the original HI before addition.
    # this value is needed to detect unsigned carry-out
    
    addu $t0, $t0, $a0
    # HI = HI + multiplicand
    # addu performs 32-bit addition without overflow exception,
    # but any carry beyond bit 31 is discarded from HI.
    # therefore, we must detect it separately.
    
    # detect carry-out
    sltu $t5, $t0, $t4
    # sltu = set on less than unsigned.
    # if new HI < original HI:
    # an unsigned carry-out occurred,
    # then we set carry to 1.
    # otherwise, no carry-out occurred -> set carry = 0.

    # TODO 2: 把 (carry : HI : LO) 整体逻辑右移 1 位
    #         提示: HI 的最低位要去 LO 的最高位; srl 而不是 sra
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    
skip_add:

    # extract HI[0]
    andi $t3, $t0, 1
    # extract the least significant bit of HI.
    # $t3 will become the MSB of LO.
    
    sll $t3, $t3, 31
    # shift HI[0] left by 31 positions.
    # The extracted bit is now positioned at LO[31].
    
    srl $t1, $t1, 1
    # shift LO right by one bit: LO = LO >> 1
    # since we shift right logically, now a zero is inserted into LO[31]
    
    or $t1, $t1, $t3
    # combine shifted LO with the extracted HI bit.
    # now LO[31] = Old HI[0], LO[30 ~ 0] = Old LO[31 ~ 1]
    
    srl $t0, $t0, 1
    # shift HI right by one bit, logically: HI = HI >> 1
    # a new zero is inserted into HI[31]
    
    sll $t3, $t5, 31
    # move carry bit to bit position 31.
    # if carry = 1 -> $t3 = 0x1000_0000_0000_0000_0000_0000_0000_0000 = $t3 = 0x8000_0000
    # if carry = 0 -> $t3 = 0x0000_0000
    
    or $t0, $t0, $t3
    # insert carry into HI[31]
    # this is exactly the same trick as we did before.
    # now New HI[31] = Old Carry
    # New HI[30 ~ 0] = Old HI[31 ~ 1]
    
    li $t5, 0
    # clear carry after the right shift.

    addi $t2,$t2,-1
    bne  $t2,$zero,ms_loop

    # TODO 3: 把 (LO, HI) 放进 ($v0, $v1)
    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    
    move $v0, $t1
    # return LO (lower 32 bits)
    
    move $v1, $t0
    # return HI (upper 32 bits)
    
    jr   $ra
