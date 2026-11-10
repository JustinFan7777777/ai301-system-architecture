.data

# prompts for:
# 1. asking user for inputs.
# 2. denoting for one output.
# asciiz = ascii + '\0' termination.

prompt1: .asciiz "Enter the first integer: "
prompt2: .asciiz "Enter the second integer: "
prompt3: .asciiz "Enter the third integer: "
prompt4: .asciiz "The sum of the three integers is: "

.text
.globl main

main:

    # ======= ASK FOR THE FIRST INTEGER =======
    
    # syscall 4: print string
    li   $v0, 4
    
    # string = prompt1
    la   $a0, prompt1
    
    # execute this syscall
    syscall

    # syscall 5: read integer
    li   $v0, 5      
            
    # execute this syscall, integer stored in $v0
    syscall
    
    # now $t0 holds the first integer
    move $t0, $v0            



    # ======= ASK FOR THE SECOND INTEGER =======
    li   $v0, 4
    la   $a0, prompt2
    syscall

    li   $v0, 5
    syscall
    move $t1, $v0
    # $t1 = second integer            



    # ======= ASK FOR THE THIRD INTEGER =======
    li   $v0, 4             
    la   $a0, prompt3
    syscall

    li   $v0, 5             
    syscall
    move $t2, $v0
    # $t2 = third integer, t = temporary            



    # ======= CALCULATE THE SUM =======
    
    # $t3 = first + second
    add  $t3, $t0, $t1   
    
    # $t3 = first + second + third        
    add  $t3, $t3, $t2       



    # ======= PRINT THE SUM =======
    
    # syscall 4: print string
    li   $v0, 4
    la   $a0, prompt4
    syscall
    
    # syscall 1: print integer
    li   $v0, 1     
             
    # $a0 = sum of the three integers
    move $a0, $t3
    
    syscall


    
    # ======= EXIT THE PROGRAM =======
    
    # syscall 10: exit
    li   $v0, 10             
    syscall