OUTPUT_ARCH( "riscv" )
ENTRY(_start)

MEMORY
{
  ram (WX) : ORIGIN = 0x80000000, LENGTH = 64K
}

SECTIONS
{
  . = 0x80000000;
  .text : ALIGN(4K) {
    KEEP(*(.text._start))
     *(.text)
  }

  .tohost : ALIGN(4K) { tohost = .; LONG(0); }
  .fromhost : ALIGN(4K) { fromhost = .; LONG(0); }

   . = ALIGN(4K);
  .data : { *(.data) }
  .data.string : { *(.data.string)}
  .bss : {
     _bss_start = .;
     *(.bss)
     _bss_end = .;
  }

  .signature : ALIGN(4K) { 
    begin_signature = .;
    . += 1K;
    end_signature = .;
  }

  _end = .;

  _stack_top = ORIGIN(ram) + LENGTH(ram);
}
