extern unsigned begin_signature[];

#define T(x) (x ? 0xAAAAAAAAL : 0x55555555L)

int main(void) {
    int a=1, b=-1;
    unsigned r0 = 0, r1 = 0;

    // BEQ / BNE
    if (a == b) r0 ^= 0x01; else r0 ^= 0x10;   // should take else
    if (a != b) r0 ^= 0x02; else r0 ^= 0x20;   // should take if

    // BLT / BGE (signed)
    if (a < b)  r0 ^= 0x04; else r0 ^= 0x40;   // should take if
    if (a >= b) r0 ^= 0x08; else r0 ^= 0x80;   // should take else

    // BLTU / BGEU (unsigned)
    if ((unsigned)a < (unsigned)b)
        r1 ^= 0x01; else r1 ^= 0x10;           // should take else
    if ((unsigned)a >= (unsigned)b)
        r1 ^= 0x02; else r1 ^= 0x20;           // should take if

    begin_signature[0] = r0;
    begin_signature[1] = r1;
    return 0;
}
