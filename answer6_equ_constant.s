# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 6: Use .equ constant instead of .data

.global _start
.equ N_CONST, 29  # symbolic constant (no memory used)
.text
_start:
    pushl %ebp
    movl %esp, %ebp

    movl $N_CONST, %esi # load constant value (need $ for immediate)

    cmpl $1, %esi # numbers <= 1 are not prime
    jle .not_prime

    movl $2, %ecx    # divisor starts from 2

.loop:
    cmpl %esi, %ecx     # compare divisor with N
    jge .prime       # if divisor >= N then it is prime

    movl %esi, %eax      # put N in eax for division
    xorl %edx, %edx       # clear edx before divl
    divl %ecx          # divide N by divisor

    cmpl $0, %edx      # check remainder
    je .not_prime     # remainder 0 means not prime

    incl %ecx     # try next divisor
    jmp .loop

.prime:
    movl $1, %ebx   # exit code 1 means prime
    jmp .exit

.not_prime:
    movl $0, %ebx    # exit code 0 means not prime
.exit:
    movl $1, %eax  # exit syscall
    int $0x80

# difference in access:
# .data variable uses movl N, %eax
# .equ constant uses movl $N_CONST, %eax