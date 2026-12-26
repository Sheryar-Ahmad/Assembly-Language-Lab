# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 5: Read N from keyboard

.global _start

.data
buf:    .space 4   # buffer to store input
prime_msg:   .asciz "Prime\n"
not_prime_msg: .asciz "Not Prime\n"

.text
_start:
    pushl %ebp
    movl %esp, %ebp

    movl $3, %eax     # read syscall
    movl $0, %ebx  # stdin (keyboard)
    leal buf, %ecx     # buffer address
    movl $2, %edx      # read digit and newline
    int $0x80

    movzbl buf, %esi   # load first byte from buffer
    subl $48, %esi     # convert ascii to int

    cmpl $1, %esi      # numbers <= 1 are not prime
    jle .not_prime

    movl $2, %ecx      # divisor starts from 2

.loop:
    cmpl %esi, %ecx    # compare divisor with N
    jge .prime        # if divisor >= N then it is prime

    movl %esi, %eax      # put N in eax for division
    xorl %edx, %edx    # clear edx before divl
    divl %ecx     # divide N by divisor

    cmpl $0, %edx       # check remainder
    je .not_prime    # remainder 0 means not prime

    incl %ecx    # try next divisor
    jmp .loop

.prime:
    movl $4, %eax   # write syscall
    movl $1, %ebx     # stdout
    leal prime_msg, %ecx   # load prime message
    movl $6, %edx   # length of "Prime\n"
    int $0x80
    jmp .exit

.not_prime:
    movl $4, %eax # write syscall
    movl $1, %ebx      # stdout
    leal not_prime_msg, %ecx # load not prime message
    movl $10, %edx      # length of "Not Prime\n"
    int $0x80

.exit:
    movl $1, %eax   # exit syscall
    movl $0, %ebx    # exit status 0
    int $0x80