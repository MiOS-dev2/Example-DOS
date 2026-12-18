
[BITS 16]
[ORG 0x7C00]

start:
    cli

    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov [boot_drive], dl

    ; VGA Mode 13h: 320x200, 256 цветов
    mov ax, 0x0013
    int 0x10

    ; Сообщение загрузки
    mov si, boot_message
    call print_string

    ; Сброс диска
    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    ; Загружаем ядро секторы 2-18
    mov ah, 0x02
    mov al, 17
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    mov bx, 0x1000
    int 0x13

    jc disk_error

    ; Переход в Protected Mode
    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp 0x08:protected_mode

print_string:
    mov ah, 0x0E
    mov bx, 0x0007

.next:
    lodsb
    or al, al
    jz .done
    int 0x10
    jmp .next

.done:
    ret

disk_error:
    mov si, error_message
    call print_string

.halt:
    hlt
    jmp .halt

[BITS 32]

protected_mode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov esp, 0x90000

    ; Маркер перехода в Protected Mode
    mov word [0xB8000], 0x0F50
    mov word [0xB8002], 0x0F4D

    jmp 0x08:0x1000

gdt_start:

gdt_null:
    dq 0

gdt_code:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b
    db 11001111b
    db 0x00

gdt_data:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b
    db 11001111b
    db 0x00

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

boot_drive:
    db 0

boot_message:
    db 'Booting ExampleDOS...', 0

error_message:
    db 'Disk read error!', 0

times 510 - ($ - $$) db 0
dw 0xAA55
