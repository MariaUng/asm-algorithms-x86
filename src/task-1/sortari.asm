; sortări.asm
; extern printf                       
section .text
    global sort

;   struct node {
;    int val;
;    struct node* next;
;   };

;; struct node* sort(int n, struct node* node);
;   The function will link the nodes in the array
;   in ascending order and will return the address
;   of the new found head of the list
; @params:
;   n -> the number of nodes in the array
;   node -> a pointer to the beginning in the array
;   @returns:
;   the address of the head of the sorted list


sort:
    push    ebp
    mov     ebp, esp
    ; pastrez registrele callee-saved
    push    ebx
    push    esi
    push    edi
    ; rezerv 4 bytes pentru start pointer
    sub     esp, 4

    ; esi = n
    mov     esi, [ebp+8]  
    ; (edi = &node[0]) adresa vectorului de noduri, ia al doilea parametru din stack
    mov     edi, [ebp+12] 
    xor     ecx, ecx

; caut primul nod, cel cu valoarea 1
first_node:
    cmp     ecx, esi
    ; dacă i>=n, nu există val=1
    jge     not_found

    ; adresa nodului curent (node[i].val)        
    mov     eax, [edi + ecx*8]
    ; verific daca eax are valoarea initiala, adc 1 
    cmp     eax, 1
    jne     inc_i_first
    ; l-am găsit pe i
    lea     ebx, [edi + ecx*8]
    ; salvez adresa de start  
    mov     [ebp-4], ebx         
    jmp     find_rest

; nu l-am găsit, trec la următorul nod
inc_i_first:
    inc     ecx
    jmp     first_node

not_found:
    ; nu avem ce sorta --> return NULL
    mov     dword [ebp-4], 0
    jmp     done

; am gasit primul nod, acum caut restul
find_rest:
    ; edx = valoarea urmatoare pe care o caut
    mov     edx, 2      

loop_vals:
    cmp     edx, esi
    ; dacă am legat până la n am terminat
    jg      finish_links
    ; trec prin fiecare nod incepand de la indexul 0 (din ecx) pt a cauta next-ul      
    xor     ecx, ecx   

find_k:
    cmp     ecx, esi
    ; dacă i>=n, nu exista val=edx
    jge     loop_vals_fail

    ; eax = node[j].val    
    mov     eax, [edi + ecx*8]  
    cmp     eax, edx
    jne     inc_j
    ; eax = ptr node[j]
    lea     eax, [edi + ecx*8] 
    ; current->next = node[j]  
    mov     [ebx + 4], eax 
    ; current = node[j]      
    mov     ebx, eax
    ; edx++             
    inc     edx                  
    jmp     loop_vals

inc_j:
    inc     ecx
    jmp     find_k

loop_vals_fail:
    ; nu am gasit nodul cu valoarea edx
    jmp     finish_links

finish_links:
    ; ultimul->next = NULL
    mov     dword [ebx + 4], 0

done:
    ; return adresa de start sau NULL
    mov     eax, [ebp-4] 

    ; restaurez registrele
    add     esp, 4
    pop     edi
    pop     esi
    pop     ebx
    leave
    ret
