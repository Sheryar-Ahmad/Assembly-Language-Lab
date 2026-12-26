# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 7: Procedure defined before _start and called with CALL

.global _start

.text
is_prime:
    pushl %ebp
    movl %esp, %ebp
    pushl %esi  # save esi because we use it

    movl 8(%ebp), %esi  # get argument N from stack
    cmpl $1, %esi   # numbers <= 1 are not prime
    jle .no

    movl $2, %ecx    # divisor starts from 2

.l:
    cmpl %esi, %ecx # compare divisor with N
    jge .yes   # if divisor >= N then it is prime

    movl %esi, %eax    # put N in eax for division
    xorl %edx, %edx    # clear edx before divl
    divl %ecx     # divide N by divisor

    cmpl $0, %edx     # check remainder
    je .no     # remainder 0 means not prime

    incl %ecx    # try next divisor
    jmp .l   # repeat loop

.yes:
    movl $1, %eax  # return 1 for prime
    jmp .done

.no:
    movl $0, %eax     # return 0 for not prime

.done:
    popl %esi    # restore esi
    movl %ebp, %esp
    popl %ebp
    ret

_start:
    pushl %ebp
    movl %esp, %ebp

    pushl $11    # push argument N = 11
    call is_prime   # call procedure defined before _start
    addl $4, %esp  # clean argument from stack

    movl %eax, %ebx # move result to exit code to verify
    movl $1, %eax  # exit syscall
    int $0x80