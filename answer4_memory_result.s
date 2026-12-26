# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 4: Store result in memory variable

.global _start

.data
N: .long 13   #input number to check
result: .long 0  # 1 = prime, 0 = not prime

.text
_start:
    pushl %ebp
    movl %esp, %ebp

    movl N, %esi             #load N from memory
   cmpl $1, %esi            #numbers <= 1 are not prime
    jle .set_zero

      movl $2, %ecx       #divisor starts from 2

.loop:
    cmpl %esi, %ecx   #compare divisor with N
    jge .set_one  #if divisor >= N then it is prime

    movl %esi, %eax    #put N in eax for division
    xorl %edx, %edx       #clear edx before divl
    divl %ecx  #divide N by divisor

    cmpl $0, %edx  #check remainder
    je .set_zero #remainder 0 means not prime

    incl %ecx  #try next divisor
    jmp .loop

.set_one:
    movl $1, result    # store 1 in memory for prime
    jmp .done

.set_zero:
    movl $0, result     # store 0 in memory for not prime

.done:
    movl $1, %eax #exit syscall
    movl result, %ebx    #move result to exit code to verify
    int $0x80