# demo1_branch.s -- the simplest branching demo: if-else
#
# What it does:
#   Read an integer, then tell the user whether it is positive.
#   if (x > 0) print "positive" else print "non-positive"
#
# How to run in MARS:
#   1) File -> Open  demo1_branch.s
#   2) Assemble (F3), then Run (F5)
#   3) Type a number in the "Run I/O" window, e.g. 5  or  -3
#
# Branching instructions used here:
#   bgtz $t0, POS   # pseudo-instruction: branch if $t0 > 0
#   j     END       # unconditional jump (skip the POS branch)

.data
prompt: .asciiz "Enter a number: "
posMsg: .asciiz "It is positive.\n"
negMsg: .asciiz "It is non-positive.\n"

.text
.globl main
main:
	li   $v0, 4        # syscall 4: print string
	la   $a0, prompt   # $a0 = address of prompt
	syscall

	li   $v0, 5        # syscall 5: read an integer
	syscall            # input returned in $v0
	move $t0, $v0      # keep the input in $t0

	bgtz $t0, POS      # branch if $t0 > 0  (pseudo-instruction)

	li   $v0, 4        # else branch: $t0 <= 0
	la   $a0, negMsg
	syscall
	j    END           # skip the POS branch

POS:
	li   $v0, 4        # then branch: $t0 > 0
	la   $a0, posMsg
	syscall

END:
	li   $v0, 10       # syscall 10: exit
	syscall
