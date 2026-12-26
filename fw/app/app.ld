/* App CPU Linker Script (32 MiB Cacheable DDR3 @ 0x8000_0000) */
OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    DDR_CODE (rwx)     : ORIGIN = 0x80000000, LENGTH = 32M
    DDR_UNCACHED (rw)  : ORIGIN = 0x82000000, LENGTH = 32M
    DDR_FB (rw)        : ORIGIN = 0x84000000, LENGTH = 32M
    DDR_HEAP (rw)      : ORIGIN = 0x86000000, LENGTH = 416M
}

SECTIONS
{
    .text : {
        *(.text.start)
        *(.text .text.*)
        *(.rodata .rodata.*)
        . = ALIGN(16);
        _etext = .;
    } > DDR_CODE

    .data : {
        . = ALIGN(16);
        _sdata = .;
        *(.data .data.*)
        *(.sdata .sdata.*)
        . = ALIGN(16);
        _edata = .;
    } > DDR_CODE

    .bss (NOLOAD) : {
        . = ALIGN(16);
        _sbss = .;
        *(.bss .bss.*)
        *(.sbss .sbss.*)
        *(COMMON)
        . = ALIGN(16);
        _ebss = .;
    } > DDR_CODE

    .uncached (NOLOAD) : {
        . = ALIGN(64);
        *(.uncached .uncached.*)
    } > DDR_UNCACHED

    .framebuffers (NOLOAD) : {
        . = ALIGN(4096);
        *(.framebuffers .framebuffers.*)
    } > DDR_FB

    _heap_start = ORIGIN(DDR_HEAP);
    _heap_end   = ORIGIN(DDR_HEAP) + LENGTH(DDR_HEAP);
    _stack_top  = ORIGIN(DDR_CODE) + LENGTH(DDR_CODE);
}
