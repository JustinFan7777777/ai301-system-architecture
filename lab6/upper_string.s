# lab_task_string.s -- Lab 06, Part 03 -- YOUR TASK.
#
# A string in MIPS is just a run of bytes in memory, terminated by 0.
# Everything we do to it therefore uses byte loads/stores (lb / sb),
# not lw / sw: a word load would grab four characters at once and, on
# an unaligned address, would trap.
#
# Fill in the six marked lines in toUpper and countVowels.
# Do NOT change main: it prints one line per result.
#
# ASCII facts you need:
#   'a'..'z' = 97..122        'A'..'Z' = 65..90
#   upper = lower - 32        (the only bit that changes is bit 5)
#   ' ' = 32
#
# Expected output:
#   input : Hello, MIPS World!
#   upper : HELLO, MIPS WORLD!
#   length: 18
#   vowels: 4

.data
input:   .asciiz "Hello, MIPS World!"
prompt:  .asciiz "input : "
outMsg:  .asciiz "upper : "
lenMsg:  .asciiz "\nlength: "
vowMsg:  .asciiz "\nvowels: "
newline: .asciiz "\n"

.text
.globl main

main:
	# ---- show the original ----
	li   $v0, 4
	la   $a0, prompt
	syscall
	li   $v0, 4
	la   $a0, input
	syscall
	li   $v0, 4
	la   $a0, newline
	syscall

	# ---- convert in place ----
	la   $a0, input
	jal  toUpper

	# ---- show the result ----
	li   $v0, 4
	la   $a0, outMsg
	syscall
	li   $v0, 4
	la   $a0, input
	syscall

	# ---- count the characters ----
	la   $a0, input
	jal  strLength
	move $s0, $v0             # $s0 = length
	li   $v0, 4
	la   $a0, lenMsg
	syscall
	li   $v0, 1
	move $a0, $s0
	syscall

	# ---- count the vowels ----
	la   $a0, input
	jal  countVowels
	move $s1, $v0             # $s1 = vowel count
	li   $v0, 4
	la   $a0, vowMsg
	syscall
	li   $v0, 1
	move $a0, $s1
	syscall
	li   $v0, 4
	la   $a0, newline
	syscall

	li   $v0, 10
	syscall

# ----------------------------------------------------------------------
# toUpper: convert every lowercase letter in place.
#   in : $a0 = address of a NUL-terminated string
#   out: the same buffer, uppercased
# clobbers: $t0 $t1 $t2
# ----------------------------------------------------------------------
toUpper:
	move $t0, $a0             # $t0 = pointer that walks the string

upperLoop:
	lb   $t1, 0($t0)          # $t1 = current character
	beq  $t1, $zero, upperDone

	# TODO 1: if $t1 is below 'a', jump to upperNext
	
	slti $t2, $t1, 97
	# set $t2 to 1, if $t1 < 97,
	# otherwise, $t2 = 0
	
	bne $t2, $zero, upperNext
	# if $t2 == 1, branch to upperNext
	# that is, if $t1 < 97, branch to upperNext
	
	# TODO 2: if $t1 is above 'z', jump to upperNext
	
	slti $t2, $t1, 123
	# set $t2 to 1, if $t1 < 123 ($t1 <= 122)
	
	beq $t2, $zero, upperNext
	# if $t2 = 0, branch to upperNext,
	# that is, if $t1 > 122, branch to upperNext
	
	# TODO 3: subtract 32 from $t1
	
	addi $t1, $t1, -32
	# convert lowercase -> uppercase
	# Uppercase ASCII = lowercase ASCII - 32, for the same alphabet
	# only characters within range ['a', 'z'] can reach this line
	
	# TODO 4: store $t1 back with sb
	
	sb $t1, 0($t0)
	# store the converted character back into memory
	# sb writes only the lowest 8 bits of $t1 to address 0($t0),
	# which will modify the original string in place.

upperNext:
	addi $t0, $t0, 1          # move to the next byte
	j    upperLoop

upperDone:
	jr   $ra

# ----------------------------------------------------------------------
# strLength: count the characters before the terminating 0.
#   in : $a0 = address of a NUL-terminated string
#   out: $v0 = length
#   (already complete -- read it as a model for the loops you write)
# ----------------------------------------------------------------------
strLength:
	move $t0, $a0
	li   $v0, 0
lenLoop:
	lb   $t1, 0($t0)
	beq  $t1, $zero, lenDone
	addi $v0, $v0, 1
	addi $t0, $t0, 1
	j    lenLoop
lenDone:
	jr   $ra

# ----------------------------------------------------------------------
# countVowels: count 'A' 'E' 'I' 'O' 'U' (the string is already uppercased).
#   in : $a0 = address of a NUL-terminated string
#   out: $v0 = number of vowels
# ----------------------------------------------------------------------
countVowels:
	move $t0, $a0
	li   $v0, 0

vowLoop:
	lb   $t1, 0($t0)          # $t1 = current character
	beq  $t1, $zero, vowDone

	# TODO 5: add 1 to $v0 when $t1 is 'A', 'E', 'I', 'O' or 'U'
	#         (five beq tests, or one clever branch you may discover)
	
	# if any conditions satisfied, or comparison succeeds,
	# jump to vowelFound
	# otherwise, skip the counter increment.
	
	li $t2, 65
	beq $t1, $t2, vowelFound
	# for ASCII 'A'
	
	li $t2, 69
	beq $t1, $t2, vowelFound
	# for ASCII 'E'
	
	li $t2, 73
	beq $t1, $t2, vowelFound
	# for ASCII 'I'
	
	li $t2, 79
	beq $t1, $t2, vowelFound
	# for ASCII 'O'
	
	li $t2, 85
	beq $t1, $t2, vowelFound
	# for ASCII 'U'
	
	j vowNext
	# if none of above 5 conditions matched,
	# it means the current character is not a vowel,
	# we do not increment the counter, thus jump to next
	
vowelFound:

	addi $v0, $v0, 1
	# a vowel is found, we increment the vowel counter.

vowNext:
	addi $t0, $t0, 1
	j    vowLoop

vowDone:
	jr   $ra
