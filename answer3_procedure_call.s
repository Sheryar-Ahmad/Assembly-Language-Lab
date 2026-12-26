# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 3: Divisibility check in separate procedure using CALL and RET

.global _start

.data
prime_msg:     .asciz "Prime\n"
not_prime_msg: .asciz "Not Prime\n"

.text
check_prime:
    pushl %ebp
    movl %esp, %ebp
    pushl %ebx             # save ebx because we use it
    pushl %esi              # save esi because we use it

    movl 8(%ebp), %esi     # get argument N from stack

    cmpl $1, %esi            # numbers <= 1 are not prime
    jle .cp_no

    movl $2, %ecx   # divisor starts from 2

.cp_loop:
    cmpl %esi, %ecx          # compare divisor with N
    jge .cp_yes        # if divisor >= N, no factor found so prime   

    movl %esi, %eax        # put N in eax for division
    xorl %edx, %edx          # clear edx before divl
    divl %ecx                # divide N by divisor

    cmpl $0, %edx      # check remainder
    je .cp_no                # remainder 0 means not prime

    incl %ecx       # try next divisor         
    jmp .cp_loop         # repeat loop

.cp_yes:
    movl $1, %eax    # return 1 for prime
    jmp .cp_done

.cp_no:
    movl $0, %eax            # return 0 for not prime

.cp_done:
    popl %esi                # restore esi
    popl %ebx                # restore ebx
    movl %ebp, %esp
    popl %ebp
    ret

_start:
    pushl %ebp
    movl %esp, %ebp

    pushl $7           # push argument N = 7
    call check_prime   # call the procedure
    addl $4, %esp      # clean argument from stack

    cmpl $0, %eax       # check return value
    je .not_prime      # if 0 then not prime

    movl $4, %eax    #write syscall
    movl $1, %ebx          # stdout
    leal prime_msg, %ecx     # load prime message
    movl $6, %edx         # length of "Prime\n"
    int $0x80
    jmp .exit

.not_prime:
    movl $4, %eax       #write syscall
    movl $1, %ebx  #stdout
    leal not_prime_msg, %ecx # load not prime message
    movl $10, %edx           # length of "Not Prime\n"
    int $0x80

.exit:
    movl $1, %eax   # exit syscall
    movl $0, %ebx      # exit status 0
    int $0x80