.data

# myArray contains 10 integers.
# each occupies one word, which is 4 bytes.
myArray:	.word 36 56 8 99 54 3 2 9 54 13

# the length of the array.
myArraySize: 	.word 10

# message before outputing the sum
sumMsg:		.asciiz "\nThe sum is "

# message before outputing the max value
maxMsg:		.asciiz "\nThe maximum is "

.text
.globl main_

main_:
		# ======= OUTPUT THE SUM =======
		
		# call the procedure to find the sum of myArray,
		# with address of next line stored in $ra.
		jal findSum		
		
		# get a copy of the result, to avoid overwrite
		move $t0, $v0
		
		# syscall 4: print string
		la $a0, sumMsg		
		li $v0, 4
		syscall
		
		# syscall 1: print integer	
		move $a0, $t0
		li $v0, 1
		syscall
			
		
		
		# ======= OUTPUT THE MAX =======
		
		# call the procedure to find the maximum of myArray,
		# with address of next line stored in $ra.
		jal findMax		
		
		move $t0, $v0
		
		# syscall 4: print string
		la $a0, maxMsg		
		li $v0, 4
		syscall
		
		# syscall 1: print integer
		move $a0, $t0
		li $v0, 1
		syscall
	
		# syscall 10: teminate the program				
		li $v0, 10			
		syscall	



# ======= FIND SUM =======			
findSum:	
		
		# $t0 is a pointer,
		# which points to the base address of myArray,
		# which is: myArray[0].
		la $t0, myArray
		
		# $t1 stores the length of myArray,
		# also acts as a counter,
		# which records the remaining number of elements,
		# that are not counted yet.
		lw $t1, myArraySize
		
		# $v0 stores the sum
		li $v0, 0
		
sum_loop:
		
		# counter decreases to zero, then sum is final,
		# so we jump to skip the remaining part.
		beq $t1, $zero, sum_done
		
		# read the current array element,
		# that the pointer is pointing to.
		# now $t2 holds the value of current element.
		lw $t2, 0($t0)
		
		# add current element value to total sum,
		# formula: sum = sum + myArray[i]
		add $v0, $v0, $t2
		
		# increment our pointer by 4 (four bytes at once),
		# so it points to the next element.
		addi $t0, $t0, 4
		
		# decrement the counter by 1,
		# meaning that we have less elements to deal with
		addi $t1, $t1, -1
		
		# continue looping
		j sum_loop

sum_done:

		# sum loop over,
		# return to main,
		# sum value store in $v0
		jr $ra



# ======= FIND MAX =======
findMax:		

		# $t0 = base address of myArray
		la $t0, myArray			
		
		# $v0 = first element of myArray
		lw $v0, 0($t0)		
		
		# $t1 = length of myArray = counter
		lw $t1, myArraySize
		
		# pointer moves to next element
		addi $t0, $t0, 4
		
		# decrement $t1 by 1,
		# meaning less elements to compare
		addi $t1, $t1, -1
		
max_loop:

		# no remaining elements -> over
		beq $t1, $zero, max_done
		
		# $t2 = current array element
		lw $t2, 0($t0)
		
		# current element <= current max -> current max unchanged -> skip update
		ble $t2, $v0, max_next
		
		# current element > current max -> update max to current element
		move $v0, $t2
		
max_next:

		# increment pointer
		addi $t0, $t0, 4
		
		# decrement counter
		addi $t1, $t1, -1
		
		# continue looping
		j max_loop
		
max_done:

		# return to main,
		# with max stored in $v0
		jr $ra
		
