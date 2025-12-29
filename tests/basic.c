extern unsigned begin_signature[];

int main(void) {
    begin_signature[0] = 0x11111111;
    begin_signature[1] = 0x22222222;
    return 0;
}
