
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    len_msg_entrada equ $ - msg_entrada

    ; Nota: $ é o endereço de memória atual na execução e msg_entrada é o rótulo
    ; do primeiro byte da mensagem. Como a primeira linha termina no último byte da mensagem
    ; após escrevê-la, $ - msg_entrada é o número de bytes que a mensagem ocupa.
    ; Por isso a definição da mensagem e do seu tamanho PRECISAM vir seguidas!

    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    len_msg_saida equ $ - meg_saida
 
section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; TODO: solicitar e ler nome do arquivo de entrada (FEITO)
    ; TODO: solicitar e ler nome do arquivo de saída (FEITO)
    ; TODO: abrir arquivos usando abre_arquivo
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit

    arquivos:
    ; sys_write(stdout, msg_entrada, len_msg_entrada)
    mov eax, 1
    mov ebx, 1
    mov ecx, msg_entrada
    mov edx, len_msg_entrada
    syscall

    ; sys_read(stdin, nome_entrada, 256)
    mov eax, 1
    mov ebx, 1
    mov ecx, nome_entrada
    mov edx, 256

    ; eax contem o número de bytes lidos

    ; sys_write(stdout, msg_saida, len_msg_saida)
    mov eax, 1
    mov ebx, 1
    mov ecx, msg_saida
    mov edx, len_msg_saida
    syscall

    ; sys_read(stdin, nome_saida, 256)
    mov eax, 1
    mov ebx, 1
    mov ecx, nome_saida
    mov edx, 256

    ; eax contém o número de bytes lidos



    jmp fim_programa