.section .text.start
.globl _start

_start:
    la sp, _stack_top
    la t0, __data_load_start
    la t1, __data_start
    la t2, __data_end

1:
    bgeu t1, t2, 2f
    lw t3, 0(t0)
    sw t3, 0(t1)
    addi t0, t0, 4
    addi t1, t1, 4
    jal zero, 1b

2:
    # Clear BSS
    la t0, __bss_start
    la t1, __bss_end

3:
    bgeu t0, t1, 4f
    sw zero, 0(t0)
    addi t0, t0, 4
    jal zero, 3b

4:
    jal ra, main

5:
    jal zero, 5b