global _start
default rel

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saida: ", 0
    msg_erro    db "Falha ao ler os nomes ou processar os arquivos.", 10, 0

section .bss
    nome_entrada resb 4097
    nome_saida   resb 4097
    byte_arq     resb 1
    buffer_hex   resb 20

section .text

; o chamador empilha os argumentos do ultimo para o primeiro
; cada argumento ocupa oito bytes e o chamador limpa a pilha
_start:
    lea rax, [msg_entrada]
    push rax
    call escreve_string
    add rsp, 8
    test rax, rax
    js erro

    push 4097
    lea rax, [nome_entrada]
    push rax
    call le_string
    add rsp, 16
    test rax, rax
    jle erro
    cmp rax, 4096
    jae erro

    lea rax, [msg_saida]
    push rax
    call escreve_string
    add rsp, 8
    test rax, rax
    js erro

    push 4097
    lea rax, [nome_saida]
    push rax
    call le_string
    add rsp, 16
    test rax, rax
    jle erro
    cmp rax, 4096
    jae erro

    ; r12 e r13 guardam os descritores ate o fechamento
    push 0
    lea rax, [nome_entrada]
    push rax
    call abre_arquivo
    add rsp, 16
    test rax, rax
    js erro
    mov r12, rax

    push 577
    lea rax, [nome_saida]
    push rax
    call abre_arquivo
    add rsp, 16
    test rax, rax
    js erro_so_entrada
    mov r13, rax

proximo_caractere:
    lea rax, [byte_arq]
    push rax
    push r12
    call le_byte_arquivo
    add rsp, 16
    test rax, rax
    js erro_arquivos
    jz fim_leitura
    movzx r14d, byte [byte_arq]
    ; retira o prefixo do primeiro byte e conta as continuacoes
    cmp r14d, 0x80
    jb grava_caractere
    cmp r14d, 0xe0
    jb dois_bytes
    cmp r14d, 0xf0
    jb tres_bytes
    and r14d, 0x07
    mov r15d, 3
    jmp continuacao
tres_bytes:
    and r14d, 0x0f
    mov r15d, 2
    jmp continuacao
dois_bytes:
    and r14d, 0x1f
    mov r15d, 1
continuacao:
    lea rax, [byte_arq]
    push rax
    push r12
    call le_byte_arquivo
    add rsp, 16
    cmp rax, 1
    jne erro_arquivos
    ; cada continuacao acrescenta seis bits ao valor acumulado
    movzx eax, byte [byte_arq]
    and eax, 0x3f
    shl r14d, 6
    or r14d, eax
    dec r15d
    jnz continuacao

grava_caractere:
    lea rax, [buffer_hex]
    push rax
    push r14
    call gera_string_hexadecimal
    add rsp, 16

    lea rax, [buffer_hex]
    push rax
    push r13
    call grava_string_arquivo
    add rsp, 16
    test rax, rax
    js erro_arquivos
    jmp proximo_caractere

fim_leitura:
    xor ebx, ebx
    jmp fecha_saida
erro_arquivos:
    mov ebx, 1
fecha_saida:
    push r13
    call fecha_arquivo
    add rsp, 8
    test rax, rax
    jns fecha_entrada
erro_so_entrada:
    mov ebx, 1
fecha_entrada:
    push r12
    call fecha_arquivo
    add rsp, 8
    test rax, rax
    js erro
    test ebx, ebx
    jnz erro
sucesso:
    xor edi, edi
    jmp sair
erro:
    lea rax, [msg_erro]
    push rax
    call escreve_string
    add rsp, 8
    mov edi, 1
sair:
    mov eax, 60
    syscall

; le_string(buffer, tam_max) reserva o ultimo byte para o zero
le_string:
    mov r8, [rsp + 8]
    mov r9, [rsp + 16]
    xor r10d, r10d
    test r9, r9
    jle .vazio
    dec r9
.proximo:
    cmp r10, r9
    jae .fim
    xor eax, eax
    xor edi, edi
    lea rsi, [r8 + r10]
    mov edx, 1
    syscall
    cmp rax, -4
    je .proximo
    test rax, rax
    js .retorna_erro
    jz .fim
    cmp byte [rsi], 10
    je .fim
    inc r10
    jmp .proximo
.fim:
    mov byte [r8 + r10], 0
.vazio:
    mov rax, r10
    ret
.retorna_erro:
    mov byte [r8 + r10], 0
    ret

; escreve_string(buffer) usa o descritor da saida padrao
escreve_string:
    mov edi, 1
    mov rsi, [rsp + 8]
    jmp escreve_texto

; entrada interna: rdi contem o descritor e rsi aponta para o texto
escreve_texto:
    xor edx, edx
.conta:
    cmp byte [rsi + rdx], 0
    je .grava
    inc rdx
    jmp .conta
.grava:
    test rdx, rdx
    jz .fim
.tenta:
    mov eax, 1
    syscall
    cmp rax, -4
    je .tenta
    test rax, rax
    jle .erro
    add rsi, rax
    sub rdx, rax
    jmp .grava
.erro:
    mov rax, -1
    ret
.fim:
    xor eax, eax
    ret

; abre_arquivo(nome, modo) devolve o descritor ou um erro negativo
abre_arquivo:
    mov eax, 2
    mov rdi, [rsp + 8]
    mov rsi, [rsp + 16]
    mov edx, 438
    syscall
    ret

; fecha_arquivo(descritor)
fecha_arquivo:
    mov eax, 3
    mov rdi, [rsp + 8]
    syscall
    ret

; le_byte_arquivo(descritor, destino) devolve zero no fim do arquivo
le_byte_arquivo:
    mov rdi, [rsp + 8]
    mov rsi, [rsp + 16]
    mov edx, 1
.tenta:
    xor eax, eax
    syscall
    cmp rax, -4
    je .tenta
    ret

; grava_string_arquivo(descritor, buffer) inclui o lf e para no zero
grava_string_arquivo:
    mov rdi, [rsp + 8]
    mov rsi, [rsp + 16]
    jmp escreve_texto

; gera_string_hexadecimal(valor, buffer) escreve pelo menos um digito
gera_string_hexadecimal:
    mov rax, [rsp + 8]
    mov rdi, [rsp + 16]
    mov byte [rdi], '0'
    mov byte [rdi + 1], 'x'
    ; o bit mais alto indica qual grupo de quatro bits vem primeiro
    xor ecx, ecx
    test rax, rax
    jz .digitos
    bsr rcx, rax
    and ecx, -4
.digitos:
    mov rdx, rax
    shr rdx, cl
    and edx, 15
    cmp dl, 9
    jbe .decimal
    add dl, 'A' - 10
    jmp .guarda
.decimal:
    add dl, '0'
.guarda:
    mov [rdi + 2], dl
    inc rdi
    sub ecx, 4
    jns .digitos
    mov byte [rdi + 2], 10
    mov byte [rdi + 3], 0
    ret
