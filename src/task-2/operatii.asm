section .text
global sort
global get_words

extern qsort
extern strcmp
;; sort(char **words, int number_of_words, int size)
;  functia va trebui sa apeleze qsort pentru soratrea cuvintelor 
;  dupa lungime si apoi lexicografix
sort:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    ; Dacă words este NULL, ieșim
    cmp dword [ebp + 8], 0
    je .terminare

    ; qsort(words, number_of_words, size, compare_words)
    push compare_words
    ; size = dimensiunea fiecărui element
    push dword [ebp + 16]
    ; number_of_words
    push dword [ebp + 12]
    ; words
    push dword [ebp + 8]
    call qsort
    ; curățăm cei 4 parametri (4 * 4 bytes = 16 bytes) după apelul qsort
    add esp, 16

.terminare:
    leave
    ret

;; get_words(char *s, char **words, int number_of_words)
;  separa stringul s in cuvinte si salveaza cuvintele in words
;  number_of_words reprezinta numarul de cuvinte
get_words:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    push ebx
    push esi
    push edi

    ; Construim local delimitatorii pe stivă
    ; alocăm spațiu pentru delimitatori pe stivă
    sub esp, 8
    ; ' ' este delimitator
    mov byte [esp], ' '
    ; ',' este delimitator
    mov byte [esp+1], ','
    ; '.' este delimitator
    mov byte [esp+2], '.'
    ; newline () este delimitator
    mov byte [esp+3], 10
    ; terminator de șir
    mov byte [esp+4], 0
    ; edx = adresa delimitatorilor
    lea edx, [esp]

    ; verificăm dacă s este NULL
    mov esi, [ebp + 8]
    test esi, esi
    jz .gata

    ; verificăm dacă words este NULL
    mov edi, [ebp + 12]
    test edi, edi
    jz .gata

    ; ecx = number_of_words
    mov ecx, [ebp + 16]
    test ecx, ecx
    jle .gata

    ; ebx = contor cuvinte
    xor ebx, ebx

.bucla_principala:
    ; dacă am atins numărul de cuvinte, ieșim
    cmp ebx, [ebp + 16]
    jge .gata

.sari_delim:
    ; preluăm caracterul curent din șir
    mov al, [esi]
    ; verificăm dacă este sfârșit de șir (NULL)
    test al, al
    ; dacă da, terminăm execuția
    jz .gata

.verifica_daca_delim:
    ; salvăm poziția actuală din șir
    push esi
    ; accesăm lista de delimitatori (stocată la [esp + 4])
    lea esi, [esp + 4]

.delim_loop:
    ; luăm caracterul curent din lista de delimitatori
    mov cl, [esi]
    ; verificăm dacă am ajuns la sfârșitul listei (0)
    test cl, cl
    ; dacă am ajuns la finalul listei și nu s-a găsit delimitatorul
    jz .nu_e_delim
    ; comparăm caracterul din șir (al) cu delimitatorul curent (cl)
    cmp al, cl
    ; dacă se potrivește, caracterul este un delimitator
    je .este_delim
    ; altfel, trecem la următorul delimitator
    inc esi
    ; repetăm verificarea
    jmp .delim_loop

.este_delim:
    ; revenim la poziția inițială în șir
    pop esi
    ; avansăm la următorul caracter, ignorând delimitatorul
    inc esi
    ; reluăm căutarea de început de cuvânt (sărim peste delimitatori consecutivi)
    jmp .sari_delim

.nu_e_delim:
    pop esi
    ; salvăm începutul cuvântului
    mov [edi + ebx*4], esi

.copiaza:
    ; preluăm caracterul curent din șir
    mov al, [esi]
    ; verificăm dacă este terminator de șir (0)
    test al, al
    ; dacă este sfârșit de șir, mergem la .sfarsit_sir
    jz .sfarsit_sir

    ; salvăm poziția actuală a lui esi pe stivă
    push esi
    ; mergem la adresa delimitatorilor (spațiu alocat anterior: [esp + 4])
    lea esi, [esp + 4]

