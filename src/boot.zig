// Entry point. QEMU (-kernel ELF) salta qui in EL1 con MMU spenta.
// Nota: con un ELF QEMU non passa il DTB in x0; lo mette a inizio RAM (0x40000000).

comptime {
    asm (
        \\    .section .text.boot, "ax"
        \\    .global _start
        \\_start:
        \\    // Solo il core 0 prosegue, gli altri dormono.
        \\    mrs     x1, mpidr_el1
        \\    and     x1, x1, #0xff
        \\    cbnz    x1, halt
        \\
        \\    // Abilita FP/SIMD in EL1: il codice generato da Zig puo' usare
        \\    // i registri SIMD (es. memcpy/memset), altrimenti farebbe trap.
        \\    mov     x1, #(3 << 20)
        \\    msr     cpacr_el1, x1
        \\    isb
        \\
        \\    // Stack
        \\    ldr     x1, =__stack_top
        \\    mov     sp, x1
        \\
        \\    // Azzera .bss
        \\    ldr     x1, =__bss_start
        \\    ldr     x2, =__bss_end
        \\1:  cmp     x1, x2
        \\    b.hs    2f
        \\    str     xzr, [x1], #8
        \\    b       1b
        \\
        \\2:  bl      kernel_main
        \\
        \\    .global halt
        \\halt:
        \\    wfe
        \\    b       halt
    );
}
