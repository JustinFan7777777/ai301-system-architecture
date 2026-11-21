# lab_task_decode.s -- Lab 10 Task 1 (必做): 浮点解码器
#
# 读入一个 float (如 -0.75), 用 mfc1 拿到它的 32 位位模式, 解码并分类:
#   sign = bit 31
#   exp  = bits 30..23  (偏置 127, 真实指数 = exp - 127)
#   frac = bits 22..0   (隐含前导 1: 值 = (-1)^s × 1.frac × 2^(exp-127))
#
# 分类 (讲义 Lecture 4 第 29 页特殊值表):
#   exp=0    frac=0    -> ±0
#   exp=255  frac=0    -> ±Infinity
#   exp=255  frac!=0   -> NaN
#   exp=0    frac!=0   -> denormal (非规格化, 无隐含前导 1)
#   其余               -> normal, 打印还原的十进制值 (mtc1 + syscall 2)
#
# 需要补全的位置以 # TODO 标出 (共 4 处)
# 自测: 输入 -0.75 -> word 0xbf400000 ; 输入 0.0 -> zero
#   (想测 Infinity/NaN: 把读入换成 li $s0, 0x7F800000 / 0x7FC00000)
#
# 提示: 拆 frac (23 位) 用 "sll 9 再 srl 9"; exp 域 (8 位) 用 "srl 23 再 andi 0xFF"

.data
prompt:  .asciiz "Enter a float: "
wordMsg: .asciiz "word         = 0x"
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
    # ---- 读入 float, 用 mfc1 取出它的位模式 ----
    li   $v0, 4
    la   $a0, prompt
    syscall
    li   $v0, 6               # 读 float -> $f0
    syscall
    mfc1 $s0, $f0             # 位模式 -> $s0 (同一个 32 位, 换个读法)

    # ---- 打印原始 word ----
    li   $v0, 4
    la   $a0, wordMsg
    syscall
    li   $v0, 34
    move $a0, $s0
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall

    # TODO 1: 提取 sign (srl 31) 并打印

    # ------------------------------------------------------------
    
    srl $t0, $s0, 31
    # move bit 31 to bit 0 (LSB)
    
    li $v0, 4
    la $a0, signMsg
    syscall
    # print sign label
    
    li $v0, 1
    move $a0, $t0
    syscall
    # print sign as an integer
    
    li $v0, 4
    la $a0, newline
    syscall
    # print newline
    
    # ------------------------------------------------------------

    # TODO 2: 提取 exp 域 (srl 23 + andi 0xFF), 保存到 $s1 备用,
    #         打印 exp 域和无偏指数 (exp - 127)

    # ------------------------------------------------------------
    
    srl $t0, $s0, 23
    # shift exponent bits to the lowest 8 bits
    # that is, discard all fraction part.
    
    andi $s1, $t0, 0xFF
    # 0xFF = 0000....0000_1111_1111
    # after this operation, only the lowest 8 bits are preserved,
    # with others all forced to be zero.
    
    li $v0, 4
    la $a0, expMsg
    syscall
    # print exponent field label
    
    li $v0, 1
    move $a0, $s1
    syscall
    # print exponent field
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    addiu $t1, $s1, -127
    # calculate unbiased exponent:
    # unbiased exponent = biased exponent - 127 (bias)
    
    li $v0, 4
    la $a0, uexpMsg
    syscall
    # print unbiased exponent label
    
    li $v0, 1
    move $a0, $t1
    syscall
    # print unbiased exponent
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    # TODO 3: 提取 frac 域 (sll 9 + srl 9), 保存到 $s2 备用并打印

    # ------------------------------------------------------------
    
    sll $t0, $s0, 9
    # remove the upper 9 bits (sign + exponent)
    
    srl $s2, $t0, 9
    # restore the traction to its original bit positions
    
    li $v0, 4
    la $a0, fracMsg
    syscall
    # print fraction field label
    
    li $v0, 34
    move $a0, $s2
    syscall
    # print fraction field in hexadecimal
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    # TODO 4: 按特殊值表分类 (用 $s1=exp, $s2=frac 判断):
    #   exp=0 且 frac=0  -> zero
    #   exp=0 且 frac!=0 -> denormal
    #   exp=255 且 frac=0  -> infinity
    #   exp=255 且 frac!=0 -> NaN
    #   其余 -> normal: mtc1 $s0, $f0 ; mov.s $f12, $f0 ; syscall 2 打印数值

    # ------------------------------------------------------------
    
    beq $s1, $zero, check_zero
    # check whether exponent is zero
    
    li $t0, 255
    beq $s1, $t0, check_special
    # check whether exponent is 255
    
    j print_normal
    # otherwise (both above beq are not satisfied), the number is normal
    
check_zero:

    beq $s2, $zero, print_zero
    # exp = 0, frac = 0 -> Zero
    
    j print_denormal
    # exp = 0, frac != 0 -> subnormal
    
check_special:
    
    beq $s2, $zero, print_infinity
    # exp = 255, frac = 0 -> Infinity
    
    j print_nan
    # exp = 255, frac != 0 -> NaN (not a number)
    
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
    
    li $v0, 4
    la $a0, valMsg
    syscall
    # print value label
    
    mtc1 $s0, $f0
    # transfer the original bit back to FPU
    
    mov.s $f12, $f0
    # move the floating-point value to $f12
    
    li $v0, 2
    syscall
    # print single-precision floating-point number
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------
    
exit:

    li   $v0, 10
    syscall
