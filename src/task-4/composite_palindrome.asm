section .text
global check_palindrome
global composite_palindrome

extern malloc
extern free
extern strcmp
extern strlen
check_palindrome:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    ; Salvăm registrele folosite
    push ebx
    push esi
    push edi
    ; esi = adresa șirului
    mov esi, [ebp+8]
    ; ecx = lungimea șirului
    mov ecx, [ebp+12]
    test ecx, ecx
    ; dacă len == 0 → considerăm palindrom
    jz .este_palindrom

    ; edi = pointer spre începutul șirului
    mov edi, esi
    add esi, ecx
    ; esi = pointer spre ultimul caracter
    dec esi

.comparare_caractere:
    mov al, [edi]
    cmp al, [esi]
    ; dacă literele nu sunt egale → nu e palindrom
    jne .nu_e_palindrom
    inc edi
    dec esi
    ; continuă până ce pointerii se intersectează
    cmp edi, esi
    jl .comparare_caractere

.este_palindrom:
    ; dacă am trecut de buclă → este palindrom
    mov eax, 1
    jmp .sfarsit

.nu_e_palindrom:
    ; dacă s-a găsit o neconcordanță → return 0
    xor eax, eax

.sfarsit:
    pop edi
    pop esi
    pop ebx
    leave
    ret

composite_palindrome:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax
    ; 64 = spațiu pentru variabile locale pe stivă
    sub esp, 64
    push esi
    push edi
    push ebx

    ; esi ← strs (vectorul de cuvinte)
    mov esi, [ebp+8]
    ; edi ← len (număr de cuvinte)
    mov edi, [ebp+12]
    ; salvăm strs în [ebp-4]
    mov [ebp-4], esi
    ; salvăm len în [ebp-8]
    mov [ebp-8], edi

    xor eax, eax
    xor ebx, ebx

.calc_lungime:
    ; dacă ebx >= len, ieșim din buclă
    cmp ebx, edi
    jge .aloca_buffere

    ; vectorul strs
    mov esi, [ebp-4]
    ; adresa cuvântului strs[ebx]
    mov esi, [esi + ebx*4]
    push esi
    call strlen
    ; curățăm 4 bytes de pe stivă (un argument)
    add esp, 4
    ; acumulăm totalul în [ebp-40]
    add [ebp-40], eax
    inc ebx
    jmp .calc_lungime

.aloca_buffere:
    ; +1 pentru terminatorul NULL
    mov eax, [ebp-40]
    ; Adăugăm 1 pentru terminatorul NULL '\0'
    add eax, 1
    ; Stocăm dimensiunea totală a bufferului
    mov [ebp-40], eax

    ; alocăm buffer pentru concatenarea curentă
    push eax
    call malloc
    ; Revenim în starea stivei după malloc (1 parametru → 4 bytes)
    add esp, 4
    ; current_buf
    mov [ebp-12], eax

    ; Pregătim alocarea celui mai bun buffer (best_buf)
    push dword [ebp-40]
    call malloc
    ; Revenim în stiva după push anterior
    add esp, 4
    ; best_buf
    mov [ebp-16], eax
    ; inițializare: string gol
    mov byte [eax], 0

    ; best_len = 0
    mov dword [ebp-20], 0
    ; masca inițială este 1
    mov dword [ebp-24], 1

.bucla_masti:
    ; masca curentă
    mov eax, [ebp-24]
    ; len
    mov ecx, [ebp-8]
    ; 2^len = număr total de subseturi
    mov ebx, 1
    shl ebx, cl
    ; dacă am terminat toate măștile → ieșim
    cmp eax, ebx
    jge .final_masti

    ; current_ptr ← început buffer
    mov edi, [ebp-12]
    ; Inițializăm current_ptr cu începutul lui current_buf
    mov [ebp-28], edi
    ; inițializare string gol
    mov byte [edi], 0
    ; current_len = 0
    mov dword [ebp-32], 0

    ; ebx ← index cuvânt
    xor ebx, ebx

.bucla_cuvinte:
    ; dacă am parcurs toate cuvintele
    cmp ebx, [ebp-8]
    jge .verifica_palindrom

    ; eax ← 2^ebx
    mov eax, 1
    mov ecx, ebx
    shl eax, cl
    ; dacă bitul e setat → includem
    test eax, [ebp-24]
    jz .urmatorul

    ; Reaccesăm vectorul de șiruri de la ebp-4
    mov esi, [ebp-4]
    ; Selectăm al ebx-lea cuvânt (strs[ebx])
    mov eax, [esi + ebx*4]
    push eax
    call strlen
    ; Revenim în stiva după apelul strlen
    add esp, 4
    ; word_len
    mov [ebp-36], eax
    ; eax = începutul bufferului curent
    mov eax, [ebp-32]
    ; adunăm lungimea noului cuvânt
    add eax, [ebp-36]
    ; dacă depășește dimensiunea → skip
    cmp eax, [ebp-40]
    jge .urmatorul

    ; lungimea noului cuvânt
    mov ecx, [ebp-36]
    ; adresa vectorului de șiruri
    mov esi, [ebp-4]
    ; obținem adresa cuvântului curent: strs[ebx]
    mov esi, [esi + ebx*4]
    ; current_ptr ← bufferul temporar
    mov edi, [ebp-28]
    cld
    rep movsb
    ; actualizăm current_ptr cu offsetul curent
    mov eax, [ebp-28]
    ; adăugăm lungimea cuvântului curent
    add eax, [ebp-36]
    ; salvăm noua poziție pentru current_ptr
    mov [ebp-28], eax
    ; adăugăm lungimea la lungimea totală
    mov eax, [ebp-36]
    ; adăugăm lungimea la current_len
    add [ebp-32], eax

.urmatorul:
    inc ebx
    jmp .bucla_cuvinte

.verifica_palindrom:
    ; adăugăm terminator '\0'
    mov edi, [ebp-28]
    ; terminator de șir
    mov byte [edi], 0

    ; push lungime curentă
    push dword [ebp-32]
    ; push buffer curent
    push dword [ebp-12]
    call check_palindrome
    ; curățăm cei 2 parametri ai apelului
    add esp, 8
    test eax, eax
    ; dacă nu e palindrom → continuăm
    jz .urm_masca

    ; mutăm rezultatul în eax pentru comparație
    mov eax, [ebp-32]
    ; comparăm cu lungimea maximă găsită până acum
    cmp eax, [ebp-20]
    jl .urm_masca
    jg .copiere_best
    ; push best_buf
    push dword [ebp-16]
    ; push best_len
    push dword [ebp-12]
    call strcmp
    ; curățăm stiva
    add esp, 8
    test eax, eax
    jge .urm_masca

.copiere_best:
    ; salvăm noua lungime maximă
    mov eax, [ebp-32]
    ; actualizăm best_len cu current_len
    mov [ebp-20], eax

    ; +1 pentru '\0'
    inc eax
    ; nu depășim bufferul
    cmp eax, [ebp-40]
    jg .urm_masca

    mov ecx, eax
    ; sursa = current_buf
    mov esi, [ebp-12]
    ; destinația = best_buf
    mov edi, [ebp-16]
    cld
    rep movsb

.urm_masca:
    ; incrementăm masca (următorul subset)
    inc dword [ebp-24]
    jmp .bucla_masti

.final_masti:
    ; eliberăm current_buf
    push dword [ebp-12]
    call free
    ; revenim în stivă după free
    add esp, 4
    ; returnăm best_buf
    mov eax, [ebp-16]
    ; eliberăm cei 64 bytes alocați pe stivă
    add esp, 64
    pop ebx
    pop edi
    pop esi
    leave
    ret

