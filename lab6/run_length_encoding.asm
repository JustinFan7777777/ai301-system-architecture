# purpose:
# compress consecutive identical characters

# example:
# input: aaabbc
# output: a3b2c1

# input:
# $a0 = address of the input string
# $a1 = address of the output buffer

# registers:
# $t0 = input pointer
# $t1 = output pointer
# $t2 = current character
# $t3 = next character
# $t4 = repetition counter
# $t5 = ASCII count character

.data

input: .asciiz "aaabbc"

output: .space 100

msgInput: .asciiz "Input: "
msgOutput: .asciiz "\nOutput: "
newline: .asciiz "\n"

.text
.globl main

main:
	
	li $v0, 4
	la $a0, msgInput
	syscall
	li $v0, 4
	la $a0, input
	syscall
	# print the original input string
	
	la $a0, input
	la $a1, output
	# prepare function arguments
	
	jal runLengthEncode
	# call the RLE encoder
	
	li $v0, 4
	la $a0, msgOutput
	syscall
	li $v0, 4
	la $a0, output
	syscall
	# print the encoded string
	
	li $v0, 4
	la $a0, newline
	syscall
	# print newline
	
	li $v0, 10
	syscall
	# exit program
	


runLengthEncode:

	move $t0, $a0
	move $t1, $a1
	# initialize input and output pointers
	
rleLoop:

	lbu $t2, 0($t0)
	# load the current character
	
	beq $t2, $zero, rleDone
	# if current character is NUL,
	# it means that the pointer comes to an end,
	# all groups have been processed, loop done
	
	li $t4, 1
	# initialize repetition counter to 1,
	# which is the least number,
	# as one character at least appear once,
	# so it cannot be 0
	
countLoop:

	addi $t0, $t0, 1
	# move the input character to the next character
	
	lbu $t3, 0($t0)
	# load the next character
	
	bne $t3, $t2, writeRun
	# if the next character is different,
	# the inner loop has ended.
	
	addi $t4, $t4, 1
	# the next character matches the current one,
	# so increment the repetition counter
	
	j countLoop
	# continue counting the same character (inner loop)
	
writeRun:

	# after finishing the inner loop,
	# we have known the current character in input string,
	# together with its repetition time
	# so that we can enter the write stage in output string
	
	sb $t2, 0($t1)
	# store the current character in the output buffer
	
	addi $t1, $t1, 1
	# move the output pointer forward by one byte
	# it's normally like a 'StringBuilder' in Java programming,
	# we do not declare its length at the beginning,
	# instead, you increment the length one by one,
	# and determine the final length only at the end.
	
	addi $t5, $t4, 48
	# we regard the counter number as a character,
	# but not an integer, so we will:
	# convert the integer count to an ASCII digit
	# ASCII '0' = 48
	# so if $t4 is the counter number from 0 - 9
	# then $t5 is the corresponding ASCII number of the counter
	
	sb $t5, 0($t1)
	# store the ASCII digit in the output buffer
	
	addi $t1, $t1, 1
	# again move the output pointer forward
	
	j rleLoop
	# this write term done,
	# continue the outer loop
	
rleDone:

	sb $zero, 0($t1)
	# write a NUL terminator at the end of the output
	# MIPS syscall 4 expects a NUL-terminated string
	
	jr $ra
	# return back to the caller.
	
	
	
	