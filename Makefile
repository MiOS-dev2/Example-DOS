
CC = gcc
LD = ld
AS = nasm
OBJCOPY = objcopy

BUILD = build

CFLAGS = -m32 -std=gnu99 -O0 -Wall -Wextra \
	-ffreestanding -fno-pie -fno-pic \
	-fno-stack-protector -fno-builtin \
	-fno-asynchronous-unwind-tables \
	-fno-unwind-tables \
	-ffunction-sections -fdata-sections \
	-mno-mmx -mno-sse -msoft-float

all: os.img

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/boot.bin: lib/bootfiles/boot.asm | $(BUILD)
	$(AS) -f bin $< -o $@

$(BUILD)/kernel.o: lib/kernel.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/cmd.o: lib/cmd.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/font.o: lib/font.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/com.o: lib/com.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/kernel.elf: $(BUILD)/kernel.o $(BUILD)/cmd.o $(BUILD)/font.o $(BUILD)/com.o
	$(LD) -m elf_i386 -T linker.ld -nostdlib -o $@ $^

$(BUILD)/kernel.bin: $(BUILD)/kernel.elf
	$(OBJCOPY) -O binary $< $@

os.img: $(BUILD)/boot.bin $(BUILD)/kernel.bin
	cat $^ > $@
	truncate -s 1474560 $@

run: os.img
	qemu-system-i386 -drive format=raw,file=os.img

clean:
	rm -rf $(BUILD) os.img

.PHONY: all run clean
