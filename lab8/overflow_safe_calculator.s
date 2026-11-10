# lab_task_calc.s -- Lab 08 Task 1 (必做): 溢出安全计算器
#
# 任务: 读入运算符 (+ / -) 和两个操作数 a, b, 用 addu/subu 计算结果,
#       再按讲义 Lecture 4 第 12 页的四种规则检查溢出:
#
#         A + B:  A≥0 且 B≥0 且 结果<0  -> 溢出
#         A + B:  A<0 且 B<0 且 结果≥0  -> 溢出
#         A - B:  A≥0 且 B<0 且 结果<0  -> 溢出
#         A - B:  A<0 且 B≥0 且 结果≥0  -> 溢出
#
# 溢出则打印提示; 否则打印 Result = ...
# 提示: 计算必须用 addu/subu -- 用 add/sub 程序会在检查前就崩溃
#
# 需要补全的位置以 # TODO 标出 (共 2 处: 加法检查 + 减法检查)

.data
promptOp: .asciiz "Enter operator (+ or -): "
promptA:  .asciiz "Enter a: "
promptB:  .asciiz "Enter b: "
result:   .asciiz "Result = "
ovfMsg:   .asciiz "Overflow! Result cannot be represented in 32 bits.\n"
badOp:    .asciiz "Unknown operator. Only + and - are supported.\n"
newline:  .asciiz "\n"

.text
.globl main

main:
    # ---- 读入运算符 (syscall 12 读一个字符) ----
    li   $v0, 4
    la   $a0, promptOp
    syscall
    li   $v0, 12
    syscall
    move $t9, $v0             # t9 = 运算符字符
    li   $v0, 12              # 再读一次, 吞掉换行符
    syscall

    # ---- 读入 a, b ----
    li   $v0, 4
    la   $a0, promptA
    syscall
    li   $v0, 5
    syscall
    move $s0, $v0             # s0 = a
    li   $v0, 4
    la   $a0, promptB
    syscall
    li   $v0, 5
    syscall
    move $s1, $v0             # s1 = b

    # ---- 按运算符分派 ----
    li   $t0, 43              # '+'
    beq  $t9, $t0, do_add
    li   $t0, 45              # '-'
    beq  $t9, $t0, do_sub
    li   $v0, 4
    la   $a0, badOp
    syscall
    li   $v0, 10
    syscall

do_add:
    addu $s2, $s0, $s1        # 计算和 (绝不触发异常)

    # TODO 1: 加法溢出检查 (对照上面注释里的前两条规则)
    #   思路: 先判断 a 的符号, 再判断 b 的符号, 最后看结果符号
    #         bltz / bgez 是你需要的指令
    #   溢出 -> j ovf_label ; 安全 -> j print_result

    # ------------------------------------------------------------
    # (你的检查代码写在这里)
    # ------------------------------------------------------------
    
    # addition overflow detection
    # case 1: a >= 0, b >= 0, result < 0
    # case 2: a < 0, b < 0, result >= 0
    
    # a < 0 -> add_negative
    bltz $s0, add_negative
    
    # a >=0:
    bltz $s1, print_result # b < 0 -> no overflow for sure
    
    # a >= 0, b >= 0:
    bltz $s2, ovf_label  # result < 0 -> overflow occurs
    
    # a >= 0, b >= 0, result >= 0 -> no overflow
    j print_result
    
add_negative:
	
    # a < 0:
    bgez $s1, print_result # b >= 0 -> no overflow for sure
    
    # a < 0. b < 0:
    bgez $s2, ovf_label # rsult >= 0 -> overflow detected
    
    # a < 0, b < 0, result < 0 -> no overflow
    j print_result

do_sub:
    subu $s2, $s0, $s1        # 计算差 (绝不触发异常)

    # TODO 2: 减法溢出检查 (对照上面注释里的后两条规则)
    #   注意: 减法的危险组合是"一正一负" (加法是"同号")
    #   溢出 -> j ovf_label ; 安全 -> j print_result

    # ------------------------------------------------------------
    # (你的检查代码写在这里)
    # ------------------------------------------------------------
    
    # subtraction overflow detection
    # case 1: a >= 0, b < 0, result < 0
    # case 2: a < 0, b >= 0, result >= 0
    
    bltz $s0, sub_negative
    # a < 0 -> sub_negative
    
    # a >= 0:
    bgez $s1, print_result
    # b >= 0 -> no overflow for sure
    
    # a >= 0, b < 0:
    bltz $s2, ovf_label
    # result < 0 -> overflow occurs
    
    # a >= 0, b < 0, result >= 0 -> no overflow
    j print_result
    
sub_negative:

    # a < 0:
    bltz $s1, print_result
    # b < 0 -> no overflow for sure
    
    # a < 0, b >= 0:
    bgez $s2, ovf_label
    # result >= 0 -> overflow occurs
    
    # a < 0, b >= 0, result < 0 -> no overflow
    j print_result

print_result:
    li   $v0, 4
    la   $a0, result
    syscall
    li   $v0, 1
    move $a0, $s2
    syscall
    li   $v0, 4
    la   $a0, newline
    syscall
    li   $v0, 10
    syscall

ovf_label:
    li   $v0, 4
    la   $a0, ovfMsg
    syscall
    li   $v0, 10
    syscall
