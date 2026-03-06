section .data
    ; delimitatori[] = " ,.\n"
    delimitatori db " ,.", 10, 0


section .text
    extern printf
    extern strtok               
    extern malloc              
    extern strlen              
    extern strcpy
    extern strcmp
    extern qsort

global sort
global get_words


; int compare(const void *a, const void *b)
compare:
    push    ebp
    mov     ebp, esp
    ; salvez registrele callee-saved
    push    ebx        
    push    esi       
    push    edi

    ; primul parametru, initial eax este pointer la pointer
    mov     eax, [ebp+8]
    ; al doilea parametru, initial ebx este pointer la pointer
    mov     ebx, [ebp+12]

    ; *a - dereferentiez pentru a obtine pointer catre string
    ; esi = (char*)a
    mov     esi, [eax] 
    ; *b - dereferentiez pentru a obtine pointer catre string
    ; edi = (char*)b
    mov     edi, [ebx] 

    ; calc lungimea stringului a
    push    esi
    call    strlen
    ; eliminam parametru de pe stack
    add     esp, 4

    ; ebx = strlen(a)
    mov     ebx, eax   

    ; calc lungimea stringului b
    push    edi
    call    strlen
    ; eliminam parametru de pe stack
    add     esp, 4

    ; ecx= strlen(b)
    mov     ecx, eax   

    ; compar lungimile
    cmp     ebx, ecx
    ; daca difera
    jne     lungimi_diferite

    ; pt lungimi egale compar lexicografic
    push    edi        
    push    esi        
    call    strcmp
    ; eliminam parametrii de pe stack
    add     esp, 8

    jmp   done_compare

lungimi_diferite:
    ; eax = strlen(a)
    mov     eax, ebx
    ; return strlen(a) - strlen(b)
    sub     eax, ecx 

done_compare:
    ; restaurez registrele callee-saved
    pop     edi
    pop     esi
    pop     ebx
    mov     esp, ebp
    pop     ebp
    ret






;; sort(char **words, int number_of_words, int size)
;  functia va trebui sa apeleze qsort pentru soratrea cuvintelor 
;  dupa lungime si apoi lexicografix
sort:
    push ebp
    mov ebp, esp

    ; qsort(words, number_of_words, size, compare)
    ; fct de comparare
    push compare
    ; size = sizeof(char*)
    push dword [ebp + 16]
    ; number_of_words = numarul de cuvinte
    push dword [ebp + 12]
    ; words = adresa primului cuvant
    push dword [ebp + 8]
    call qsort
    ; eliminam parametrii de pe stack
    add esp, 16

    leave
    ret



; get_words(char *s, char **words, int number_of_words)
get_words:
    push ebp
    mov  ebp, esp
    ; salvez registrele callee-saved
    push ebx
    push esi
    push edi

    ; accesez primul parametru (char *s)
    mov  esi, [ebp+8]
    ; al doilea parametru (char **words)    
    mov  edi, [ebp+12]
    ; al treilea parametru (int number_of_words)   
    mov  edx, [ebp+16]

    ; indexul i = 0   
    xor  ecx, ecx        

    ; salvez registrele pt a nu fi modificate cand apelez call
    push ecx      
    push edx      

    ; primul cuvant (strtok(s, delimitatori))
    push delimitatori
    push esi
    call strtok
    ; eliminam parametrii de pe stack
    add  esp, 8

    ; restaurez registrele
    pop edx        
    pop ecx      

while_gasesc_cuvinte:
    ; while(cuvant curent != NULL)
    cmp  eax, 0
    je   .done
    cmp  ecx, edx
    jge  .done

    ; ebx = pointer la cuvantul curent
    mov  ebx, eax        

    ; salvez registrele pt a nu fi modificate cand apelez call
    push ecx        
    push edx       

    ; strlen (in eax)
    push ebx
    call strlen
    ; eliminam parametru de pe stack
    add  esp, 4
    ; +1 pentru terminatorul de string
    add  eax, 1

    ; restaurez registrele
    pop edx       
    pop ecx     

    ; salvez registrele pt a nu fi modificate cand apelez call
    push ecx       
    push edx       

    ; malloc (in eax)
    push eax
    call malloc
    ; eliminam parametru de pe stack
    add  esp, 4

    ; restaurez registrele
    pop edx        
    pop ecx 

    ; words[i]
    mov  [edi + ecx*4], eax   

    ; salvez registrele pt a nu fi modificate cand apelez call
    push ecx      
    push edx     

    ; strcpy
    push ebx
    push eax
    call strcpy
    ; eliminam parametrii de pe stack
    add  esp, 8

    ; restaurez registrele
    pop edx       
    pop ecx        

    inc  ecx

    ; salvez registrele pt a nu fi modificate cand apelez call
    push ecx     
    push edx      

    ; trec la urmatorul cuvant
    push delimitatori
    ; strtok(s, NULL)
    push 0
    call strtok
    ; eliminam parametrii de pe stack
    add  esp, 8

    ; restaurez registrele
    pop edx        
    pop ecx     

    jmp  while_gasesc_cuvinte

.done:
    pop edi
    pop esi
    pop ebx
    leave
    ret
