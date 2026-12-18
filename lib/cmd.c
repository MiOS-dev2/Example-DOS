extern char input[32];
extern unsigned int input_pos;

extern void print(const char *text);
extern void fastfetch(void);
extern void cls(void);
extern void reboot(void);

void command(void)
{
    input[input_pos] = '\0';

    if (input[0] == 'h' &&
        input[1] == 'e' &&
        input[2] == 'l' &&
        input[3] == 'p' &&
        input[4] == '\0')
    {
        print("Commands:\n");
        print("about - about Example DOS\n");
        print("ver - version Example DOS\n");
        print("fastfetch - EXAMPLE\n");
        print("cls - clear display\n");
        print("echo - echo text\n");
        print("reboot - reboot system\n");
        print(" \n");
    }
    else if (input[0] == 'a' &&
             input[1] == 'b' &&
             input[2] == 'o' &&
             input[3] == 'u' &&
             input[4] == 't' &&
             input[5] == '\0')
    {
        print("Example DOS for C by Mikhail\n");
    }
    else if (input[0] == 'v' &&
             input[1] == 'e' &&
             input[2] == 'r' &&
             input[3] == '\0')
    {
        print("Version 1.0 (Example DOS, made in C)\n");
    }
    else if (input[0] == 'f' &&
             input[1] == 'a' &&
             input[2] == 's' &&
             input[3] == 't' &&
             input[4] == 'f' &&
             input[5] == 'e' &&
             input[6] == 't' &&
             input[7] == 'c' &&
             input[8] == 'h' &&
             input[9] == '\0')
    {
        fastfetch();
    }
    else if (input[0] == 'c' &&
             input[1] == 'l' &&
             input[2] == 's' &&
             input[3] == '\0')
    {
        cls();
    }
    else if (input[0] == 'e' &&
             input[1] == 'c' &&
             input[2] == 'h' &&
             input[3] == 'o' &&
             (input[4] == ' ' || input[4] == '\0'))
    {
        print(input + 5);
        print("\n");
    }
    else if (input[0] == 'r' &&
             input[1] == 'e' &&
             input[2] == 'b' &&
             input[3] == 'o' &&
             input[4] == 'o' &&
             input[5] == 't' &&
             input[6] == '\0')
    {
        reboot();
    }
    else if (input_pos > 0)
    {
        print("Unknown command\n");
    }

    input_pos = 0;
}
