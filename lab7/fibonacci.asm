.data
	prompt: .asciiz "Enter n: "
	result: .asciiz "fib(n) = "
	newline: .asciiz "\n"
	
.text
.globl main

main:

	li $v0, 4
	la $a0, prompt
	syscall
	# print prompt
	
	li $v0, 5
	syscall
	# read integer n
	
	move $a0, $v0
	# pass n to fib(n)
	
	jal fib
	# call recursive function
	
	move $t0, $v0
	# save returned result
	
	li $v0, 4
	la $a0, result
	syscall
	# print result message
	
	li $v0, 1
	move $a0, $t0
	syscall
	# print fibonacci result
	
	li $v0, 10
	syscall
	# exit program
	
	
	
# input:
# $a0 = n

# output:
# $v0 = fib(n)

# formula:
# fib(0) = 0
# fib(1) = 1
# fib(n) = fib(n - 1) + fib(n - 2)

fib:

	# ======= CREATE STACK FRAME =======
	
	addi $sp, $sp, -12
	sw $ra, 0($sp)
	sw $s0, 4($sp)
	sw $s1, 8($sp)
	# allocate 12 bytes:
	# 0 -> saved $ra
	# 4 -> saved $s0
	# 8 -> saved $s1
	
	
	
	# ======= save current n =======
	
	move $s0, $a0
	# $s0 = n
	
	
	
	# ======= BASE CASE =======
	
	beq $s0, $zero, fib_zero
	# case 1: n == 0
	
	li $t0, 1
	beq $s0, $t0, fib_one
	# case 2: n == 1
	
	
	
	# ======= FIRST RECURSIVE CALL =======
	
	addi $a0, $s0, -1
	# $a0 = n - 1
	
	jal fib
	# after returning:
	# we have: $v0 = fib(n - 1)
	
	move $s1, $v0
	# save fib(n - 1) in $s1
	
	
	
	# ======= SECOND RECURSIVE CALL =======
	
	addi $a0, $s0, -2
	# $a0 = n - 2
	
	jal fib
	# after returning:
	# we have: $v0 = fib(n - 2)
	
	
	
	# ======= COMBINE RESULTS =======
	
	add $v0, $v0, $s1
	# $v0 = fib(n - 2) + fib(n - 1) = fib(n)
	
	j fib_return
	
	
	
# ======= BASE CASE 1 =======

fib_zero:

	li $v0, 0
	j fib_return
	
	
	
# ======= BASE CASE 2 =======

fib_one:

	li $v0, 1
	j fib_return
	
	
	
# ======= FUNCTION RETURN =======

fib_return:

	lw $ra, 0($sp)
	lw $s0, 4($sp)
	lw $s1, 8($sp)
	# restore saved registers
	
	addi $sp, $sp, 12
	# release stack frame
	
	jr $ra
	# return to caller
	