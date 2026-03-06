section .text

extern malloc
extern free
extern strdup
extern strcat
extern strlen
extern strcmp
extern memcpy
extern printf

global check_palindrome
global composite_palindrome

; Functia check_palindrome verifica daca un string este palindrom
; Parametri: str (pointer la string), len (lungimea string-ului)
; Return: 1 daca e palindrom, 0 altfel
check_palindrome:
    ; Prologo standard - salvam frame pointer-ul
    push ebp
    mov ebp, esp

    ; Salvam registrele care vor fi modificate
    push ebx
    push esi
    push edi

    ; Incarcam parametrii din stiva
    ; esi = pointer la string
    mov esi, [ebp+8]
    ; ecx = lungimea string-ului
    mov ecx, [ebp+12]

    ; Verificam cazul special: string-uri de lungime 0 sau 1 sunt palindrom
    cmp ecx, 1
    jle is_palindrome

    ; Calculam numarul de iteratii: lungime / 2
    mov eax, ecx
    ; impartim la 2 prin shift la dreapta
    shr eax, 1

    ; Setam pointer-ul pentru sfarsitul string-ului
    mov edi, esi
    ; edi = start + lungime
    add edi, ecx
    ; edi = ultimul caracter
    dec edi

; Bucla principala de comparare caracter cu caracter
compare_loop:
    ; Incarcam caracterul de la inceput si cel de la sfarsit
    ; bl = caracterul de la inceputul string-ului
    mov bl, byte [esi]
    ; dl = caracterul de la sfarsitul string-ului
    mov dl, byte [edi]

    ; Comparam caracterele
    cmp bl, dl
    ; daca sunt diferite, nu e palindrom
    jne not_palindrome

    ; Avanseaza pointer-urile spre centru
    ; urmatorul caracter de la inceput
    inc esi
    ; caracterul anterior de la sfarsit
    dec edi
    ; scadem contorul de iteratii
    dec eax
    ; continuam daca mai avem iteratii
    jnz compare_loop

; Cazul in care string-ul este palindrom
is_palindrome:
    ; returnam 1 (true)
    mov eax, 1
    jmp epilogue

; Cazul in care string-ul nu este palindrom
not_palindrome:
    ; returnam 0 (false)
    xor eax, eax

; Epilog - restauram registrele si frame pointer-ul
epilogue:
    pop edi
    pop esi
    pop ebx
    mov esp, ebp
    pop ebp
    ret



; Functia principala composite_palindrome
; Gaseste cel mai lung palindrom prin concatenarea string-urilor
; Parametri: strs (array de pointeri la string-uri), len (numarul de string-uri)
; Return: pointer la cel mai bun palindrom gasit (alocat pe heap)
composite_palindrome:
    ; Prologo - stabilim frame-ul de stiva
    push ebp
    mov ebp, esp

    ; Alocam spatiu pe stiva pentru variabilele locale
    ; Avem nevoie de 160 bytes pentru toate variabilele
    sub esp, 160

    ; Salvam parametrii in variabile locale
    ; eax = strs
    mov eax, [ebp+8]
    ; [ebp-16] = strs (pointer la array-ul de string-uri)
    mov [ebp-16], eax
    ; ecx = len
    mov ecx, [ebp+12]
    ; [ebp-4] = len (numarul de string-uri)
    mov [ebp-4], ecx

    ; Initializam cea mai buna solutie cu string-ul vid
    ; Alocam 1 byte pe heap pentru string-ul vid
    push dword 1
    call malloc
    ; Curatat stiva
    add esp, 4

    ; [ebp-8] = best (pointer la cea mai buna solutie)
    mov [ebp-8], eax
    ; Setam primul caracter la null terminator
    mov byte [eax], 0
    ; [ebp-12] = best_len (lungimea celei mai bune solutii)
    mov dword [ebp-12], 0

    ; Precomputam lungimile tuturor string-urilor pentru eficienta
    ; Folosim bucla pentru a calcula strlen pentru fiecare string
    ; esi = i = 0 (contor bucla)
    xor esi, esi

