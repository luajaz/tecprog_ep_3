
; Esqueleto NASM x86-64 Linux

global _start
default abs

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

    hex_digits db "0123456789ABCDEF"
 
section .bss
    ; nome dos arquivos:
    nome_entrada resb 256
    nome_saida   resb 256
    ; byte atual analisado:
    byte_arq     resb 1
    ; string hex do code_point:
    buffer_hex   resb 16
    ; descritores de arquivos:
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1
    ; bytes extra a serem lidos ainda para o code point:
    bytes_faltando resb 1


section .text

_start:
    ; TODO: solicitar e ler nome do arquivo de entrada (FEITO)
    ; TODO: solicitar e ler nome do arquivo de saída (FEITO)
    ; TODO: abrir arquivos usando abre_arquivo (FEITO)
    ; TODO: loop de leitura byte a byte (FEITO)
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes (FEITO)
    ; TODO: combinar bits para reconstruir o code point (FEITO)
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo (FEITO)
    ; TODO: fechar os arquivos e encerrar com sys_exit (FEITO)

    ; =========== ARQUIVO DE ENTRADA ===========
    mov rdi, msg_entrada
    mov rsi, len_msg_entrada
    call escreve_string

    ; le_string(nome_entrada, 255)
    mov rdi, nome_entrada
    mov rsi, 255            ; le apenas 255 para garantir que o \0 sera inserido no final
    call le_string

    ; =========== ARQUIVO DE SAIDA ===========
    mov rdi, msg_saida
    mov rsi, len_msg_saida
    call escreve_string

    ; le_string(nome_saida, 255)
    mov rdi, nome_saida
    mov rsi, 255            ; le apenas 255 para garantir que o \0 sera inserido no final
    call le_string

    ; =========== ABRINDO ARQUIVOS ===========
    ; entrada
    mov rdi, nome_entrada
    mov rsi, 0              ; 0: modo leitura
    call abre_arquivo
    mov [descr_entrada], rax

    ; saida
    mov rdi, nome_saida
    mov rsi, 577            ; 577: modo escrita
    call abre_arquivo
    mov [descr_saida], rax

    ; =========== LOOP DE LEITURA ===========

    .loop_leitura:
        mov rdi, [descr_entrada]
        mov rsi, byte_arq
        call le_byte_arquivo

        test rax, rax           ; read não leu nada?
        jz fim_loop_leitura     ; sim: fim do loop

        test byte [byte_arq], 0b10000000    ; primeiro bit é 0?
        jz .um_byte                         ; sim: caracter de um byte

        test byte [byte_arq], 0b00100000    ; terceiro bit é 0? (i.e., os dois primeiros são 110?)
        jz .dois_bytes
        
        test byte [byte_arq], 0b00010000    ; quarto bit é 0? (i.e., os três primeiros são 1110?)
        jz .tres_bytes

        test byte [byte_arq], 0b00001000    ; quinto bit é 0? (i.e., os quatro primeiros são 11110?)
        jz .quatro_bytes

        jmp erro

        .um_byte:
            ; formato: 0xxxxxxx
            ; basta mover o byte para o code_point
            xor rbx, rbx        ; zerando rbx
            mov bl, [byte_arq]
            mov [code_point], rbx

            jmp .gera_string
        
        .dois_bytes:
            ; formato: 110xxxxx mascara 0x1F e le mais um byte
	    movzx rbx, byte [byte_arq]
	    and rbx, 0x1F
	    mov r12, 1
            jmp .le_continuacao
        
        .tres_bytes:
            ; formato: 1110xxxx mascara 0x0F e le mais dois bytes
	    movzx rbx, byte [byte_arq]
	    and rbx, 0x0F
	    mov r12, 2
            jmp .le_continuacao
        
        .quatro_bytes:
            ; formato: 11110xxx mascara 0x07 e le mais tres bytes
	    movzx rbx, byte [byte_arq]
	    and rbx, 0x07
	    mov r12, 3
            jmp .le_continuacao

	.le_continuacao:
	    mov rdi, [descr_entrada]
	    mov rsi, byte_arq
	    call le_byte_arquivo

	    test rax, rax 
	    jz fim_loop_leitura

	    movzx rax, byte [byte_arq]
	    and rax, 0x3F	; isolando os 6 bits de dados 10xxxxxx
	    shl rbx, 6          ; abre espaco para os 6 bits
	    or rbx, rax         ; junta no code point

	    dec r12
	    jnz .le_continuacao

	    mov [code_point], rbx
	    jmp .gera_string
        
        .gera_string:
            mov rdi, rbx
            mov rsi, buffer_hex
            call gera_string_hexadecimal
            ; rdx <- ponteiro para o inicio da string

            mov rdi, [descr_saida]
            mov rsi, rdx
            call grava_string_arquivo

            jmp .loop_leitura
    
    fim_loop_leitura:
	mov rdi, [descr_entrada]
	call fecha_arquivo

	mov rdi, [descr_saida]
	call fecha_arquivo

	jmp fim_programa
    

