.data



# ======= DATA SEGMENT =======

myArray: .word 5, 2, 9, 1, 7

arraySize: .word 5

msgBefore: .asciiz "Original Array: "
msgAfter: .asciiz "\nSorted Array: "

space: .asciiz " "
newline: .asciiz "\n"


.text
.global main



# ======= MAIN PROCEDURE =======

main:

	# ======= STEP 1: PRINT ORIGINAL ARRAY =======
	
	li $v0, 4
	la $a0, msgBefore
	syscall
	
	la $a0, myArray
	lw $a1, arraySize
	
	jal printArray
	
	
	
	# ======= STEP 2: SORT THE ARRAY =======
	
	la $a0, myArray
	lw $a1, arraySize
	
	jal selectionSort
	
	
	
	# ======= STEP 3: PRINT SORTED ARRAY =======
	
	li $v0, 4
	la $a0, msgAfter
	syscall
	
	la $a0, myArray
	lw $a1, arraySize
	
	jal printArray
	
	
	
	# ======= STEP 4: EXIT PROGRAM =======
	
	li $v0, 10
	syscall
	
	
	
# ======= PROCEDURE 1: FIND MAX =======

# purpose:
# find the index of the maximum element
	
# arguments:
# $a0 = base address of array
# $a1 = starting index
# $a2 = array length
	
# registers:
# $t0 = current index
# $t1 = maximum value
# $t2 = current element address
# $t3 = current element value
# $t4 = temporary offset
	
findMax:

	# maximum index = starting index
	move $v0, $a1
	
	# offset = start * 4
	sll $t4, $a1, 2
	
	# address = base + offset
	add $t2, $a0, $t4
	
	# maxValue = array[start]
	lw $t1, 0($t2)
	
	# move index to next element
	addi $t0, $a1, 1
	
findMaxLoop:

	# stop if current index >= array length
	bge $t0, $a2, findMaxEnd
	
	# calculate current element address
	sll $t4, $t0, 2
	add $t2, $a0, $t4
	lw $t3, 0($t2)
	
	# if current calue <= maximum, skip update
	ble $t3, $t1, findMaxNext
	
	# update maximum value and index
	move $t1, $t3
	move $v0, $t0
	
findMaxNext:

	# update current index
	addi $t0, $t0, 1
	j findMaxLoop
	
findMaxEnd:

	jr $ra
	
	
	
# ======= PROCEDURE 2: SWAP =======

# purpose:
# exchange two 32-bit integers in memory

# arguments:
# $a0 = address of first integer
# $a1 = address of second integer

# registers:
# $r0 = first value
# $t1 = second value

swap:

	# Load both values from memory
	lw $t0, 0($a0)
	lw $t1, 0($a1)
	
	# store them back in reversed positions
	sw $t1, 0($a0)
	sw $t0, 0($a1)
	
	jr $ra
	
	
	
# ======= PROCEDURE 3: SELECT SORT =======

# purpose:
# sort an interger array in descending order

# arguments:
# $a0 = base address of array
# $a1 = array length

# registers:
# $s0 = base address
# $s1 = array length
# $s2 = current position i
# $s3 = maximum index

# note that:
# all $s registers must be preserved
# $ra must also be saved, cuz this procedure calls others

selectionSort:

	# create stack frame
	addi $sp, $sp, -20
	sw $ra, 16($sp)
	sw $s0, 12($sp)
	sw $s1, 8($sp)
	sw $s2, 4($sp)
	sw $s3, 0($sp)
	
	# initialize variables
	move $s0, $a0 # base address
	move $s1, $a1 # array length
	li $s2, 0 # start from 0
	
selectionSortLoop:

	# if i >= n - 1, sorting is finished
	addi $t0, $s1, -1
	bge $s2, $t0, selectionSortEnd
	
	# find maximum in remaining array
	move $a0, $s0 # array base address
	move $a1, $s2 # starting index i
	move $a2, $s1 # array length
	jal findMax
	
	# save returned maximum index
	move $s3, $v0
	
	# calculate addresses for swapping
	
	# address of array[i]
	sll $t0, $s2, 2
	add $a0, $s0, $t0
	
	# address of array[maxIndex]
	sll $t1, $s3, 2
	add $a1, $s0, $t1
	
	# swap two elements
	jal swap
	
	# move to next position
	addi $s2, $s2, 1
	j selectionSortLoop
	
selectionSortEnd:

	# restore saved registers
	lw $s3, 0($sp)
	lw $s2, 4($sp)
	lw $s1, 8($sp)
	lw $s0, 12($sp)
	lw $ra, 16($sp)
	
	# release stack frame
	addi $sp, $sp, 20
	
	jr $ra
	
	
	
# ======= PROCEDURE 4: PRINT ARRAY =======

printArray:
	
	move $t0, $a0 # current element address
	move $t1, $a1 # remaining elements
	
printArrayLoop:

	beq $t1, $zero, printArrayEnd
	
	# print integer
	lw $a0, 0($t0)
	li $v0, 1
	syscall
	
	# print space
	li $v0, 4
	la $a0, space
	syscall
	
	# move to next element
	addi $t0, $t0, 4
	addi $t1, $t1, -1
	j printArrayLoop
	
printArrayEnd:
	jr $ra