; Bucla pentru precomputarea lungimilor
.compute_lens:
    ; Verificam conditia de iesire din bucla
    cmp esi, [ebp-4]
    jge .after_lens

    ; Incarcam pointer-ul la string-ul curent
    ; ebx = strs
    mov ebx, [ebp-16]
    ; eax = strs[i]
    mov eax, [ebx + esi*4]

    ; Apelam strlen pentru a calcula lungimea
    push eax
    call strlen
    ; Curatat stiva
    add esp, 4

    ; Salvam lungimea in array-ul lens[]
    ; Array-ul lens[] incepe la [ebp-80] si merge in jos
    ; edx = i
    mov edx, esi
    ; edx = i * 4 (offset pentru int)
    shl edx, 2
    ; ebx = adresa de baza pentru lens[0]
    lea ebx, [ebp-80]
    ; ebx = adresa lui lens[i]
    sub ebx, edx
    ; lens[i] = strlen(strs[i])
    mov [ebx], eax

    ; Incrementam contorul si continuam bucla
    inc esi
    jmp .compute_lens

.after_lens:
    ; Calculam numarul total de masti de biti
    ; total_masks = 2^len (1 << len)
    mov eax, 1
    ; cl = len (doar 8 biti pentru shift)
    mov cl, byte [ebp-4]
    ; eax = 1 << len
    shl eax, cl
    ; [ebp-24] = total_masks
    mov [ebp-24], eax

    ; Initializam masca curenta cu 1 (excludem subset-ul vid)
    ; [ebp-28] = mask
    mov dword [ebp-28], 1

; Bucla principala prin toate mastile posibile
.mask_loop:
    ; Verificam conditia de iesire
    ; eax = mask
    mov eax, [ebp-28]
    ; mask < total_masks?
    cmp eax, [ebp-24]
    jge .done_masks

    ; Calculam lungimea totala pentru masca curenta
    ; [ebp-32] = cur_len
    mov dword [ebp-32], 0
    ; i = 0
    xor esi, esi

; Bucla pentru calcularea lungimii totale
.calc_len:
    ; Verificam conditia de iesire
    ; i < n ?
    cmp esi, [ebp-4]
    jge .after_calc_len

    ; Verificam daca bitul i este setat in masca
    ; eax = mask
    mov eax, [ebp-28]
    ; ecx = i (doar 8 biti pentru shift)
    mov ecx, esi
    ; shift mask cu i pozitii
    shr eax, cl
    ; izolam ultimul bit
    and eax, 1
    ; daca bitul nu e setat, sari
    jz .skip_add

    ; Bitul este setat, adaugam lungimea string-ului i
    ; Calculam adresa lui lens[i]
    ; edx = i
    mov edx, esi
    ; edx = i * 4
    shl edx, 2
    ; ebx = baza array-ului lens
    lea ebx, [ebp-80]
    ; ebx = adresa lui lens[i]
    sub ebx, edx
    ; eax = lens[i]
    mov eax, [ebx]

    ; Adaugam la lungimea totala
    add [ebp-32], eax

.skip_add:
    ; Incrementam contorul si continuam
    inc esi
    jmp .calc_len

.after_calc_len:
    ; Optimizare: daca lungimea curenta e mai mica decat best_len,
    ; nu are rost sa construim string-ul
    mov eax, [ebp-32]
    ; cur_len < best_len ?
    cmp eax, [ebp-12]
    jl .next_mask

    ; Alocam memorie pentru buffer-ul de constructie
    ; buf = malloc(cur_len + 1) pentru null terminator
    mov eax, [ebp-32]
    ; +1 pentru '\0'
    inc eax
    push eax
    call malloc
    ; Curatat stiva
    add esp, 4
    ; [ebp-36] = buf (pointer la buffer)
    mov [ebp-36], eax

    ; Initializam pozitia curenta in buffer
    ; [ebp-40] = p (pozitia de scriere in buffer)
    mov dword [ebp-40], 0

    ; Construim string-ul prin concatenarea tuturor string-urilor
    ; pentru care bitul corespunzator este setat in masca
    ; i = 0
    xor esi, esi

