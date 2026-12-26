# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 1: Handle 0, 1 and negative inputs

.global _start

.data
prime_msg:     .asciz "Prime\n"
not_prime_msg: .asciz "Not Prime\n"

.text
_start:
    pushl %ebp
    movl %esp, %ebp

    movl $-5, %esi           # test with negative input

    cmpl $1, %esi            # numbers <= 1 are not prime
    jle .not_prime

    movl $2, %ecx            # divisor starts from 2

.loop:
    cmpl %esi, %ecx          # if divisor >= N, it is prime
    jge .prime

    movl %esi, %eax
    xorl %edx, %edx          # clear edx before division
    divl %ecx

    cmpl $0, %edx            # remainder 0 means not prime
    je .not_prime

    incl %ecx
    jmp .loop

.prime:
    movl $4, %eax
    movl $1, %ebx
    leal prime_msg, %ecx
    movl $6, %edx
    int $0x80
    jmp .exit

.not_prime:
    movl $4, %eax
    movl $1, %ebx
    leal not_prime_msg, %ecx
    movl $10, %edx
    int $0x80

.exit:
    movl $1, %eax
    movl $0, %ebx
    int $0x80
