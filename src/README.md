Functia sort primeste un vector de noduri nelegate si le leaga in ordinea valorilor, crescator.
Se citeste n din ESI si adresa vectorului din EDI, conform conventiei cdecl (param1 ESI, param2 EDI).
Se cauta nodul cu val==1 prin parcurgerea intregului vector si indexarea cu ECX, apoi se salveaza ca inceput.
Pentru fiecare valoare urmatoare k de la 2 la n, se scaneaza iarasi vectorul pentru a afla nodul cu val==k.
Cand se gaseste, se seteaza campul next al ultimului nod gasit catre noul nod, folosind offseturile din structura.
Dupa ce toate legaturile sunt facute, ultimul nod primeste next=NULL, terminand lista inlantuita corect.
Daca nu exista nod cu val==1, functia intoarce NULL, evitand construirea unei liste invalide.
Implementarea este in-place, fara modificarea ordinii fizice din vector, doar legaturile next sunt actualizate.
Registrele EBX, ESI, EDI, ECX si EDX sunt salvate si restaurate pentru a respecta conventia de apel cdecl.
Functia returneaza in EAX adresa capului listei sortate sau 0 daca nu s-a putut gasi primul nod cu valoarea 1.


-------------------------------------


Funcția get_words primește un șir de caractere și extrage, folosind delimitatorii " ,.\n", fiecare cuvânt într-un vector de pointeri. Pentru fiecare apel la strtok, se verifică dacă cuvântul nu este NULL și dacă nu s-a depășit numărul maxim de cuvinte permis. Lungimea fiecărui șir este calculată cu strlen, iar pentru stocare pe heap se alocă exact spațiul necesar (lungime+1). Cuvântul este copiat în buffer-ul nou cu strcpy, iar pointerul rezultat este salvat în words[i]. La final, toate cuvintele separate sunt disponibile în vectorul de ieșire.

Funcția sort primește vectorul de șiruri words, numărul de elemente și dimensiunea unui pointer și apelează qsort pentru sortare. În apel, ordinea parametrilor este qsort(words, n, sizeof(char*), compare). Astfel, după apel, vectorul words este ordonat prima dată după lungime și, în caz de egalitate, lexicografic. Implementarea respectă convenția cdecl, salvând și restaurând registrele necesare înainte și după apelul spre qsort.

Funcția de comparare compare realizează mai întâi două apeluri la strlen pentru a obține lungimile celor două șiruri. Dacă lungimile diferă, rezultatul este strlen(a) - strlen(b). În situația în care lungimile sunt egale, se apelează strcmp(a, b) pentru a decide ordinea lexicografică. Rezultatul final este returnat în EAX, conform așteptărilor lui qsort. Registrii callee-saved sunt păstrați de fiecare dată, pentru a nu perturba starea programului.

Structura codului este modulară: get_words se ocupă exclusiv de separarea textului, iar sort de ordonarea ulterioară. Astfel, orice modificare la delimitatori sau la criteriile de sortare se poate face centralizat, fără a afecta cealaltă funcționalitate. Implementarea nu folosește metoda qsort din afara wrapper-ului sort, respectând cerința temei.

Această abordare combină eficient alocarea dinamică a memoriei, manipularea șirurilor C și utilizarea funcției generice qsort, obținând o soluție clară și robustă pentru separarea și sortarea cuvintelor.



------------------------------------------------------------


Functia kfib calculeaza recursiv termenul n al sirului KFib definit prin suma celor K termeni
precedenti. La intrare se primesc n in EAX si K in ECX, indexarea incepe de la 1. Daca n < K, functia
returneaza imediat 0, iar pentru n == K returneaza 1 in EAX. Aceste cazuri de baza sunt verificate
prin instructiunile CMP si sariturile JL si JE catre etichetele return_zero si return_one.

In caz general, se aloca pe stiva doua variabile locale: suma intermediarului si contorul i, cu SUB ESP,8.
Variabila suma este initializata cu zero ([EBP-4]), iar contorul i cu 1 ([EBP-8]). Se intra apoi intr-o
bucși recursiva unde i parcurge de la 1 la K. Pentru fiecare i, se calculeaza n-i pe stiva si se apeleaza
recursiv kfib(n-i, K) prin push ESP/EAX si CALL kfib, apoi se curata argumentele cu ADD ESP,8.

Rezultatul apelului recursiv se salveaza in EBX, n este restaurat din stiva cu POP EAX, iar EBX este adunat
la suma locala ([EBP-4]) cu ADD [EBP-4], EBX. Dupa aceasta, contorul i este incrementat cu INC DWORD [EBP-8]
si se revine la inceputul buclei prin JMP loop_start. Cand i > K (JG loop_end), se iese din bucla si suma
totala este incarcata in EAX pentru a fi returnata.

Epilogul functiei restaureaza stack pointer-ul si frame pointer-ul prin MOV ESP, EBP si POP EBP, apoi
executa RET. Astfel, kfib implementeaza eficient folosind doar recursivitate si aritmetica pe stiva formula
KFib(n) = KFib(n-1) + ... + KFib(n-K), fara spatii de memorie suplimentare si respectand conventia cdecl.


------------------------------------------------------------


Functia check_palindrome verifica daca un sir de caractere este palindrom prin compararea fiecarui caracter de la inceput si de la sfarsit spre mijloc. Se salveaza frame pointer-ul si registrele callee-saved, apoi se incarca pointerul la sir in esi si lungimea acestuia in ecx. Pentru siruri de lungime 0 sau 1 functia returneaza 1.
Altfel, se calculeaza numarul de iteratii ca len/2 prin shift dreapta si se pozitioneaza edi la ultimul caracter. In bucla compare_loop bl preia caracterul de la esi si dl pe
cel de la edi, se compara si apoi se avanseaza esi/decrementeaza edi si contorul. La
terminarea cu succes a tuturor iteratiilor se pune 1 in eax, altfel 0. In epilog se
restaureaza registrele si frame pointer-ul conform conventiei cdecl, apoi se face ret.

Functia composite_palindrome primeste un vector de pointeri la siruri strs si lungimea
len. Se aloca 160 bytes pe stiva pentru variabile locale si se salveaza ambii parametri.
Se initializeaza best ca sir vid alocat pe heap (1 byte + terminator) si best_len=0. Se
precomputes lungimile tuturor sirurilor intr-un tablou local lens[]. Apoi se itereaza
toate subseturile nenule prin masca de la 1 la (1<<n)-1. Pentru fiecare masca se calculeaza
cur_len prin sumarea lens[i] pentru bitii setati; daca cur_len < best_len se sare. Altfel,
se aloca buf de cur_len+1 pe heap, se copiaza fiecare sir selectat in buf folosind memcpy
si se adauga terminator ‘\0’. Daca buf este palindrom (apel check_palindrome) si e mai
bun decat best (cur_len mai mare sau, la egalitate, strcmp(buf,best)<0), se elibereaza
best si se face best=buf, best_len=cur_len; altfel se elibereaza buf. La sfarsit se
returneaza best in eax, un string alocat pe heap, si se restaureaza stiva cu leave.
