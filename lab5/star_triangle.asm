.data



# ======= DATA SEGMENT =======

prompt: .asciiz "Enter triangle size: "

msgFat: .asciiz "\nFat RAT:\n"
msgHollow: .asciiz "\nHollow RAT:\n"
msgUpside: .asciiz "\nUpside-Down RAT:\n"

star: .asciiz "*"
space: .asciiz " "
newline: .asciiz "\n"



.text
.globl main

main:

	# ======= ASK USER FOR TRIANGLE SIZE =======
	
	li $v0, 4
	la $a0, prompt
	syscall
	
	# read the integer input
	li $v0, 5
	syscall
	
	# store size in saved register
	move $s0, $v0
	
	
	
	# ======= PRINT FAT RAT =======
	
	li $v0, 4
	la $a0, msgFat
	syscall
	
	move $a0, $s0
	jal fatTriangle
	
	
	
	# ======= PRINT HOLLOW RAT =======
	
	li $v0, 4
	la $a0, msgHollow
	syscall
	
	move $a0, $s0
	jal hollowTriangle
	
	
	
	# ======= PRINT UPSIDE-DOWN RAT =======
	
	li $v0, 4
	la $a0, msgUpside
	syscall
	
	move $a0, $s0
	jal upsideDownTriangle
	
	
	
	# ======= EXIT =======
	
	li $v0, 10
	syscall
	
	
	
# ======= FAT TRIANGLE =======

# purpose:
# print a triangle, where each row has (2 * i) stars

# argument:
# $a0 = number of rows

# registers:
# $t0 = row index i
# $t1 = column index j
# $t2 = number of stars in current row

fatTriangle:

	move $t3, $a0
	# save triangle size
	
	li $t0, 1
	# row index starts from 1
	
fatOuterLoop:

	bgt $t0, $t3, fatEnd
	# stop when row index i > n
	
	sll $t2, $t0, 1
	# number of stars in this row = 2 * i
	
	li $t1, 1
	# initialize column counter (for inner loop)
	
fatInnerLoop:

	bgt $t1, $t2, fatNewline
	# end inner loop when j > 2 * i
	
	li $v0, 4
	la $a0, star
	syscall
	# print one "*"
	
	addi $t1, $t1, 1
	# j++
	
	j fatInnerLoop
	# continue inner loop
	
fatNewline:

	li $v0, 4
	la $a0, newline
	syscall
	# after finishing current inner loop,
	# print a new line
	
	addi $t0, $t0, 1
	# i++
	
	j fatOuterLoop
	# continue outer loop
	
fatEnd:

	jr $ra
	# outer loop ends,
	# go back to next line of the caller
	


# ======= HOLLOW TRIANGLE =======

# purpose:
# print a hollow right-angled triangle

# where stars land on:
# 1. j == 1 (the first column)
# 2. i == n (the last row)
# 3. j == i (the diagonal)

# otherwise print space

hollowTriangle:

	move $t3, $a0
	# n = triangle size
	
	li $t0, 1
	# row index i starts at 1
	
hollowOuterLoop:

	bgt $t0, $t3, hollowEnd
	# stop when i > n
	
	li $t1, 1
	# column index j starts at 1
	
hollowInnerLoop:

	bgt $t1, $t0, hollowNewline
	# each row has i positions
	# j > i -> end inner loop
	
	
	
	# ======= WHERE STARS ARE =======
	
	beq $t1, 1, hollowPrintStar
	# first column (j == 1)
	
	beq $t0, $t3, hollowPrintStar
	# last row (i == n)
	
	beq $t1, $t0, hollowPrintStar
	# last column (i == j)
	
	
	
	# ======= OTHERWISE PRINT SPACE =======
	
	li $v0, 4
	la $a0, space
	syscall
	
	j hollowNextColumn
	
hollowPrintStar:

	li $v0, 4
	la $a0, star
	syscall
	
hollowNextColumn:

	addi $t1, $t1, 1
	# j++
	
	j hollowInnerLoop
	
hollowNewline:

	li $v0, 4
	la $a0, newline
	syscall
	# after finishing one line, print \n
	
	addi $t0, $t0, 1
	# i++
	
	j hollowOuterLoop
	
hollowEnd:

	jr $ra
	
	
	
# ======= UPSIDE-DOWN TRIANGLE =======

# purpose:
# print an upside-down right-angled triangle

# argument:
# $a0 = number of rows

# registers:
# $t0 = current row
# $t1 = column counter
# $t3 = triangle size

upsideDownTriangle:

	move $t3, $a0
	# save triangle size
	
	move $t0, $t3
	# start with n stars,
	# cuz this is the upper-down triangle,
	# not a normal triangle.
	
upsideOuterLoop:

	blez $t0, upsideEnd
	# stop when: number of stars <= 0,
	# as we know that final line only contains one single star.
	
	li $t1, 1
	# initialize column counter
	
upsideInnerLoop:
	
	bgt $t1, $t0, upsideNewline
	# print t0 stars,
	# so if column index > star number,
	# it marks the end of a line,
	# so we need to print a new line.
	
	li $v0, 4
	la $a0, star
	syscall
	# print '*'
	
	addi $t1, $t1, 1
	# j++
	
	j upsideInnerLoop
	
upsideNewline:

	li $v0, 4
	la $a0, newline
	syscall
	
	addi $t0, $t0, -1
	# number of stars in line i = n - i + 1,
	# so when we move on line by line,
	# we decrement the number of stars
	
	j upsideOuterLoop
	
upsideEnd:

	jr $ra
