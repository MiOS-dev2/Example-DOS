BITS 16
ORG 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    ; Set the standard 80x25 color text mode.
    mov ax, 0x0003
    int 0x10

    mov si, msg_boot
    call print_string

    ; Reset the BIOS disk subsystem.
    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ; Read sectors 2..18 (17 sectors = 8704 bytes).
    ; This read stays inside floppy track 0.
    xor ax, ax
    mov es, ax
    mov bx, 0x1000

    mov ah, 0x02
    mov al, 17
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    ; Enter 32-bit protected mode.
    cli
    lgdt [gdt_descriptor]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:protected_mode_entry

print_string:
    pusha
.next:
    lodsb
    test al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    jmp .next
.done:
    popa
    ret

disk_error:
    mov si, msg_error
    call print_string
.halt:
    cli
    hlt
    jmp .halt

; GDT: null descriptor, 32-bit code, 32-bit data.
gdt_start:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

boot_drive: db 0
msg_boot:   db 'Booting ExampleDOS', 13, 10, 0
msg_error:  db 'ERROR: BIOS disk read failed!', 13, 10, 0

BITS 32
protected_mode_entry:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov esp, 0x90000

    ; A visible marker: if "PM" appears, protected mode was reached.
    mov word [0xB8000], 0x0F50
    mov word [0xB8002], 0x0F4D

    ; The flat kernel binary is linked to and loaded at 0x1000.
    jmp 0x08:0x1000

BITS 16
times 510 - ($ - $$) db 0
dw 0xAA55
