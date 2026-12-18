#define VGA ((volatile unsigned short *)0xB8000)
#define FB ((volatile unsigned char *)0xA0000)
extern void print(const char *text);
extern void putchar(char c);
void outb(unsigned short port, unsigned char value);
unsigned char inb(unsigned short port);

unsigned int cursor = 0;

void command(void);
char input[32];
unsigned int input_pos = 0;

unsigned char inb(unsigned short port)
{
    unsigned char value;

    __asm__ __volatile__(
        "inb %1, %0"
        : "=a" (value)
        : "Nd"(port)
    );

    return value;
}

// Брал готовый блок , так как get_key слишком большой в плане char keys
char get_key(void)
{
    static const char keys[128] = {
        [0x02]='1', [0x03]='2', [0x04]='3',
        [0x05]='4', [0x06]='5', [0x07]='6',
        [0x08]='7', [0x09]='8', [0x0A]='9',
        [0x0B]='0',

        [0x0E]='\b',

        [0x10]='q', [0x11]='w', [0x12]='e',
        [0x13]='r', [0x14]='t', [0x15]='y',
        [0x16]='u', [0x17]='i', [0x18]='o',
        [0x19]='p',

        [0x1C]='\n',

        [0x1E]='a', [0x1F]='s', [0x20]='d',
        [0x21]='f', [0x22]='g', [0x23]='h',
        [0x24]='j', [0x25]='k', [0x26]='l',

        [0x2C]='z', [0x2D]='x', [0x2E]='c',
        [0x2F]='v', [0x30]='b', [0x31]='n',
        [0x32]='m',

        [0x39]=' '
    };

    unsigned char scan;

    while (!(inb(0x64) & 1));

    scan = inb(0x60);

    if (scan & 0x80)
        return 0;

    if (scan < 128)
        return keys[scan];

    return 0;
}



void set_video_mode(unsigned char mode) {
    __asm__ __volatile__ (
        "int $0x10"
        :
        : "a" (0x0000 | mode)
    );
}

void prompt(void) {
    print("A:/> ");
}

void outb(unsigned short port, unsigned char value)
{
    __asm__ __volatile__("outb %0, %1" :: "a"(value), "Nd"(port));
}

void graphics(void)
{
    volatile unsigned char *fb =
        (volatile unsigned char *)0xA0000;

    unsigned int i;

    for (i = 0; i < 320 * 200; i++)
    {
        fb[i] = 0;
    }
}

void putpixel(int x, int y, unsigned char color) {
    if (x < 0 || x >= 320 || y < 0 || y >= 200)
        return;

    FB[y * 320 + x] = color;
}

void _start(void)
{
    unsigned int i;

    for (i = 0; i < 80 * 25; i++)
        VGA[i] = 0x0F20;

    graphics();

    print("Welcome to Example DOS!");
    print(" \n");
    
    cursor = 0;
    input_pos = 0;

    outb(0x3D4, 0x0A);
    outb(0x3D5, 0x20);

    prompt();

    while (1)
    {
        char c = get_key();

        if (c != 0)
        {
            putchar(c);

            if (c == '\n')
            {
                command();
                prompt();
            }
            else if (c == '\b')
            {
                if (input_pos > 0)
                    input_pos--;
            }
            else if (input_pos < 31)
            {
                input[input_pos] = c;
                input_pos++;
            }
        }
    }
}