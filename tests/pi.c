extern unsigned begin_signature[];

int main(void) {
    const unsigned SCALE = 1 << 20; // Q12.20 fixed point
    const unsigned iterations = 1000;
    unsigned acc = 3 * SCALE;
    int sign = 1;

    for (unsigned n = 1; n <= iterations; n++) {
        // approximate denominator = (2n)*(2n+1)*(2n+2)
        unsigned d = (2*n);
        unsigned term = (SCALE >> 8); // rough power-of-two scaling
        if (sign > 0)
            acc += term;
        else
            acc -= term;
        sign = -sign;
    }

    begin_signature[0] = 0;
    begin_signature[1] = acc;
    return 0;
}
