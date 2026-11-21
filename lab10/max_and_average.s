# lab_task_maxavg.s -- Lab 10 Task 2 (必做): 浮点数组求最大值与平均值
#
# 给定 .float 数组, 遍历求:
#   max = 最大元素 (用 c.lt.s + bc1t 比较)
#   avg = 平均值  (add.s 累加, div.s 除以元素个数)
#
# 关键指令:
#   lwc1 $f, 0($t)   从内存加载一个 float 到浮点寄存器
#   c.lt.s $fA, $fB  若 A < B 置条件位, 用 bc1t / bc1f 跳转
#   add.s / div.s    浮点加减除
#   syscall 2        从 $f12 打印 float
#
# 需要补全的位置以 # TODO 标出 (共 3 处)
# 自测: 数组 {3.5, -1.2, 7.8, 2.0, 4.4} -> max = 7.8, avg = 3.3

.data
arr:   .float 3.5, -1.2, 7.8, 2.0, 4.4
n:     .word  5
maxMsg: .asciiz "max = "
avgMsg: .asciiz "avg = "
newline: .asciiz "\n"

.text
.globl main

main:
    la   $t0, arr
    lw   $t2, n               # t2 = 元素个数
    lwc1 $f2, 0($t0)          # max = arr[0]
    mtc1 $zero, $f4             # sum = 0.0
    li   $t3, 0               # i = 0

loop:
    bge  $t3, $t2, done
    sll  $t4, $t3, 2          # offset = i * 4
    addu $t4, $t0, $t4        # &arr[i]
    lwc1 $f6, 0($t4)          # arr[i]

    # TODO 1: 更新 max
    #   若 max < arr[i], 则 max = arr[i]

    # ------------------------------------------------------------
    
    c.lt.s $f2, $f6
    # compute max with arr[i]
    # set the FP condition flag if max < arr[i]
    # c.lt.s = compare less than (single precision)
    # compare $f2 (max) with $f6 (arr[i])
    # set the FPU condition flag to TRUE if max < arr[i]
    # unlike slt, the result is not stored in an integer register.
    
    bc1t update_max
    # bc1t = branch on Coprocessor 1 True.
    # jump to update_max if the FPU condition flag is TRUE.
    
    j skip_update
    # otherwise, keep the current maximum unchanged.
    
update_max:
    mov.s $f2, $f6
    # mov.s = move single precision
    # update max = arr[i].
    
skip_update:
    
    # ------------------------------------------------------------

    # TODO 2: 累加 sum += arr[i]  (add.s)

    # ------------------------------------------------------------
    
    add.s $f4, $f4, $f6
    # add.s = add single precision.
    # $f4 = $f4 + $f6, equivalent to sum += arr[i]
    
    addi $t3, $t3, 1
    # i++
    
    j loop
    # continue to the next element
    
    # ------------------------------------------------------------

done:
    # TODO 3: 求平均 avg = sum / n

    # ------------------------------------------------------------
    
    mtc1 $t2, $f8
    # mtc1 = move to coprocessor 1.
    # copy the raw 32-bit integer pattern from $t2 to $f8
    
    cvt.s.w $f8, $f8
    # cvt.s.w = convert word to single precision.
    # convert the integer value in $f8 into a float.
    # example: integer 5 -> floating-point 5.0
    
    div.s $f10, $f4, $f8
    # div.s = divide single precision
    # $f10 = sum / n = 16.5 / 5.0 = 3.3
    
    li $v0, 4
    la $a0, maxMsg
    syscall
    
    mov.s $f12, $f2
    # syscall 2 expects the floating-point argument in $f12.
    
    li $v0, 2
    syscall
    # print max
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    li $v0, 4
    la $a0, avgMsg
    syscall
    
    mov.s $f12, $f10
    # $f12 = calculated average
    
    li $v0, 2
    syscall
    # print avg
    
    li $v0, 4
    la $a0, newline
    syscall
    # print a newline
    
    # ------------------------------------------------------------

    li   $v0, 10
    syscall