;========== FUNÇAO escreve_string ==========
; Printa uma mensagem no stdout
;
; Entrada: rdi: msg
;          rsi: len_msg
;
; Saida:   rax: número de bytes escritos
    escreve_string:
        mov rdx, rsi    ; len_msg -> rdx
        mov rsi, rdi    ; msg -> rsi
        mov rax, 1      ; sys_write
        mov rdi, 1      ; stdout
        syscall

        test rax, rax   ; rax < 0?
        js erro         ; sim: jump erro

        ret

;========== FUNÇAO le_string ==========
; Lê string do stdin até que seja lido ENTER ou atingir o limite do buffer.
;
; Entrada: rdi: buffer
;          rsi: len_buffer
;
; Saida:   rax: string lida terminada em NUL
    le_string:
        mov rdx, rsi    ; len_buffer -> rdx
        mov rsi, rdi    ; buffer -> rsi
        mov rax, 0      ; sys_read
        mov rdi, 0      ; stdin
        syscall

        test rax, rax   ; rax <= 0?
        jle erro        ; sim: jump erro

        ; substituindo \n por NUL, se houver:

        cmp byte [rsi + rax - 1], 0x0A    ; último byte é 0x0A (\n)
        jnz .fim                          ; se NÃO é \n, fim da função
        mov byte [rsi + rax - 1], 0x00    ; else: substitui 0x0A (\n) por 0x00 (NUL)
        jmp .fim

        .fim:
            ret

;========== FUNÇAO le_byte_arquivo ==========
; Lê um byte do arquivo provido para o buffer.
;
; Entrada: rdi: descritor_arquivo
;          rsi: byte_arq
;
; Saida:   rax: número de bytes lidos: 1 se sucesso, 0 se o arquivo acabou.
    le_byte_arquivo:
        mov rax, 0    ; sys_read
        mov rdx, 1    ; ler 1 byte
        syscall

        test rax, rax    ; rax < 0?
        js erro

        ret

;========== FUNÇAO grava_string_arquivo ==========
; Grava uma string terminada em LF, NUL num arquivo, mas apenas até o LF.
;
; Entrada: rdi: descritor_arquivo
;          rsi: buffer
;
; Saida:   rax: número de bytes gravados
    grava_string_arquivo:
        mov rdx, 0              ; rdi = comprimento da string
        mov r8, rsi
        .loop
            inc rdx
            cmp byte [r8], 0x0A     ; char = \n?
	    je .escreve
            inc r8
            jmp .loop

	.escreve:
            mov rax, 1      ; sys_write
                            ; rdi: descritor_arquivo
                            ; rsi: buffer
                            ; rdx: len_buffer
            syscall
	
        test rax, rax   ; rax < 0?
        js erro         ; sim: jump erro

        ret

;========== FUNÇAO gera_string_hexadecimal ==========
; Dado um code_point (8 bytes), gera a string hexadecimal correspondente no buffer
;
; Entrada: rdi: code_point
;          rsi: buffer
;
; Saida:   rax: tamanho da string em bytes
;          rdx: ponteiro para o inicio da string no buffer
    gera_string_hexadecimal:
        ; por convenção, rbx é um registrador de uso global, então salvamos seu valor
        push rbx

        lea r8, [rsi + 15]      ; r8 = ponteiro para o último byte do buffer
        mov byte [r8], 0        ; NUL no fim
        dec r8                  ; próximo char

        ; rbx: code_point
        ; rcx: nibble atual
        ; rdx: hex_digits

        mov rdx, hex_digits
        mov rbx, rdi

        ; sufixo \n
        mov byte [r8], 0x0A
        dec r8

        .loop:
            mov rcx, rbx
            and rcx, 0x0F                   ; isolar o último nibble
            mov al, [rdx + rcx]             ; digito hex equivalente ao nibble...
            mov byte [r8], al               ; ...para o buffer
            ; obs: tem que passar para um reg pois não da pra fazer memória -> memória
            shr rbx, 4                      ; code_point >> 4   (pegar o próximo nibble)
            dec r8
            
            test rbx, rbx   ; acabou o code_point?
            jnz .loop       ; se sim, chega

        ; prefixo 0x:
        mov byte [r8], 'x'
        dec r8
        mov byte [r8], '0'

        ; tamanho da string
        lea rax, [rsi + 15]  ; ponteiro no fim do array
        sub rax, r8          ; rax - r8 -> rax (diferença dos ponteiros antes e depois do loop = tamanho da string)
        mov rdx, r8

        ; retornando o valor de rbx
        pop rbx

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
; Entrada: rdi: file descriptor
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
