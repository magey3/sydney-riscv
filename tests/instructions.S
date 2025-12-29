.section .text._start
    .globl _start
_start:
    .option nopic

    # Initialize registers
    la t0, begin_signature
    li t1, 1
    li t2, 2
    li t3, -1
    li t4, 0x12345678

    #######################################################
    # ALU immediate instructions
    #######################################################

    addi  t5, t1, 5
    sw    t5, 0(t0)
    addi  t0, t0, 4

    slti  t5, t2, 5
    sw    t5, 0(t0)
    addi  t0, t0, 4

    sltiu t5, t3, 5
    sw    t5, 0(t0)
    addi  t0, t0, 4

	lui   t6, 0xFFFF0
	xori  t6, t6, 0x000
	xor   t5, t4, t6
	sw    t5, 0(t0)
	addi  t0, t0, 4
	
	ori   t5, t1, 0x10
	sw    t5, 0(t0)
	addi  t0, t0, 4
	
	li    t6, 0x0FFF
	and   t5, t4, t6
	sw    t5, 0(t0)
	addi  t0, t0, 4

    #######################################################
    # Register-register ALU instructions
    #######################################################

    add   t5, t1, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    sub   t5, t2, t1
    sw    t5, 0(t0)
    addi  t0, t0, 4

    sll   t5, t1, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    slt   t5, t3, t1
    sw    t5, 0(t0)
    addi  t0, t0, 4

    sltu  t5, t3, t1
    sw    t5, 0(t0)
    addi  t0, t0, 4

    xor   t5, t1, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    srl   t5, t4, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    sra   t5, t4, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    or    t5, t1, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    and   t5, t1, t2
    sw    t5, 0(t0)
    addi  t0, t0, 4

    #######################################################
    # Branch and jump
    #######################################################

    li    t6, 0
    beq   t1, t1, branch_ok
    li    t6, 0xBAD
branch_ok:
    sw    t6, 0(t0)
    addi  t0, t0, 4

    bne   t1, t2, branch_taken
    li    t6, 0xBAD2
branch_taken:
    li    t6, 0x999
    sw    t6, 0(t0)
    addi  t0, t0, 4

    #######################################################
    # Load/store tests
    #######################################################

    la    t1, test_data
    lw    t2, 0(t1)
    sw    t2, 0(t0)
    addi  t0, t0, 4

    lh    t2, 2(t1)
    sw    t2, 0(t0)
    addi  t0, t0, 4

    lhu   t2, 2(t1)
    sw    t2, 0(t0)
    addi  t0, t0, 4

    lb    t2, 0(t1)
    sw    t2, 0(t0)
    addi  t0, t0, 4

    lbu   t2, 0(t1)
    sw    t2, 0(t0)
    addi  t0, t0, 4

    #######################################################
    # Jumps
    #######################################################

    jal   ra, jump_target
    li    t5, 0xBAD3
    sw    t5, 0(t0)
    addi  t0, t0, 4

jump_target:
    li    t5, 0x777
    sw    t5, 0(t0)
    addi  t0, t0, 4

	la    t1, after_jalr_target
	jalr  zero, t1, 0
	
after_jalr_target:
    li    t5, 0x111
    sw    t5, 0(t0)
    addi  t0, t0, 4

    #######################################################
    # Signal Spike and loop forever
    #######################################################

    la      t0, tohost
    li      t1, 1
    sw      t1, 0(t0)

1:  j 1b

.section .data
.align 4

test_data:
    .word 0x11223344, 0xAABBCCDD
