# demo2_loop.s -- branch + counter = loop
#
# What it does:
#   Use a counter i that goes 1..10; print i in every iteration.
#   When i > 10 the loop exits.
#
# How to run in MARS:
#   1) File -> Open  demo2_loop.s
#   2) Assemble (F3), then Run (F5)
#   Expected output: 1 2 3 4 5 6 7 8 9 10
#
# Branching instructions used here:
#   ble $t0, 10, LOOP  # pseudo-instruction: branch if $t0 <= 10

.data
space:   .asciiz " "
newline: .asciiz "\n"

.text
.globl main
main:
	li   $t0, 1        # counter i = 1

LOOP:
	li   $v0, 1        # syscall 1: print integer
	move $a0, $t0      # print i
	syscall

	li   $v0, 4        # syscall 4: print a space
	la   $a0, space
	syscall

	addi $t0, $t0, 1   # i = i + 1
	ble  $t0, 10, LOOP # if i <= 10, branch back to LOOP

	li   $v0, 4        # loop done: print a newline
	la   $a0, newline
	syscall

	li   $v0, 10       # syscall 10: exit
	syscall
