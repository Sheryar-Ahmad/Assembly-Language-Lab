# ==============================================================================
# File: optimized_sort.s
# Purpose: Optimized Bubble Sort (with Early-Exit Swap Flag) in 32-bit AT&T
# Calling Convention: cdecl (C calls: bubble_sort_optimized(int *arr, int n))
#
# Register Map (Easy Reference):
#   %edi -> Base memory address of our integer array (arr)
#   %ecx -> How many comparisons are left for the current pass
#   %ebx -> Current index (j) while walking through adjacent pairs
#   %esi -> Our "swap flag" (0 = no swaps happened yet, 1 = at least one swap!)
#   %eax -> Left number in the pair: arr[j]
#   %edx -> Right number in the pair: arr[j + 1]
# ==============================================================================

.text
.globl bubble_sort_optimized
.globl _bubble_sort_optimized

bubble_sort_optimized:
_bubble_sort_optimized:
    # --- Step 1: Set up our stack frame and save registers we borrow ---
    pushl   %ebp                    # Save the caller's base pointer
    movl    %esp, %ebp              # Set our own stack frame base
    pushl   %ebx                    # Save %ebx (callee-saved)
    pushl   %esi                    # Save %esi (callee-saved)
    pushl   %edi                    # Save %edi (callee-saved)

    # --- Step 2: Grab the function arguments from the stack ---
    movl    8(%ebp), %edi           # %edi = base address of array
    movl    12(%ebp), %ecx          # %ecx = total number of elements (n)

    # If the array has 0 or 1 items, it is already sorted
    cmpl    $1, %ecx
    jle     finish_and_cleanup

    decl    %ecx                    # Maximum passes needed is (n - 1)

begin_fresh_pass:
    xorl    %esi, %esi              # Lower our flag: did_any_swap_happen = 0
    xorl    %ebx, %ebx              # Reset pair index j = 0 for this pass

compare_neighbors:
    # Stop this pass once j reaches the unsorted boundary (%ecx)
    cmpl    %ecx, %ebx              # Compare j (%ebx) with limit (%ecx)
    jge     check_if_any_swap_happened

    # Load neighboring elements (4 bytes per integer)
    movl    (%edi, %ebx, 4), %eax   # %eax = arr[j]     (left number)
    movl    4(%edi, %ebx, 4), %edx  # %edx = arr[j + 1] (right number)

    # Are they already in the right order? (left <= right)
    cmpl    %edx, %eax              # Computes (%eax - %edx)
    jle     advance_to_next_pair    # Already in order, skip swapping

    # Out of order! Swap them in memory and raise our swap flag
    movl    %edx, (%edi, %ebx, 4)   # arr[j]     = right number
    movl    %eax, 4(%edi, %ebx, 4)  # arr[j + 1] = left number
    movl    $1, %esi                # Raise the flag! (did_any_swap_happen = 1)

advance_to_next_pair:
    incl    %ebx                    # j++
    jmp     compare_neighbors       # Check the next pair

check_if_any_swap_happened:
    # THE OPTIMIZATION: If our flag is still 0, no swaps occurred in the entire pass.
    # That proves every single element is already in order, so we can stop early!
    testl   %esi, %esi              # Check if %esi == 0
    jz      exit_early_already_sorted

    decl    %ecx                    # Shrink the unsorted boundary
    jg      begin_fresh_pass        # More passes left? Start a fresh pass

exit_early_already_sorted:
finish_and_cleanup:
    # --- Step 3: Restore borrowed registers and return to C ---
    popl    %edi                    # Restore %edi
    popl    %esi                    # Restore %esi
    popl    %ebx                    # Restore %ebx
    popl    %ebp                    # Restore caller's base pointer
    ret
