# Name: Sheheryar Ahmad
# Roll No: FA24-BSE-002
# Exercise 8: Difference between CALL/RET and INT/IRET

# CALL/RET is used for normal procedures inside our program.
# CALL pushes return address on stack and jumps to procedure.
# RET pops the return address and execution continues.

# INT/IRET is used for software interrupts like int $0x80.
# INT saves full processor state and jumps to interrupt handler.
# IRET restores the saved state and returns from the handler.

# Main difference: CALL/RET only saves return address,
# while INT/IRET saves the complete processor state.
