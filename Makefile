# Makefile for building with NASM

# Tools
NASM = nasm
QEMU = qemu-system-i386
DD = dd

# Files
DISK_IMG = disk.img
LOADER_SRC = loader.s
KERNEL_SRC = kernel.s
LOADER_BIN = loader.bin
KERNEL_BIN = kernel.bin

# Default target
all: $(DISK_IMG)

# Run the disk image in QEMU
run: all
	$(QEMU) -fda $(DISK_IMG)

# Create the disk image
$(DISK_IMG): $(LOADER_BIN) $(KERNEL_BIN)
	@echo "Creating disk image: $(DISK_IMG)..."
	$(DD) if=/dev/zero of=$(DISK_IMG) bs=512 count=2880 > /dev/null 2>&1
	$(DD) if=$(LOADER_BIN) of=$(DISK_IMG) conv=notrunc bs=512 count=1 seek=0 > /dev/null 2>&1
	$(DD) if=$(KERNEL_BIN) of=$(DISK_IMG) conv=notrunc bs=512 count=1 seek=1 > /dev/null 2>&1
	@echo "Disk image created successfully!"

# Assemble the bootloader
$(LOADER_BIN): $(LOADER_SRC)
	$(NASM) -f bin $(LOADER_SRC) -o $(LOADER_BIN)

# Assemble the kernel
$(KERNEL_BIN): $(KERNEL_SRC)
	$(NASM) -f bin $(KERNEL_SRC) -o $(KERNEL_BIN)

# Clean up build artifacts
clean:
	rm -f $(LOADER_BIN) $(KERNEL_BIN) $(DISK_IMG)

.PHONY: all run clean