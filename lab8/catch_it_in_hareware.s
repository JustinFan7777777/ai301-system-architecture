# bonus_ktext.s -- Lab 08 Bonus A (框架): 用 .ktext 异常处理器"接住"溢出
#
# 讲义 Lecture 4 第 13 页: 溢出时 CPU 把 PC 存进 EPC,
# 跳到预设的异常处理入口 0x80000180
#
# main 已经写好: 一条 add 触发溢出 -> 进入下面的处理器
# 你需要补全处理器的两处 TODO:
#   TODO 1: 打印异常消息和 EPC 的值
#   TODO 2: 返回 (EPC+4 跳过出错的 add, 再 eret)
#
# 参考答案: bonus_ktext_complete.s
#
# 注意: 不同 MARS 版本对溢出异常的处理可能有差异;
#   若运行行为与预期不同, 先运行 demo1_wrap.s 里注释掉的 add 观察默认行为

.ktext 0x80000180
    # ---- 异常处理器: 只用 $k0/$k1, 不要碰 $at ----
    mfc0 $k0, $14             # EPC = 异常发生时的 PC (协处理器0 寄存器14)

    # TODO 1: 打印 "Overflow exception!" 和 EPC 的值
    #   提示: syscall 4 打印字符串, syscall 34 打印十六进制
    #   注意: $k0 里存着 EPC, 打印过程中别把它覆盖了

    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    
    li $v0, 4
    la $a0, excMsg
    syscall
    # print exception message
    
    li $v0, 34
    move $a0, $k0
    syscall
    # print EPC in hexadecimal
    
    li $v0, 4
    la $a0, newline
    syscall
    # print newline

    # TODO 2: 异常返回
    #   EPC 目前指向出错的 add -- 先 +4 跳过它,
    #   再用 mtc0 写回, 最后 eret 返回

    # ------------------------------------------------------------
    # (你的代码写在这里)
    # ------------------------------------------------------------
    
    addiu $k0, $k0, 4
    mtc0 $k0, $14
    eret
    # skip the faulty instruction and return

.data
excMsg:   .asciiz "Overflow exception! EPC = "
newline:  .asciiz "\n"
afterMsg: .asciiz "Back from the exception (EPC + 4).\n"

.text
.globl main
main:
    li   $t0, 0x7FFFFFFF
    li   $t1, 1
    add  $t2, $t0, $t1        # 触发溢出异常 -> 进入 0x80000180

    li   $v0, 4
    la   $a0, afterMsg
    syscall
    li   $v0, 10
    syscall
