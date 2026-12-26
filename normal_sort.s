# ==============================================================================
# File: normal_sort.s
# Purpose: Classic (Normal) Bubble Sort in 32-bit x86 AT&T Assembly
# Calling Convention: cdecl (C calls: bubble_sort_normal(int *arr, int n))
#
# Register Map (Easy Reference):
#   %edi -> Base memory address of our integer array (arr)
#   %ecx -> How many passes/comparisons are left for the current round
#   %ebx -> Current index (j) while walking through adjacent pairs
#   %eax -> Left number in the pair: arr[j]
#   %edx -> Right number in the pair: arr[j + 1]
# ==============================================================================

.text
.globl bubble_sort_normal
.globl _bubble_sort_normal

bubble_sort_normal:
_bubble_sort_normal:
    # --- Step 1: Set up our stack frame and save registers we borrow ---
    pushl   %ebp                    # Save the caller's base pointer
    movl    %esp, %ebp              # Set our own stack frame base
    pushl   %ebx                    # Save %ebx (callee-saved in 32-bit cdecl)
    pushl   %edi                    # Save %edi (callee-saved in 32-bit cdecl)

    # --- Step 2: Grab the function arguments from the stack ---
    # Stack layout: 8(%ebp) = pointer to array, 12(%ebp) = size of array (n)
    movl    8(%ebp), %edi           # %edi now points to the start of the array
    movl    12(%ebp), %ecx          # %ecx holds total number of elements (n)

    # If the array has 0 or 1 items, it is already sorted. Nothing to do!
    cmpl    $1, %ecx
    jle     all_rounds_done

    # For n elements, classic bubble sort always runs (n - 1) full rounds
    decl    %ecx                    # %ecx = n - 1 (number of rounds left)

start_new_round:
    xorl    %ebx, %ebx              # Start each round at index j = 0

walk_through_pairs:
    # Have we reached the end of the unsorted part for this round?
    cmpl    %ecx, %ebx              # Compare j (%ebx) against limit (%ecx)
    jge     round_finished          # If j >= limit, this round is complete

    # Load two neighboring numbers from memory (each int is 4 bytes)
    movl    (%edi, %ebx, 4), %eax   # %eax = arr[j]     (the left neighbor)
    movl    4(%edi, %ebx, 4), %edx  # %edx = arr[j + 1] (the right neighbor)

    # Check if they are already in ascending order (left <= right)
    cmpl    %edx, %eax              # Computes (%eax - %edx)
    jle     keep_order_and_advance  # If left <= right, no swap is needed

    # Otherwise, left > right, so swap them in memory!
    movl    %edx, (%edi, %ebx, 4)   # Put right neighbor into arr[j]
    movl    %eax, 4(%edi, %ebx, 4)  # Put left neighbor into arr[j + 1]

keep_order_and_advance:
    incl    %ebx                    # Move to the next index: j++
    jmp     walk_through_pairs      # Repeat for the next pair

round_finished:
    decl    %ecx                    # The biggest number settled at the end; shrink limit
    jg      start_new_round         # If more rounds remain (%ecx > 0), go again

all_rounds_done:
    # --- Step 3: Restore borrowed registers and return to C ---
    popl    %edi                    # Restore %edi
    popl    %ebx                    # Restore %ebx
    popl    %ebp                    # Restore caller's base pointer
    ret
