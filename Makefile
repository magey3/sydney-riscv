BUILD    := build
RAW_SRCS := src/types_pkg.sv \
            src/riscv_pkg.sv \
            src/registers.sv \
            src/decoder.sv \
            src/mmu.sv \
            src/branch_resolver.sv \
            src/jump_resolver.sv \
            src/alu.sv \
            src/memory.sv \
            src/main.sv

TEST_SRCS := $(wildcard tests/*.S) $(wildcard tests/*.c)
RAW_TBSV  := $(wildcard tb/*.sv)

TB_OUTS   := $(patsubst tb/%.sv,$(BUILD)/%.out,$(RAW_TBSV))
TEST_NAMES := $(notdir $(basename $(TEST_SRCS)))
TEST_SIGS_DIFF  := $(addprefix $(BUILD)/,$(addsuffix .diff,$(TEST_NAMES)))

IVERILOG ?= iverilog
VVP      ?= vvp
YOSYS    ?= yosys
SV2V     ?= sv2v
MKDIR    ?= mkdir -p
RISCV_GCC ?= riscv32-none-elf-gcc
RISCV_OBJCOPY ?= riscv32-none-elf-objcopy
RISCV_OBJDUMP ?= riscv32-none-elf-objdump
RISCV_NM ?= riscv32-none-elf-nm

CFLAGS        := -march=rv32i -mabi=ilp32 -mcmodel=medany -nostdlib -O0 -Tlinker.ld -nostartfiles -ffreestanding
SV2VFLAGS     := -v
IVERILOGFLAGS := -g2012

MEMORYBASE ?= 0x80000000
MEMORYSIZE ?= 0x100000

define get_symbol_addr
$(shell $(RISCV_OBJDUMP) -t $1 | \
         awk '$$6 == "$(2)" { print "0x" $$1 }')
endef

define get_nm_symbol_addr
$(shell $(RISCV_NM) $1 | awk '/ $(2)$$/ { printf "0x" $$1 }')
endef

.PHONY: all
all: test

$(BUILD):
	$(MKDIR) $@

$(BUILD)/%.elf: tests/%.c | $(BUILD)
	$(RISCV_GCC) $(CFLAGS) crt0.S $< -o $@

$(BUILD)/%.elf: tests/%.S | $(BUILD)
	$(RISCV_GCC) $(CFLAGS) $< -o $@

$(BUILD)/%.hex: $(BUILD)/%.elf | $(BUILD)
	$(RISCV_OBJCOPY) -O binary $< $(BUILD)/$*.bin
	hexdump -ve '1/4 "%08x\n"' $(BUILD)/$*.bin > $@

$(BUILD)/%.v: $(RAW_SRCS) tb/%.sv  | $(BUILD)
	$(SV2V) $(SV2VFLAGS) -w $@ $^

$(BUILD)/%.vvp: $(BUILD)/%.v | $(BUILD)
	$(IVERILOG) $(IVERILOGFLAGS) -o $@ $^


$(BUILD)/%.sig.dut: $(BUILD)/tb_prog.vvp $(BUILD)/%.elf $(BUILD)/%.hex | $(BUILD)
	@echo "Extracting ELF metadata for $* ..."
	$(eval BEGINSIG := $(call get_nm_symbol_addr,$(BUILD)/$*.elf,begin_signature))
	$(eval ENDSIG   := $(call get_nm_symbol_addr,$(BUILD)/$*.elf,end_signature))
	$(eval TOHOST   := $(call get_nm_symbol_addr,$(BUILD)/$*.elf,tohost))
	@echo "  BeginSig: $(BEGINSIG)"
	@echo "  EndSig:   $(ENDSIG)"
	@echo "  ToHost:   $(TOHOST)"
	$(VVP) -l $(BUILD)/$*.log $< \
	  +memorybase=$(MEMORYBASE) \
	  +memorysize=$(MEMORYSIZE) \
	  +beginsig=$(BEGINSIG) \
	  +endsig=$(ENDSIG) \
	  +tohostaddr=$(TOHOST) \
	  +initfile=$(BUILD)/$*.hex \
	  +sigfile=$@

$(BUILD)/%.sig.ref: $(BUILD)/%.elf | $(BUILD)
	spike --misaligned --isa=RV32I +signature=$@ $<


$(BUILD)/%.sig.dut.bin: $(BUILD)/%.sig.dut
	sed -E 's,//.*,,; s/[xX]/0/g; s/ //g; /^$$/d' $< | tr -d '\n' | xxd -r -p > $@

$(BUILD)/%.sig.ref.bin: $(BUILD)/%.sig.ref
	awk '{ print substr($$0,25,8) substr($$0,17,8) substr($$0,9,8) substr($$0,1,8) }' $< | xxd -r -p > $@

$(BUILD)/%.diff: $(BUILD)/%.sig.ref.bin $(BUILD)/%.sig.dut.bin
	@if cmp -s $(word 1,$^) $(word 2,$^); then \
		echo "PASS $*" >> $(BUILD)/tests.log; \
	else \
		echo "FAIL $* (written diff)" >> $(BUILD)/tests.log; \
		hexdiff $^ > $@; \
		#false; \
	fi

test: $(TEST_SIGS_DIFF)
	@echo ""
	@echo "===================="
	@echo "Test suite results: "
	@cat $(BUILD)/tests.log
	@echo "===================="
	@echo ""
	@rm $(BUILD)/tests.log

.PHONY: clean
clean:
	rm -rf $(BUILD)

