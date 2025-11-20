section .text
global kfib

kfib:
    ; create a new stack frame
    enter 0, 0
    xor eax, eax

    ; Salvăm registrele callee-saved
    ; vom folosi ebx pentru K
    push ebx
    ; ecx = contor pentru bucla de la 1 la K
    push ecx
    ; edx = n
    push edx
    ; esi = suma totală acumulată
    push esi

    ; Parametrii transmiși: [ebp+8] = n, [ebp+12] = K
    ; edx ← n (poziția în șir)
    mov edx, [ebp+8]
    ; ebx ← K (număr de termeni anteriori de adunat)
    mov ebx, [ebp+12]

    ; Caz de bază 1: dacă n < K → returnăm 0
    cmp edx, ebx
    jl .ret_zero

    ; Caz de bază 2: dacă n == K → returnăm 1
    je .ret_one

    ; Caz recursiv: kfib(n) = kfib(n-1) + kfib(n-2) + ... + kfib(n-K)
    ; inițializăm suma totală la 0
    xor esi, esi
    ; pornim de la i = 1
    mov ecx, 1

.bucla_suma:
    ; Verificăm dacă i > K
    cmp ecx, ebx
    jg .gata

    ; Calculăm kfib(n - i)
    ; eax ← n
    mov eax, edx
    ; eax ← n - i
    sub eax, ecx

    ; Pregătim parametrii pentru apel recursiv: kfib(n - i, K)
    ; push K
    push ebx
    ; push n - i
    push eax
    call kfib
    ; curățăm parametrii de pe stivă
    add esp, 8

    ; Adăugăm rezultatul în suma totală
    ; esi ← esi + kfib(n - i)
    add esi, eax

    ; i++
    inc ecx
    jmp .bucla_suma

.ret_zero:
    ; eax = 0 (returnăm 0)
    xor eax, eax
    jmp .sfarsit

.ret_one:
    ; returnăm 1
    mov eax, 1
    jmp .sfarsit

.gata:
    ; Suma calculată este deja în esi → punem în eax pentru return
    mov eax, esi

.sfarsit:
    ; Restaurăm registrele salvate
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret


