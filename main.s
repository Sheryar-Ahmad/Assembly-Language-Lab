# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Pass by value swap using printf

# Note: This file cannot be linked with simple ld.
# Reason: We are using printf which comes from the C library.
# ld does not link the C library so it does not know printf.
# Also ld looks for _start but this program uses main.
# So we link it with gcc -m32 because gcc links libc and startup code for us.

# Build: gcc -m32 -no-pie swap.s -o swap
# Troubleshoot: got a PIE error first, so I used -no-pie

.globl main
.extern printf

.section .data
    a:      .long 10
    b:      .long 20
    format: .asciz "a = %d, b = %d\n"

.section .text

_SWAP:
    pushl %ebp
    movl %esp, %ebp
    pushl %ebx               # save ebx

    movl 8(%ebp), %eax      # 1st argument
    movl 12(%ebp), %ebx    # 2nd argument

    xchgl %eax, %ebx         # swap local copies

    # Troubleshoot: stack was not aligned before printf
    # esp is at 4 here, 8 padding + 12 pushes makes it 16, so it is ok now
    subl $8, %esp            # stack alignment
    pushl %ebx
    pushl %eax
    pushl $format
    call printf
    addl $20, %esp      # 8 padding + 12 pushes

    popl %ebx
    movl %ebp, %esp
    popl %ebp
    ret

main:
    pushl %ebp
    movl %esp, %ebp

    # print original values
   # Troubleshoot: padding was missing here, so printf was misaligned
    # 12 padding + 12 pushes = 24, now esp is aligned
   
    subl $12, %esp         # alignment
    pushl b
    pushl a
    pushl $format
    call printf
    addl $24, %esp      # fixed: 12 padding + 12 pushes

    # call SWAP(a, b) by value
    # Troubleshoot: there was an extra subl $4 here, I removed it
    # 2 arguments = 8 bytes, which is already aligned for _SWAP
    
    pushl b
    pushl a
    call _SWAP
    addl $8, %esp            # fixed: remove only 2 arguments

    # print original values again
     # Troubleshoot: same padding problem as the first printf
    
    subl $12, %esp         # alignment
    pushl b
    pushl a
    pushl $format
    call printf
    addl $24, %esp      # fixed: 12 padding + 12 pushes

    movl $0, %eax
    movl %ebp, %esp
    popl %ebp
    ret