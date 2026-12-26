# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 2: Stop loop at sqrt(N)

.global _start
.data
prime_msg:    .asciz "Prime\n"
not_prime_msg: .asciz "Not Prime\n"

.text
_start:
    pushl %ebp
    movl %esp, %ebp

    movl $9, %esi   # take N = 9 for testing

    cmpl $1, %esi      # check if N is <= 1
    jle .not_prime   # if yes, it is not prime

    movl $2, %ecx  # start divisor from 2

.loop:
    movl %ecx, %eax
    imull %ecx, %eax   # calculate divisor * divisor

    cmpl %esi, %eax   # compare divisor^2 with N
    jg .prime    # if divisor^2 > N, no factor found so prime

    movl %esi, %eax     # put N in eax for division
    xorl %edx, %edx  # clear edx before divl
    divl %ecx   # divide N by divisor

    cmpl $0, %edx      # check remainder
    je .not_prime    # if remainder is 0 then not prime

    incl %ecx      # move to next divisor
    jmp .loop     # repeat the loop

.prime:
    movl $4, %eax      # write syscall
    movl $1, %ebx   # stdout
    leal prime_msg, %ecx     # load message address
    movl $6, %edx   # length of "Prime\n"
    int $0x80
    jmp .exit    # go to exit

.not_prime:
    movl $4, %eax            # write syscall
    movl $1, %ebx            # stdout
    leal not_prime_msg, %ecx # load message address
    movl $10, %edx           # length of "Not Prime\n"
    int $0x80

.exit:
    movl $1, %eax            # exit syscall
    movl $0, %ebx            # exit status 0
    int $0x80