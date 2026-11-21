# bonus_fp16.s -- Lab 10 Bonus (框架): FP16 (半精度) 解码器
#
# IEEE 754 半精度: 1 sign + 5 exp (bias 15) + 10 frac
#   值 = (-1)^s × (1.frac) × 2^(exp-15)
#   特殊值: exp=0   frac=0   -> ±0
#           exp=0   frac!=0  -> denormal
#           exp=31  frac=0   -> ±Infinity
#           exp=31  frac!=0  -> NaN
#
# normal 时把它转成单精度再打印:
#   单精度 = sign<<31 | (exp+112)<<23 | frac<<13
#   (bias 从 15 换到 127: +112; 尾数从 10 位左移到 23 位: <<13)
#   然后 mtc1 + syscall 2 打印十进制
#
# 需要补全的位置以 # TODO 标出 (共 4 处)
# 自测: 0x3C00 -> 1.0 ; 0xBA00 -> -0.75 ; 0x7C00 -> +Inf ; 0x7E00 -> NaN
#
# 参考答案: bonus_fp16_complete.s

.data
prompt:  .asciiz "Enter a 16-bit half hex: "
halfMsg: .asciiz "half         = 0x"
signMsg: .asciiz "sign         = "
expMsg:  .asciiz "exp field    = "
uexpMsg: .asciiz "unbiased exp = "
fracMsg: .asciiz "frac field   = 0x"
valMsg:  .asciiz "value        = "
zeroMsg: .asciiz "zero\n"
infMsg:  .asciiz "+/- Infinity\n"
nanMsg:  .asciiz "NaN\n"
denMsg:  .asciiz "denormal (subnormal)\n"
newline: .asciiz "\n"

.text
.globl main

main:
    li   $v0, 4
    la   $a0, prompt
    syscall
    li   $v0, 5
    syscall
    andi $s0, $v0, 0xFFFF    # 只保留低 16 位

    li   $v0, 4
    la   $a0, halfMsg
    syscall
    li   $v0, 34
    move $a0, $s0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    # TODO 1: 提取 sign (srl 15) 并打印

    # ------------------------------------------------------------
    
    srl $s3, $s0, 15
    # move bit 15 to bit 0.
    # $s3 = sign (0 for positive, 1 for negative)
    
    li $v0, 4
    la $a0, signMsg
    syscall
    # print the signMsg
    
    li $v0, 1
    move $a0, $s3
    syscall
    # print sign as an integer
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    # TODO 2: 提取 exp 域 (srl 10 + andi 0x1F), 保存到 $s1 备用,
    #         打印 exp 域和无偏指数 (exp - 15)

    # ------------------------------------------------------------
    
    srl $t0, $s0, 10
    # shift bits 14-10 to the lowest 5 positions
    
    andi $s1, $t0, 0x1F
    # 0x1F = 0000....0001_1111
    # keep only the lowest 5 bits
    # $s1 = FP16 exponent field (0-31)
    
    li $v0, 4
    la $a0, expMsg
    syscall
    # print the expMsg
    
    li $v0, 1
    move $a0, $s1
    syscall
    # print the exponent
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    addiu $t1, $s1, -15
    # subtract the FP16 exponent bias (15)
    # for normal numbers, actual exponent = biased exponent - 15 (bias)
    
    li $v0, 4
    la $a0, uexpMsg
    syscall
    # print the uexpMsg
    
    li $v0, 1
    move $a0, $t1
    syscall
    # print the unbiased exponent as an integer
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    # TODO 3: 提取 frac 域 (andi 0x3FF), 保存到 $s2 备用并打印

    # ------------------------------------------------------------
    
    andi $s2, $s0, 0x3FF
    # 0x3FF = 0000...0011_1111_1111,
    # which is 10 1s in total
    # keep the lowest 10 bits and discard sign / exponent
    # $s2 = FP16 fraction field
    
    li $v0, 4
    la $a0, fracMsg
    syscall
    # print the fracMsg
    
    li $v0, 34
    move $a0, $s2
    syscall
    # print the fraction field in hexadecimal.
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    # TODO 4: 分类 (用 $s1=exp, $s2=frac):
    #   exp=0 frac=0 -> zero ; exp=0 frac!=0 -> denormal
    #   exp=31 frac=0 -> infinity ; exp=31 frac!=0 -> NaN
    #   其余 normal: 拼单精度 sign<<31 | (exp+112)<<23 | frac<<13,
    #                mtc1 + syscall 2 打印数值

    # ------------------------------------------------------------
    
    beq $s1, $zero, check_zero
    # if exp = 0 -> the number is zero or subnormal
    
    li $t0, 31
    beq $s1, $t0, check_special
    # if exp = 31, the number is infinity or NaN
    
    j print_normal
    # otherwise the number is normal
    
check_zero:
    
    beq $s2, $zero, print_zero
    # exp = 0, frac = 0 -> Zero
    
    j print_denormal
    # exp = 0, frac != 0 -> Subnormal
    
check_special:
    
    beq $s2, $zero, print_infinity
    # exp = 31, frac = 0 -> infinity
    
    j print_nan
    # exp = 31, frac != 0 -> NaN.
    
print_zero:
    
    li $v0, 4
    la $a0, zeroMsg
    syscall
    j exit
    
print_denormal:
    
    li $v0, 4
    la $a0, denMsg
    syscall
    j exit
    
print_infinity:
    
    li $v0, 4
    la $a0, infMsg
    syscall
    j exit
    
print_nan:
    
    li $v0, 4
    la $a0, nanMsg
    syscall
    j exit
    
print_normal:

    # convert FP16 -> FP32
    # FP16: 1 sign + 5 exponent + 10 fraction
    # FP32: 1 sign + 8 exponent + 23 fraction
    
    sll $t0, $s3, 31
    # move the FP16 sign bit to FP32 bit 31
    
    addiu $t1, $s1, 112
    # convert FP16 biased exponent to FP32 biased exponent
    # FP16 bias = 15, FP32 bias = 127,
    # difference = 127 - 15 = 112.
    
    sll $t1, $t1, 23
    # move the converted exponent to FP32 bits 30-23
    
    sll $t2, $s2, 13
    # FP16 has 10 fraction bits, while FP32 has 23
    # shift left by the difference = 23 - 10 = 13 bits.
    
    or $t3, $t0, $t1
    # combine the sign and exponent fields using bitwise OR
    
    or $t3, $t3, $t2
    # combine all sign, exponent and fraction
    # $t3 now contains the complete IEEE-754 FP32 bit pattern.
    
    mtc1 $t3, $f12
    # mtc1 = move to coprocessor 1
    # copy the constructed FP32 bit pattern into $f12.
    # no numerical conversion is needed,
    # because the bits already represent a valid IEEE-754 single-precision float.
    
    li $v0, 4
    la $a0, valMsg
    syscall
    # print the valMsg
    
    li $v0, 2
    syscall
    # syscall 2 prints the float stored in $f12.
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
exit:
    
    # ------------------------------------------------------------

    li   $v0, 10
    syscall
