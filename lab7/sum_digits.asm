.data
	prompt: .asciiz "Enter n: "
	result_msg: .asciiz "Sum of digits = "
	
.text
.globl main

main:

	li $v0, 4
	la $a0, prompt
	syscall
	# print the input prompt
	
	li $v0, 5
	syscall
	# read an integer from the user
	
	move $a0, $v0
	# $a0 = integer n
	
	jal sumDigits
	# call recursive function
	
	move $t0, $v0
	# save the result
	
	li $v0, 4
	la $a0, result_msg
	syscall
	# print result message
	
	li $v0, 1
	move $a0, $t0
	syscall
	# print the result
	
	li $v0, 10
	syscall
	# terminate the program
	


# input:
# $a0 = n

# output:
# $v0 = sum of digits of n

# stack frame (12 bytes):
# 0($sp) = saved $ra
# 4($sp) = saved n
# 8($sp) = saved last digit

sumDigits:

	# ======= ALLOCATE STACK FRAME =======

	addi $sp, $sp, -12
	# allocate 12 bytes on stack
	
	sw $ra, 0($sp)
	# save return address
	
	sw $a0, 4($sp)
	# save original n
	
	
	
	# ======= CHECK BASE CASE =======
	
	li $t0, 10
	blt $a0, $t0, base_case
	
	
	
	# ======= CALCULATE QUOTIENT AND REMINDER =======
	
	div $a0, $t0
	# dive n by 10
	
	mflo $t1
	# $t1 = n / 10
	
	mfhi $t2
	# $t2 = n % 10
	
	
	
	# ======= SAVE THE LAST DIGIT =======
	
	sw $t2, 8($sp)
	# save last digit on stack
	
	
	
	# ======= MOVE $a0, $t1 =======
	
	move $a0, $t1
	# set argument = quotient
	
	jal sumDigits
	# recursive function call
	
	
	
	# ======= RESTORE LAST DIGIT =======
	
	lw $t2, 8($sp)
	# restore saved last digit
	
	add $v0, $v0, $t2
	# add last digit to recursive result
	
	j function_end
	


# ======= BASE CASE =======

base_case:

	move $v0, $a0
	# for base case, sum of all digits equals to n itself
	# this is why we directly move $a0 to $v0
	# return value = n, if n < 10
	
function_end:

	lw $a0, 4($sp)
	# restore original n
	
	lw $ra, 0($sp)
	# restore return address
	
	addi $sp, $sp, 12
	# release stack frame
	
	jr $ra
	# return to caller
	
	
	
	
