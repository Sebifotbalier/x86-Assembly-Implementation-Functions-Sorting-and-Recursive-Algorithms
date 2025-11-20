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
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    ; Salvăm registrele folosite
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ; ecx = n (numărul de noduri)
    mov ecx, [ebp + 8]

    ; esi = adresa de început a vectorului de noduri
    mov esi, [ebp + 12]

    ; dacă n <= 0, ieșim direct
    test ecx, ecx
    jle .finalizare

    ; ebx = n
    mov ebx, ecx

    ; incrementăm pentru a aloca spațiu pentru (n+1) elemente
    inc ebx

    ; multiplicăm cu 4 deoarece fiecare element e un pointer (4 bytes)
    shl ebx, 2

    ; alocăm spațiu pentru vectorul auxiliar val_to_nod[n+1] pe stivă
    sub esp, ebx

    ; edi = baza vectorului val_to_nod
    mov edi, esp

    ; edx = index curent pentru inițializarea vectorului
    xor edx, edx

.init_vector:
    ; Inițializăm val_to_nod[edx] = NULL
    cmp edx, ecx
    jg .mapare_noduri
    ; inițializare: val_to_nod[edx] = NULL (echivalent cu 0)
    mov dword [edi + edx*4], 0
    ; val_to_nod[edx] = NULL (0), fiecare element este pe 4 bytes (pointer)
    mov dword [edi + edx*4], 0
    inc edx
    jmp .init_vector

.mapare_noduri:
    ; ebx = index pentru iterarea vectorului de noduri
    xor ebx, ebx

.bucla_mapare:
    cmp ebx, ecx
    jge .legare_noduri

    ; edx = adresa nodului curent: &noduri[i] = noduri + i * sizeof(node)
    mov edx, ebx

    ; fiecare nod are 2 câmpuri: int (4 bytes) + pointer (4 bytes) = 8 bytes
    shl edx, 3
    add edx, esi

    ; eax = valoarea nodului curent
    mov eax, [edx]

    ; verificăm dacă valoarea e între 1 și n
    cmp eax, 1
    jl .urmatorul_nod
    cmp eax, ecx
    jg .urmatorul_nod

    ; salvăm adresa nodului în val_to_nod[val]
    mov [edi + eax*4], edx

.urmatorul_nod:
    inc ebx
    jmp .bucla_mapare

.legare_noduri:
    ; edx = capul listei (head = NULL)
    xor edx, edx

    ; ebx = nodul anterior (prev = NULL)
    xor ebx, ebx

    ; eax = valoarea curentă de legat
    mov eax, 1

.bucla_legare:
    cmp eax, ecx
    jg .elibereaza_vector

    ; esi = val_to_nod[val]
    mov esi, [edi + eax*4]

    ; dacă nu există nod cu acea valoare, mergem mai departe
    test esi, esi
    jz .next_valoare

    ; inițializăm next-ul nodului curent la NULL
    mov dword [esi + 4], 0

    ; dacă este primul nod valid, îl salvăm ca head
    test edx, edx
    jnz .nu_e_primul
    mov edx, esi

.nu_e_primul:
    ; dacă avem nod anterior, legăm anteriorul la curent
    test ebx, ebx
    jz .salveaza_prev
    ; [ebx + 4] accesează câmpul `.next` din structura node (offset de 4 bytes după val)
    mov [ebx + 4], esi

.salveaza_prev:
    ; prev = nod curent
    mov ebx, esi

.next_valoare:
    ; trecem la următoarea valoare
    inc eax
    jmp .bucla_legare

.elibereaza_vector:
    ; recalculez dimensiunea alocată pe stivă: (n+1)*4
    mov ebx, ecx
    inc ebx
    ; fiecare pointer are 4 bytes -> alocăm (n+1) * 4 bytes
    shl ebx, 2

    ; eliberez spațiul alocat pe stivă
    add esp, ebx

    ; returnez adresa capului listei sortate în eax
    mov eax, edx

.finalizare:
    ; Restaurăm registrele
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret

