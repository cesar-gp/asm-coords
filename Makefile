# --------------------------- INPUT ---------------------------
#
DIR_SRC=src
IN=$(shell find "${DIR_SRC}" -mindepth "1" -type "f" -name '*.s')

# -------------------------- OUTPUT ---------------------------
#
DIR_TARGET=target
OUT_OBJS=$(shell find "${DIR_SRC}" -mindepth "1" -type "f" -name '*.s' -printf "${DIR_TARGET}/%h/%f.o ")
OUT=${DIR_TARGET}/game

# ------------------- REQUIRED DEPENDENCIES -------------------
#
NASM=nasm

# ------------------- OPTIONAL DEPENDENCIES -------------------
#
GDB=gdb

# ---------------------- GENERAL RECIPES ----------------------
#
all: build

run: build execute

debug: build execute_debug

build: clean ${OUT}

execute_debug: ${OUT}
	"${GDB}" "${OUT}"

execute: ${OUT}
	"${OUT}"

clean:
	rm -rf "${DIR_TARGET}"

# --------------------- INTERNAL RECIPES ----------------------
#
${OUT}: ${OUT_OBJS}
	ld -m "elf_x86_64" -o "$@" $<

target/%.s.o: %.s
	mkdir -p "$(shell dirname "$@")"
	"${NASM}" -f "elf64" -o "$@" "$<"