; Bucla de constructie a string-ului
.build_loop:
    ; Verificam conditia de iesire
    cmp esi, [ebp-4]
    jge .after_build

    ; Verificam daca bitul i este setat in masca
    ; eax = mask
    mov eax, [ebp-28]
    ; ecx = i (doar 8 biti pentru shift)
    mov ecx, esi
    ; shift mask cu i pozitii
    shr eax, cl
    ; izolam ultimul bit
    and eax, 1
    ; daca bitul nu e setat, sari
    jz .skip_copy

    ; Calculam adresa de destinatie in buffer
    ; edi = buf
    mov edi, [ebp-36]
    ; edi = buf + p
    add edi, [ebp-40]

    ; Calculam adresa string-ului sursa
    ; ebx = strs
    mov ebx, [ebp-16]
    ; ebx = strs[i]
    mov ebx, [ebx + esi*4]

    ; Calculam lungimea de copiat
    ; Calculez adresa lui lens[i]
    ; edx = i
    mov edx, esi
    ; edx = i * 4
    shl edx, 2
    ; eax = baza array-ului lens
    lea eax, [ebp-80]
    ; eax = adresa lui lens[i]
    sub eax, edx
    ; ecx = lens[i]
    mov ecx, [eax]

    ; Salvam registrele importante pentru apelul memcpy
    push eax
    push ecx
    push edx

    ; Apelam memcpy(dest, src, n)
    ; size (lens[i])
    push ecx
    ; src (strs[i])
    push ebx
    ; dest (buf + p)
    push edi
    call memcpy
    ; Curatat stiva
    add esp, 12

    ; Restauram registrele
    pop edx
    pop ecx
    pop eax

    ; Actualizam pozitia in buffer
    ; p += n
    add [ebp-40], ecx

.skip_copy:
    ; Incrementam contorul si continuam
    inc esi
    jmp .build_loop

.after_build:
    ; Adaugam null terminator la sfarsitul string-ului
    ; eax = buf
    mov eax, [ebp-36]
    ; eax = buf + p
    add eax, [ebp-40]
    ; buf[p] = '\0'
    mov byte [eax], 0

    ; Verificam daca string-ul construit este palindrom
    ; len (lungimea)
    push dword [ebp-32]
    ; buf (string-ul)
    push dword [ebp-36]
    call check_palindrome
    ; Curatat stiva
    add esp, 8

    ; Daca nu e palindrom, eliberam memoria si trecem la urmatoarea masca
    test eax, eax
    jz .free_buf

    ; String-ul este palindrom, decidem daca il luam ca best
    ; Initializam flag-ul de decizie
    ; ebx = take_new = 0
    xor ebx, ebx

    ; Verificam daca e mai lung decat best_len
    ; eax = cur_len
    mov eax, [ebp-32]
    ; comparam cu best_len
    cmp eax, [ebp-12]
    ; daca e mai lung, il luam sigur
    jg .always_take
    ; daca e egal, verificam lexicografic
    je .check_lex
    ; daca e mai scurt, nu il luam
    jmp .after_take

; Cazul in care lungimea curenta e mai mare
.always_take:
    ; take_new = 1
    mov ebx, 1
    jmp .after_take

; Cazul in care lungimile sunt egale - comparam lexicografic
.check_lex:
    ; Apelam strcmp(buf, best)
    ; best
    push dword [ebp-8]
    ; buf
    push dword [ebp-36]
    call strcmp
    ; Curatat stiva
    add esp, 8

    ; Daca buf < best lexicografic (strcmp returneaza < 0)
    cmp eax, 0
    jl .set_take

.after_take:
    jmp .take_decided

; Setam flag-ul sa luam noul string
.set_take:
    ; take_new = 1
    mov ebx, 1

.take_decided:
    ; Verificam daca luam noul string
    cmp ebx, 0
    ; daca nu il luam, eliberam buf
    je .free_buf

    ; Luam noul string - eliberam vechiul best
    push dword [ebp-8]
    call free
    ; Curatat stiva
    add esp, 4

    ; Actualizam best si best_len
    ; eax = buf
    mov eax, [ebp-36]
    ; best = buf
    mov [ebp-8], eax
    ; eax = cur_len
    mov eax, [ebp-32]
    ; best_len = cur_len
    mov [ebp-12], eax

    ; Trecem la urmatoarea masca (nu eliberam buf)
    jmp .next_mask


.free_buf:
    ; Eliberam buffer-ul daca nu il folosim
    push dword [ebp-36]
    call free
    ; Curatat stiva
    add esp, 4

.next_mask:
    ; Incrementam masca si continuam bucla
    add dword [ebp-28], 1
    jmp .mask_loop

.done_masks:
    ; Am terminat toate mastile, returnam cea mai buna solutie
    ; eax = best
    mov eax, [ebp-8]

    ; Epilog - restauram stiva si frame pointer-ul
    leave
    ret
