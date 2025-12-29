.section .text._start
    .globl _start
_start:
    # Setup registers
    .option nopic
    la      t0, target_label       # Load address of jump target into t0
    li      t1, 0                  # Clear t1 — will hold return address

    # Perform jalr: jump to address in t0, save return address in t1
    jalr    t1, 0(t0)

after_jalr:
    # If we reach here, jalr worked — write results to signature
    la      t2, begin_signature
    sw      t1, 0(t2)              # Store return address
    li      t3, 0xDEADBEEF         # Write confirmation pattern
    sw      t3, 4(t2)

    # Signal completion to Spike
    la      t0, tohost
    li      t1, 1
    sw      t1, 0(t0)

    j .

target_label:
    # This is where jalr jumps to
    addi    t4, zero, 42           # Arbitrary op to check we landed here
    j       after_jalr             # Jump back to main flow

