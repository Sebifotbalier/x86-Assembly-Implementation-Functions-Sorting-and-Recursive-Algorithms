README - Tema 3 PCLP2
Nume: Sebastian Moraru  
Grupa: 313CC

Fisiere si functionalitati

`sortari.asm` – Sortarea unei liste simplu inlantuite

- Functie implementata: `struct node* sort(int n, struct node* node)`
- Se primeste un vector de `n` noduri (nu o lista deja inlantuita).
- Se creeaza un vector auxiliar `val_to_nod` (pe stiva) de dimensiune `n+1` pentru a retine adresele nodurilor dupa valoarea lor `val` (presupuse unice si in intervalul [1, n]).
- Se reconstruieste lista legand nodurile in ordine crescatoare dupa valoarea `val`.

Registre folosite:
- `esi` – adresa de inceput a vectorului de noduri;
- `edi` – baza vectorului auxiliar;
- `ebx`, `ecx`, `edx` – contori;
- `eax` – folosit pentru a retine `val` si a returna rezultatul.

Decizii importante:
- Vectorul auxiliar este alocat temporar pe stiva pentru a evita folosirea `malloc`.
- Nodurile invalide (cu valori in afara [1, n]) sunt ignorate.
- `eax` va retine adresa nodului cu cea mai mica valoare – adica inceputul listei sortate.

`operatii.asm` – Procesarea sirurilor si sortare de cuvinte

`get_words(char *s, char words, int number_of_words)`
- Desparte un string in cuvinte folosind delimitatori (`' '`, `','`, `'.'`, `'\n'`).
- Adresele inceputurilor de cuvinte sunt salvate in vectorul `words`.
- inlocuieste delimitatorii cu `'\0'` pentru a separa cuvintele.

Registre folosite:  
- `esi` – pointer in string;
- `edi` – vectorul de cuvinte;
- `ebx`, `ecx`, `edx` – contori si lucratori temporari.

Abordare:
- Listele de delimitatori sunt stocate pe stiva;
- Verificarea se face caracter cu caracter;
- Cand se detecteaza un cuvant, se salveaza inceputul si se merge pana la urmatorul delimitator, unde se insereaza `\0`.

`sort(char words, int number_of_words, int size)`
- Foloseste `qsort` pentru a sorta cuvintele.
- Criteriul este: intai dupa lungime, apoi lexicografic (`strcmp`).

Functie auxiliara: `compare_words`
- Primeste doi pointeri la pointeri la stringuri (`const void *a, const void *b`);
- Masoara lungimile cuvintelor;
- Daca sunt egale, se foloseste `strcmp`.

Registre folosite:  
- `eax`, `ebx` – adresele sirurilor;
- `esi`, `edi` – lungimile sirurilor.

Observatie:
- A fost esentiala respectarea semnaturii cerute de `qsort` si salvarea/recuperarea corecta a parametrilor.

`kfib.asm` – K-Fibonacci generalizat

- Functie implementata: `int kfib(int n, int k)`
- Cazuri:
  - daca `n < k` → 0
  - daca `n == k` → 1
  - altfel: se aduna `kfib(n-1)` + `kfib(n-2)` + ... + `kfib(n-k)`

Registre folosite:
- `edx` – n;
- `ebx` – k;
- `ecx` – contor bucla (1..k);
- `esi` – suma acumulata;
- `eax` – folosit pentru fiecare rezultat partial returnat de apeluri recursive.

Observatii:
- Fiecare apel recursiv are nevoie de salvarea stivei;
- Parametrii sunt pusi pe stiva in ordine inversa (k, apoi n-i).

`composite_palindrome.asm` – Palindrom compus maxim

- Functie implementata: `char* composite_palindrome(char strs, int len)`
- Se genereaza toate subseturile de cuvinte (folosind masti binare).
- Fiecare subset este concatenat intr-un buffer temporar.
- Daca rezultatul este palindrom (`check_palindrome`), se compara cu cel mai bun rezultat gasit:
  - Se pastreaza cel mai lung;
  - Daca sunt egale ca lungime, se alege lexicografic minimul (cu `strcmp`).

Structura interna:
- `current_buf` – buffer temporar pentru concatenare;
- `best_buf` – bufferul cu rezultatul final (returnat);
- `check_palindrome` parcurge caracterele din ambele capete si verifica daca stringul e palindrom.

Registre folosite extensiv:
- `esi`, `edi` – pointeri sursa si destinatie;
- `eax`, `ebx`, `ecx`, `edx` – indexari, calcule de masca, lungimi, etc.

Provocari si decizii:
- Subseturile sunt generate prin parcurgerea intregii mase de `2^n` combinatii;
- `malloc` este folosit pentru alocarea dinamica a bufferelor;
- `strcmp` este invocat pentru comparatii lexicografice directe in Assembly.


