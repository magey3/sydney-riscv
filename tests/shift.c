extern unsigned begin_signature[];

int main(void) {
    unsigned x = 1;
    unsigned acc = 0;
    for (unsigned i = 0; i < 32; i++) {
        acc |= x;
        x = (x << 1) | (x >> 31);
    }
    begin_signature[0] = acc;        // should end up all bits set
    begin_signature[1] = acc ^ 0xFFFFFFFF;
    return 0;
}
