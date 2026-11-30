#!/bin/bash

nasm -f elf64 utf_8_to_hex.asm -o utf_8_to_hex.o
ld -s utf_8_to_hex.o -o utf_8_to_hex
./utf_8_to_hex
