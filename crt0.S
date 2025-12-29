.section .text._start
    .globl _start
_start:
    # Initialize stack pointer (assume RAM ends at 0x80010000)
    .option nopic
    la sp, _stack_top


    # Zero .bss section
    la a0, _bss_start
    la a1, _bss_end
zero_loop:
    bge a0, a1, zero_loop_end
    sw  zero, 0(a0)
    addi a0, a0, 4
    j zero_loop
zero_loop_end:

    # Call main()
    call main

    # On return, write to "tohost" so Spike exits
    la   t0, tohost
    li   t1, 1
    sw   t1, 0(t0)

    j .
