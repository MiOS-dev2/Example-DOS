#define FB ((volatile unsigned char *)0xA0000)

extern unsigned char inb(unsigned short port);
extern void outb(unsigned short port, unsigned char value);
extern void print(const char *text);
extern unsigned int cursor;
extern unsigned int input_pos;

void fastfetch(void) {
    print("\n");
    print("EEEEEEE       Example DOS System\n");
    print("E             Made in C\n");    
    print("EEEEEEE       Creator: Mikhail\n");
    print("E             System: Open Source\n");
    print("EEEEEEE       Thank You!\n");
    print("\n");
}

void reboot(void) {
    unsigned char value;

    value = inb(0xCF9);
    outb(0xCF9, (value & 0xF1) | 0x06);

    while (1) {

    }
}

void cls(void)
{
    unsigned int i;

    for (i = 0; i < 320 * 200; i++)
        FB[i] = 0;

    cursor = 0;
    input_pos = 0;
}