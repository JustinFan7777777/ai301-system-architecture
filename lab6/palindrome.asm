# purpose:
# determine whether a string is a palindrome

# input:
# $a0 = address of a NUL-terminated string

# output:
# $v0 = 1 if palindrome
# $v0 = 0 otherwise

# algorithm:
# 1. find the end of the string
# 2. compare characters from both ends
# 3. move pointers toward the center
# 4. stop when pointers meet or cross

.data

input: .asciiz "racecar"

msgYes: .asciiz "Palindrome!\n"
msgNo: .asciiz "Not a palindrome!\n"

.text
.globl main

main:

	la $a0, input
	# load the starting address of the input string
	
	jal isPalindrome
	# all the palindrome checker
	
	beq $v0, $zero, printNo
	# $v0 = 0 -> not a palindrome -> print No
	
	li $v0, 4
	la $a0, msgYes
	syscall
	# print yes message
	
	j exit
	
printNo:

	li $v0, 4
	la $a0, msgNo
	syscall
	# print No message
	
exit:

	li $v0, 10
	syscall
	# terminate the program
	


# registers:
# $t0 = left pointer
# $t1 = right pointer
# $t2 = character at left pointer
# $t3 = character at right pointer

isPalindrome:

	# initialize two pointers
	move $t0, $a0
	move $t1, $a0
	
# find the end of the string
findEnd:

	lbu $t2, 0($t1)
	# one character in string occupies one byte, not one word
	# so we use load byte instead of load word
	# lbu loads an 8-bit value and zero-extends it to 32 bits
	
	beq $t2, $zero, endFound
	# if the current character is NUL, ASCII = 0
	# it means we have reached the end of the string
	
	addi $t1, $t1, 1
	# move the right pointer forward by one byte
	
	j findEnd
	# continue looping to find the NUL terminator
	
endFound:

	addi $t1, $t1, -1
	# since when loop terminates,
	# $t1 currently points to the NUL.
	# so we need to move backward by one byte,
	# so that $t1 points to the last actual character of the string
	
compareLoop:

	sltu $t4, $t0, $t1
	# if left >= right, all required pairs have matched.
	# so after sltu performs an unsigned comparison:
	# $t4 = 1, if $t0 < $t1
	# $t4 = 0, otherwise
	
	beq $t4, $zero, palindromeYes
	# $t4 = 0 -> left >= right -> palindrome confirmed.
	
	lbu $t2, 0($t0)
	# load the character at the left pointer
	
	lbu $t3, 0($t1)
	# load the character at the right pointer
	
	bne $t2, $t3, palindromeNo
	# if the two characters are different,
	# the string cannot be a palindrome.
	
	addi $t0, $t0, 1
	# move the left pointer one byte forward
	
	addi $t1, $t1, -1
	# move the rightpointer one byte backward
	
	j compareLoop
	# continue looping to compare the next pair
	
palindromeYes:

	li $v0, 1
	jr $ra
	# return $v0 = 1
	
palindromeNo:

	li $v0, 0
	jr $ra
	# return $v0 = 0
	