extern unsigned begin_signature[];

int main(void) {
    unsigned x = 0x12345678;
    for (unsigned i = 0; i < 1000; i++) {
        x ^= (x << 3) ^ (x >> 5);
        x += 0x9E3779B9;  // golden ratio constant
        x = (x << 7) | (x >> (32 - 7));
    }
    begin_signature[0] = x;
    begin_signature[1] = x ^ 0xDEADBEEF;
    return 0;
}
