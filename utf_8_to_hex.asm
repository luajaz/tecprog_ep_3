
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    len_msg_entrada equ $ - msg_entrada - 1

    ; Nota: $ é o endereço de memória atual na execução e msg_entrada é o rótulo
    ; do primeiro byte da mensagem. Como a primeira linha termina no último byte da mensagem
    ; após escrevê-la, $ - msg_entrada é o número de bytes que a mensagem ocupa.
    ; Por isso a definição da mensagem e do seu tamanho PRECISAM vir seguidas!
    ; -1 para não incluir o NUL

    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    len_msg_saida equ $ - msg_saida - 1

    msg_erro db "Ocorreu um erro!", 10
    len_msg_erro equ $ - msg_erro
 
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

    ; =========== ARQUIVO DE ENTRADA ===========
    mov rdi, msg_entrada
    mov rsi, len_msg_entrada
    call print

    ; sys_read(stdin, nome_entrada, 256)
    mov rax, 0
    mov rdi, 0
    mov rsi, nome_entrada
    mov rdx, 255
    syscall

    test rax, rax   ; rax < 0?
    js erro         ; sim: jump erro

    cmp rax, 0
    je .coloca_nul_entrada
    
    cmp byte [nome_entrada + rax - 1], 10
    jne .coloca_nul_entrada
    dec rax

    .coloca_nul_entrada:
	mov byte [nome_entrada + rax], 0
    
    ; =========== ARQUIVO DE SAIDA ===========
    mov rdi, msg_saida
    mov rsi, len_msg_saida
    call print

    ; sys_read(stdin, nome_saida, 256)
    mov rax, 0
    mov rdi, 0
    mov rsi, nome_saida
    mov rdx, 256
    syscall

    test rax, rax   ; rax < 0?
    js erro         ; sim: jump erro

    cmp rax, 0
    je .coloca_nul_saida
    
    cmp byte [nome_saida + rax - 1], 10
    jne .coloca_nul_saida
    dec rax

    .coloca_nul_saida:
	mov byte [nome_saida + rax], 0

    ;========== ABRIR ARQUIVO ==========
    ; Entrada (somente leitura = 0)
    mov rdi, nome_entrada
    mov rsi, 0
    call abre_arquivo
    mov [descr_entrada], rax

    ; Saida (escrita, criacao e abertura = 577)
    mov rdi, nome_saida
    mov rsi, 577
    call abre_arquivo
    mov [descr_saida], rax

    jmp fim_programa
    

;========== FUNÇAO PRINT ==========
; Printa uma mensagem no stdout
;
; Entrada: rdi: msg
;          rsi: len_msg
;
; Saida:   rax: número de bytes escritos
    print:
        mov rdx, rsi    ; len_msg -> rdx
        mov rsi, rdi    ; msg -> rsi
        mov rax, 1      ; sys_write
        mov rdi, 1      ; stdout
        syscall

        test rax, rax   ; rax < 0?
        js erro         ; sim: jump erro

        ret
;========== FUNÇAO abre_arquivo ==========
; Abre um arquivo com sys_open com configurações padrão, retornando o descritor
;
; Entrada: rdi: endereço do nome do arquivo
;          rsi: movo de abertura (0: leitura, 577: escrita, criação e truncamento)
;
; Saida:   rax: file descriptor
    abre_arquivo:
        mov rax, 2      ; syscall: open
        mov rdx, 438    ; permissoes
        syscall

        test rax, rax   ; rax < 0?
        js erro         ; sim: jump erro

        ret

;========== FUNÇAO fecha_arquivo ==========
; Fecha um arquivo com sys_close
;
; Entrada: rdi: endereço do nome do arquivo
;
; Saida:   rax: 0
    fecha_arquivo:
        mov rax, 3      ; syscall: close
        syscall

        test rax, rax   ; rax < 0?
        js erro         ; sim: jump erro

        ret

    erro:
        mov rax, 1
        mov rdi, 1
        mov rsi, msg_erro
        mov rdx, len_msg_erro
        syscall

        mov rax, 60
        mov rdi, 1
        syscall
    
    fim_programa:
        mov rax, 60
        mov rdi, 0
        syscall
