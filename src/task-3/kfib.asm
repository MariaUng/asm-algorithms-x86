section .text
global kfib

kfib:
    ; Salvam frame pointer-ul anterior
    push ebp
    ; Setam noul frame pointer
    mov ebp, esp
    ; Alocam spatiu pentru variabilele locale: suma si i
    sub esp, 8           

    ; Luam parametrii functiei de pe stiva
    ; n este primul parametru
    mov eax, [ebp+8]     
    ; K este al doilea parametru
    mov ecx, [ebp+12]    

    ; Verificam cazurile de baza
    cmp eax, ecx
    ; Daca n < K, returnam 0
    jl return_zero      
    ; Daca n == K, returnam 1
    je return_one       

    ; Cazul recursiv
    ; Initializam suma cu 0
    mov dword [ebp-4], 0 
    ; Initializam i cu 1
    mov dword [ebp-8], 1 

loop_start:
    ; Punem i in edx pentru comparare
    mov edx, [ebp-8]     
    ; Comparam i cu K
    cmp edx, ecx         
    ; Daca i > K, am terminat bucla
    jg loop_end

    ; Calculam n - i pentru apelul recursiv
    ; Salvam n pe stiva
    push eax            
    ; Facem scaderea n - i
    sub eax, edx        
    ; Apelam recursiv kfib(n-i, K)
    ; Punem K pe stiva
    push ecx            
    ; Punem n-i pe stiva
    push eax            
    call kfib
    ; Curatam parametrii de pe stiva
    add esp, 8          

    ; Salvam rezultatul recursiv si restauram n
    ; Salvam rezultatul recursiv in ebx
    mov ebx, eax        
    ; Restauram n din stiva
    pop eax             
    ; Adunam rezultatul recursiv la suma
    add [ebp-4], ebx    

    ; Incrementam i si continuam bucla
    inc dword [ebp-8]
    jmp loop_start

return_zero:
    ; Returnam 0 pentru cazul n < K
    mov eax, 0
    jmp epilogue

return_one:
    ; Returnam 1 pentru cazul n == K
    mov eax, 1
    jmp epilogue

loop_end:
    ; Punem suma finala in eax pentru return
    mov eax, [ebp-4]    

epilogue:
    ; Restauram stack pointer-ul
    mov esp, ebp
    ; Restauram frame pointer-ul anterior
    pop ebp
    ; Returnam din functie
    ret