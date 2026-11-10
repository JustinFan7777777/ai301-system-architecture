# lab_task_pixel.s -- Lab 06, Part 03 -- YOUR TASK.
#
# A 16-bit RGB565 pixel packs three colour fields into one word:
#
#   bit 15                        0
#   +---------+------------+---------+
#   | R (5)   |  G (6)     | B (5)   |
#   +---------+------------+---------+
#    15..11      10..5        4..0
#
# A display wants 8 bits per channel, so each field must be
#   1. isolated -- shift it down to bit 0, then AND away the rest
#   2. expanded -- 5 bits -> 8 bits by shifting left 3
#                  6 bits -> 8 bits by shifting left 2
#
# Fill in the six marked lines in getRed / getGreen / getBlue.
# Do NOT change main: it prints one line per pixel.
#
# Expected output:
#   pixel 0x00007be5   ->  (120, 124, 40)
#   pixel 0x0000f800   ->  (248, 0, 0)
#   pixel 0x000007e0   ->  (0, 252, 0)
#   pixel 0x0000001f   ->  (0, 0, 248)
#   pixel 0x00000000   ->  (0, 0, 0)

.data
pixels:  .word 0x7BE5, 0xF800, 0x07E0, 0x001F, 0x0000
count:   .word 5

msgIn:   .asciiz "pixel "
msgR:    .asciiz "  R="
msgG:    .asciiz " G="
msgB:    .asciiz " B="
msgArw:  .asciiz "   ->  ("
msgCom:  .asciiz ", "
msgEnd:  .asciiz ")\n"

.text
.globl main

main:
	la   $s0, pixels          # $s0 = &pixels[i]
	lw   $s1, count           # $s1 = number of pixels
	li   $s2, 0               # $s2 = i

loop:
	beq  $s2, $s1, done

	# ---- decode the three channels, one call each ----
	lw   $a0, 0($s0)
	li   $v0, 0               # an unfilled procedure returns 0
	jal  getRed
	move $s3, $v0             # $s3 = red   0..255

	lw   $a0, 0($s0)
	li   $v0, 0
	jal  getGreen
	move $s4, $v0             # $s4 = green 0..255

	lw   $a0, 0($s0)
	li   $v0, 0
	jal  getBlue
	move $s5, $v0             # $s5 = blue  0..255

	# ---- print:  pixel 0x00007be5   ->  (120, 124, 40) ----
	li   $v0, 4
	la   $a0, msgIn
	syscall
	li   $v0, 34              # print the packed word in hex
	lw   $a0, 0($s0)
	syscall

	li   $v0, 4
	la   $a0, msgArw
	syscall
	li   $v0, 1
	move $a0, $s3
	syscall
	li   $v0, 4
	la   $a0, msgCom
	syscall
	li   $v0, 1
	move $a0, $s4
	syscall
	li   $v0, 4
	la   $a0, msgCom
	syscall
	li   $v0, 1
	move $a0, $s5
	syscall
	li   $v0, 4
	la   $a0, msgEnd
	syscall

	addi $s0, $s0, 4
	addi $s2, $s2, 1
	j    loop

done:
	li   $v0, 10
	syscall

# ----------------------------------------------------------------------
# getRed: bits 15..11 of $a0, expanded to 8 bits.
#   in : $a0 = packed pixel
#   out: $v0 = red 0..255
# ----------------------------------------------------------------------
getRed:
	# TODO 1: shift the red field down to bit 0
	
	srl $t0, $a0, 11
	# red occupies bits [15:11],
	# after shifting right by 11 bits,
	# it goes to bits [4: 0],
	# which is the least-significant 5 bits.
	
	# TODO 2: keep only its 5 bits
	
	andi $t0, $t0, 0x1F
	# 0x1F = (0001_1111),
	# after andi, only least-significant 5 bits are kept
	
	# TODO 3: expand 5 bits to 8 bits
	
	sll $v0, $t0, 3
	# shift left by (8 - 5) = 3 positions
	# it is equivalent to multiply original by 2 ^ 3 = 8
	
	jr   $ra

# ----------------------------------------------------------------------
# getGreen: bits 10..5 of $a0, expanded to 8 bits.
#   in : $a0 = packed pixel
#   out: $v0 = green 0..255
# ----------------------------------------------------------------------
getGreen:
	# TODO 4: shift down, mask with the right width, expand
	
	srl $t0, $a0, 5
	# green occupies bits [5:0]
	
	andi $t0, $t0, 0x3F
	# 0x3F = 0011_1111 in binary, which preserves exactly 6 bits
	# this removes the red bits remaining after the right shift
	
	sll $v0, $t0, 2
	# expand 6 bits into 8 bits
	# need to shift left by (8 - 6) = 2 bits
	# it is also equivalent to multiply original by 2 ^ 2 = 4
	
	jr   $ra

# ----------------------------------------------------------------------
# getBlue: bits 4..0 of $a0, expanded to 8 bits.
#   in : $a0 = packed pixel
#   out: $v0 = blue 0..255
# ----------------------------------------------------------------------
getBlue:
	# TODO 5: mask, then expand  (no shift needed -- the field already
	#         starts at bit 0)
	
	andi $t0, $a0, 0x1F
	# preserve only 5 bits
	
	# TODO 6: expand 5 bits to 8 bits
	
	sll $v0, $t0, 3
	# shift left by (8 - 5) = 3 bits
	
	jr   $ra