.verifica_sfarsit:
    ; preluăm caracterul curent din lista de delimitatori
    mov cl, [esi]
    ; verificăm dacă am ajuns la sfârșitul listei de delimitatori (0)
    test cl, cl
    ; dacă da, caracterul nu este un delimitator
    jz .nu_e_sfarsit
    ; comparăm caracterul din șir (al) cu delimitatorul (cl)
    cmp al, cl
    ; dacă se potrivește, am ajuns la sfârșitul cuvântului
    je .sfarsit_cuvant
    ; trecem la următorul caracter din lista de delimitatori
    inc esi
    ; continuăm verificarea
    jmp .verifica_sfarsit

.nu_e_sfarsit:
    ; restaurăm valoarea originală a lui esi
    pop esi
    ; avansăm la următorul caracter din șir
    inc esi
    ; continuăm copierea caracterelor
    jmp .copiaza

.sfarsit_cuvant:
    ; restaurăm poziția de început a cuvântului
    pop esi
    ; scriem terminatorul de șir '\0' (0) în locul delimitatorului
    mov byte [esi], 0
    ; trecem la caracterul următor pentru următorul cuvânt
    inc esi
    ; incrementăm contorul de cuvinte (ebx += 1)
    inc ebx
    ; reluăm bucla principală
    jmp .bucla_principala

.sfarsit_sir:
    ; punem terminatorul de șir '\0' în ultimul cuvânt
    mov byte [esi], 0
    ; incrementăm contorul de cuvinte pentru ultimul cuvânt
    inc ebx


.gata:
    ; eliberăm spațiul pentru delimitatori (8 bytes)
    add esp, 8
    pop edi
    pop esi
    pop ebx
    leave
    ret

; int compare_words(const void *a, const void *b)
; compară după lungime, apoi lexicografic
compare_words:
    ; Salvăm cadrul curent al stivei
    push ebp
    mov ebp, esp
    ; Salvăm registrele care vor fi folosite
    push ebx
    push esi
    push edi

    ; eax = adresa lui a (pointer la pointer la string)
    mov eax, [ebp + 8]
    ; ebx = adresa lui b (pointer la pointer la string)
    mov ebx, [ebp + 12]
    ; dereferențiem a -> eax = pointer la stringul a
    mov eax, [eax]
    ; dereferențiem b -> ebx = pointer la stringul b
    mov ebx, [ebx]
    ; ecx = 0 (contor pentru lungimea lui a)
    xor ecx, ecx
.lungime_a:
    ; verificăm dacă am ajuns la sfârșitul șirului (terminatorul de șir '\0' = 0)
    cmp byte [eax + ecx], 0
    ; dacă e 0, am ajuns la sfârșit
    je .a_gata
    ; altfel, creștem contorul
    inc ecx
    ; și continuăm parcurgerea
    jmp .lungime_a
.a_gata:
    ; salvăm lungimea lui a în esi
    mov esi, ecx
    ; ecx = 0 (contor pentru lungimea lui b)
    xor ecx, ecx
.lungime_b:
    ; verificăm dacă am ajuns la sfârșitul șirului (terminatorul de șir '\0' = 0)
    cmp byte [ebx + ecx], 0
    ; dacă e 0, am ajuns la sfârșit
    je .b_gata 
    ; altfel, creștem contorul                  
    inc ecx
    ; și continuăm parcurgerea
    jmp .lungime_b
.b_gata:
    ; salvăm lungimea lui b în edi
    mov edi, ecx

    cmp esi, edi
    ; dacă a e mai scurt decât b -> return -1
    jl .mai_scurt
    ; dacă a e mai lung decât b -> return 1
    jg .mai_lung
    ; push(b) - al doilea parametru pentru strcmp
    push ebx
    ; push(a) - primul parametru pentru strcmp
    push eax
    call strcmp
    ; eliberăm cei 2 parametri de pe stivă (2 × 4 bytes = 8)
    add esp, 8
    jmp .final

.mai_scurt:
    ; returnăm -1 deoarece a < b (ca lungime)
    mov eax, -1
    jmp .final

.mai_lung:
    ; returnăm 1 deoarece a > b (ca lungime)
    mov eax, 1

.final:
    ; restaurăm registrele
    pop edi
    pop esi
    pop ebx
    leave
    ret