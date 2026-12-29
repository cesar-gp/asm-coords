# 64-bit x86 Assembly 2D coordinate system

Program that lets the user move an ASCII character on a 2D grid using the keyboard.

You can move the character using `W` (up), `A` (left), `S` (down) and `D` (right), and exit using `Q`. **To see it properly, use a terminal with an exact size of 80x25 characters.**

I developed this program to learn more about Linux syscalls and 64-bit x86 Assembly language. It could also serve as a base for other projects like a snake game, game of life or minesweeper.

## Dependencies

To build the program you need [GNU coreutils](https://www.gnu.org/software/coreutils/), [GNU binutils](https://www.gnu.org/software/binutils/binutils.html) and [NASM](https://www.nasm.us/). The first two come preinstalled on every Linux distro, and the third should be available directly on your package manager.

To run it, you only need a 64-bit Linux version for the x86 architecture.

## How to build and run

- `make`, `make all`: build the program.
- `make run`: build and execute the program.
- `make clean`: delete the files generated during compilation.
- `make execute`: run the program without re-building it.

## How to debug

You can easily debug the program installing [GDB](https://www.gnu.org/software/gdb/gdb.html/) and running `make debug`. Again, it should be available directly on your package manager, if not preinstalled.

## License

You can study, adapt and redistribute the program in any way you like. I'll be happy as long as it's useful for people to learn x86, NASM, Makefile syntax or anything at all :)