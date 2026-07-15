ljmp start 

LCDstatus equ 0FF2EH		 ; adres do odczytu gotowosci LCD  
LCDcontrol equ 0FF2CH 	; adres do podania bajtu sterujacego LCD  
LCDdataWR equ 0FF2DH 	; adres do podania kodu ASCII na LCD 

RTCxs equ 0FF00H 	; seconds  
RTCsx equ 0FF01H  
RTCxm equ 0FF02H 	; minutes  
RTCmx equ 0FF03H  
RTCxh equ 0FF04H 	; hours  
RTChx equ 0FF05H  
RTCxd equ 0FF06H 	; day  
RTCdx equ 0FF07H  
RTCxn equ 0FF08H	 ; month  
RTCnx equ 0FF09H  
RTCxy equ 0FF0AH 	; year  
RTCyx equ 0FF0BH  
RTCdw equ 0FF0CH 	; day of week  
RTCpf equ 0FF0FH 

// bajty sterujace LCD, inne dostepne w opisie LCD na stronie WWW  
#define HOME 0x80 // put cursor to second line  
#define INITDISP 0x38 // LCD init (8-bit mode)  
#define HOM2 0xc0 // put cursor to second line  
#define LCDON 0x0e // LCD nn, cursor off, blinking off  
#define CLEAR 0x01 // LCD display clear 


org 0100H  

Czas: 		db "12:40:59" 					;podawana godzina 
Dzien: 		db "30:01:2022*3" 				;podawany dzień 
Month: 		db "JanFebMarAprMayJunJulAugSepOctNovDec" 	;lista wszystkich miesiecy 
Week: 		db "SunMonTueWedThuFriSat" 			;lista wszystkich dni tygodnia 
TwentyH: 		db "2" 					;do wyświetlania roku 
TwentyL: 		db "0"					;do wyświetlania roku 


// macro do wprowadzenia bajtu sterujacego na LCD  
LCDcntrlWR MACRO x 		; x – parametr wywolania macra – bajt sterujacy  
LOCAL loop 			; LOCAL oznacza ze etykieta loop moze sie powtórzyc w   programie  

loop: MOV DPTR,#LCDstatus 	; DPTR zaladowany adresem statusu  
MOVX A,@DPTR 		; pobranie bajtu z biezacym statusem LCD  
JB ACC.7,loop 		; testowanie najstarszego bitu akumulatora ; – wskazuje gotowosc LCD  
MOV DPTR,#LCDcontrol 	; DPTR zaladowany adresem do podania bajtu sterujacego  
MOV A, x 		; do akumulatora trafia argument wywolania macra–bajt sterujacy  
MOVX @DPTR,A 	; bajt sterujacy podany do LCD – zadana akcja widoczna na LCD 	 
ENDM 



// macro do wypisania znaku ASCII na LCD, znak ASCII przed wywolaniem macra ma byc w A  
LCDcharWR MACRO  
LOCAL tutu 		; LOCAL oznacza ze etykieta tutu moze sie powtórzyc w programie  
PUSH ACC 		; odlozenie biezacej zawartosci akumulatora na stos  

tutu: MOV DPTR,#LCDstatus 		; DPTR zaladowany adresem statusu  
MOVX A,@DPTR 			; pobranie bajtu z biezacym statusem LCD  
JB ACC.7,tutu 		; testowanie najstarszego bitu akumulatora ; – wskazuje gotowosc LCD  
MOV DPTR,#LCDdataWR 	; DPTR zaladowany adresem do podania bajtu sterujacego 	 
POP ACC 			; w akumulatorze ponownie kod ASCII znaku na LCD  
MOVX @DPTR,A 		; kod ASCII podany do LCD – znak widoczny na LCD  
ENDM 
 

// macro do inicjalizacji wyswietlacza – bez parametrów  
init_LCD MACRO  
LCDcntrlWR #INITDISP 	; wywolanie macra LCDcntrlWR – inicjalizacja LCD  
LCDcntrlWR #CLEAR 		; wywolanie macra LCDcntrlWR – czyszczenie LCD  
LCDcntrlWR #LCDON 		; wywolanie macra LCDcntrlWR – konfiguracja kursora  
ENDM 

 
// macro do wypisywania polowki wskazania pozycji czasu lub daty  
disp_nibble MACRO  
movx A,@DPTR  
anl A,#0Fh 		; select 4-bits  
orl A,#30H 		; change to ASCII  
call putcharLCD 	; wywołanie procedury putcharLCD 
ENDM 
 

// funkcja wypisywania znaku na LCD  
putcharLCD:  
LCDcharWR 	; wywołanie funkcji LCDcharWR 
Ret		;wyjście 


// wypisywanie czasu  
disp_time:  
LCDcntrlWR #HOME 	; ustawienie na 1 linii wyświetlacza 
mov DPTR,#RTChx 	; pobieranie godziny z RTC (higher nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 
mov DPTR,#RTCxh 	; pobranie godziny z RTC (lower nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 


mov A,#':' 		;załadowanie znaku „:” 
call putcharLCD 	;wywołanie procedury pytcharLCD 

mov DPTR,#RTCmx 	; pobranie minut z RTC (higher nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 
mov DPTR,#RTCxm 	; pobranie minut z RTC (lower nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 


mov A,#':' 	;załadowanie znaku „:” 
call putcharLCD; 	;wywołanie procedury pytcharLCD 


mov DPTR,#RTCsx 	; pobranie sekund z  RTC (higher nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 
mov DPTR,#RTCxs 	; pobranie sekund z RTC (lower nibble)  
disp_nibble 		; wywołanie procedury disp_nibble 
RET			;wyjście 

week_word:  
mov DPTR,#RTCdw  	; pobierz dzień tygodnia z RTC  
movx a, @DPTR 	;wczytanie do a wartości spod adresu wskazywanego przez dptr 
anl a, #0FH 		; logiczne and a oraz Fh 
mov b, #03 		; wczytanie do b wartości 3 
mul ab 			; mnożenie a i b 
mov r7,a 		; wynik mnożenia zapisane do r7 
mov DPTR,#Week 	; załadowanie do dptr adres tablicy dni tygodnia 
movc a,@a+dptr	; ładuje do a wartość spod adresu a+dptr	 
push dph 		; załadowanie na stos dph 
push dpl 		; załadowanie na stos dpl 
acall putcharLCD 	; wywołanie procedury putcharLCD 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

mov a,r7 		; załadowanie do akumulatora wartości spod r7 
movc a,@a+dptr 	; ładuje do a wartość spod adresu a+dptr 
push dph 		; załadowanie na stos dph 
push dpl 		; załadowanie na stos dpl 
acall putcharLCD 	; wywołanie procedury putcharLCD 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

mov a,r7 		; załadowanie do akumulatora wartości spod r7 
movc a,@a+dptr 	; ładuje do a wartość spod adresu a+dptr 
acall putcharLCD 	; wywołanie procedury putcharLCD 
ret			; wyjście 

month_word:  
mov DPTR,#RTCnx 	; pobranie miesiąca z RTC (higher nibble)  
movx a, @DPTR 	;wczytanie do a wartości spod adresu wskazywanego przez dptr 
anl a, #0FH 		; logiczne and a oraz Fh 
mov b, #10 		; wczytanie do b wartości 10 
mul ab 			; mnożenie a i b 
mov r7,a 		; wynik mnożenia zapisane do r7 
mov DPTR,#RTCxn 	; pobranie miesiąca z RTC (lower nibble)  
movx a, @DPTR 	; ładuje do a wartość spod adresu dptr	 
anl a, #0FH 		; logiczne and a oraz Fh 
add a,r7 		; dodanie wartości r7 do a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #01 		; odjęcie od a wartości 1 
mov b, #03 		; załadowanie wartości 3 do b 
mul ab 			; mnożenie a i b 
mov r7,a 		; załadowanie do r7 wyniku mnożenia 
mov DPTR,#Month	 ; załadowanie do dptr adres tablicy miesięcy 
movc a,@a+dptr 	; ładuje do a wartość spod adresu a+dptr 
push dph 		; załadowanie na stos dph 
push dpl 		; załadowanie na stos dpl 
acall putcharLCD 	; wywołanie procedury putcharLCD 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

mov a,r7 		; załadowanie do akumulatora wartości spod r7 
movc a,@a+dptr 	; ładuje do a wartość spod adresu a+dptr 
push dph 		; załadowanie na stos dph 
push dpl 		; załadowanie na stos dpl 
acall putcharLCD 	; wywołanie procedury putcharLCD 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

mov a,r7 		; załadowanie do akumulatora wartości spod r7 
movc a,@a+dptr 	; ładuje do a wartość spod adresu a+dptr 
acall putcharLCD 	; wywołanie procedury putcharLCD 
ret			; wyjście 


// wypisywanie daty  
disp_date:  
LCDcntrlWR #HOM2 		;ustawienie kursora na drugiej linii 
mov DPTR,#RTCdx 		; pobranie dnia z RTC (higher nibble)  
disp_nibble 			; wywołanie procedury disp_nibble 
mov DPTR,#RTCxd 		; pobranie dnia z RTC (lower nibble)  
disp_nibble 			; wywołanie procedury disp_nibble 
mov A,#'-' 			; załadowanie separatora „-„ do akumulatora 
call putcharLCD 		; wywołanie procedury putcharLCD 
acall month_word 		; wywołanie procedury month_word (miesiąc słownie) 
	mov A,#'-' 			; załadowanie separatora „-„ do akumulatora 
	call putcharLCD; 		; wywołanie procedury putcharLCD 
	clr a 				; czyszczenie akumulatora 
	 
	mov DPTR,#TwentyH 		; załadowanie do dprt adresu pierwszej liczby roku 
	movc a,@a+dptr 		; ładuje do a wartość spod adresu a+dptr 
	call putcharLCD; 		; wywołanie procedury putcharLCD 
	mov DPTR,#TwentyL 		; załadowanie do dprt adresu drugiej liczby roku 
	clr a 				; czyszczenie akumulatora 
	movc a,@a+dptr 		; ładuje do a wartość spod adresu a+dptr 
	call putcharLCD; 		; wywołanie procedury putcharLCD 
	mov DPTR,#RTCyx 		; pobranie roku z RTC (higher nibble)  
	disp_nibble 			; wywołanie procedury disp_nibble 
	mov DPTR,#RTCxy 		; pobranie roku z RTC (lower nibble)  
	disp_nibble 			; wywołanie procedury disp_nibble 
	mov A,#" " 			; załadowanie do akumulatora separatora ” „ 
	call putcharLCD; 		; wywołanie procedury putcharLCD 
	acall week_word 	     ; wywołanie procedury week_word (dzień tygodnia słownie) 
	RET 				;wyjście  

 

// inicjalizacja czasu  
czas_start:  
mov DPTR, #RTCpf 	; 24h zegar  
movx a, @DPTR 	;wczytanie do a wartości spod adresu wskazywanego przez dptr  
orl a, #04H 		; logiczne or a i wartości 4 
movx @DPTR, a 	; wczytanie a do dptr 

clr c 			; czyszczenie c 
clr a 			; czyszczenie akumulatora 
mov dptr, #Czas 	; załadowanie do dprt adresu podanego czasu 
movc a, @a+dptr 	; dziesiatki godzin  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  
mov dptr, #RTChx 	; załadowanie do dptr godziny (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 
pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; ładuje do a wartość spod adresu a+dptr 
subb a, #30h 		; odjęcie od a wartości 30 
push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  
mov dptr, #RTCxh 	; załadowanie do dptr godziny (lower nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; ładuje do a wartość spod adresu a+dptr 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; dziesiatki minut  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCmx 	; załadowanie do dptr minut (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; jednosci minut  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		; załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCxm 	; załadowanie do dptr minut (lower nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; separator movc a, @a+dptr ; separator  
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; dziesiatki sekund  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		; załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCsx 	; załadowanie do dptr sekund (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; jednosci sekund  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		; załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCxs 	; załadowanie do dptr sekund (lower nibble) 

movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
ret			; wyjście 

  

// inicjalizacja daty  

data_start:  
clr c 			; czyszczenie c 
clr a 			; czyszczenie akumulatora 
mov dptr, #Dzien 	; załadowanie do dptr adres dnia 
movc a, @a+dptr	 ; dziesiatki dni  
subb a, #30h 		; odjęcie od a wartości 30 
push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  
mov dptr, #RTCdx 	; załadowanie do dptr dnia (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 
pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a			; czyszczenie akumulatora 
movc a, @a+dptr 	; jednosci dni  
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCxd 	; załadowanie do dptr dnia (lower nibble) 

movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; separator 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; dziesiatki miesiaca 
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCnx	; załadowanie do dptr miesiąca (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; jednosci miesiaca 
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCxn	; załadowanie do dptr miesiąca (lower nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; separator 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr	 ; cyfra tysiecy roku 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; cyfra setek roku 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; dziesiatki roku 
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCyx	; załadowanie do dptr roku (higher nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 

clr a 			; czyszczenie akumulatora 

movc a, @a+dptr 	; jednosci roku 
subb a, #30h 		; odjęcie od a wartości 30 

push dph		;załadowanie na stos dph 
push dpl		; załadowanie na stos dpl  

mov dptr, #RTCxy	; załadowanie do dptr roku (lower nibble) 
movx @dptr, a 		; wczytanie a do dptr 

pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
movc a, @a+dptr 	; separator 
inc dptr			; inkrementacja dptr 
clr a			; czyszczenie akumulatora 
movc a, @a+dptr 	; dzien tygodnia 
subb a, #30h		; odjęcie od a wartości 30 
push dph		; załadowanie na stos dph 
push dpl		; załadowanie na stos dpl 
mov dptr, #RTCdw	; załadowanie do dptr adres dnia tygodnia 
movx @dptr, a		; wczytanie a do dptr 
pop dpl			; zdjęcie ze stosu dpl 
pop dph		; zdjęcie ze stosu dph 
ret			; wyjście 
sprawdz_czas:  
clr a 			; czyszczenie akumulatora 
mov dptr, #RTChx 	; dziesiatki godzin  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
mov b, #0AH 		; załadowanie do b wartości Ah 
mul ab 			; mnożenie a i b 
mov r5, a 		; załadowanie do r5 wartości spod a 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCxh 	; jednosci godzin  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
add a, r5 		; załadowanie do a wartości z r5 
clr c 			; czyszczenie c 
subb a, #24 		; odjecie od a wartości 24 (godziny) 
jc sprawdz_min 	; skok do sprwdz_min 
mov dptr, #RTChx 	; dziesiątki godzin 
clr a 			; czyszczenie akumulatora 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov dptr, #RTCxh 	; jedności godzin 
movx @dptr, a		; załadowanie do dprt wartości spod a 
 

sprawdz_minuty:  
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCmx 	; dziesiatki minut  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
mov b, #0AH 		; załadowanie do b wartości Ah 
mul ab 			; mnożenie a i b 
mov r5, a 		; załadowanie do r5 wartości spod a 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCxm 	; jednosci minut  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
add a, r5 		; załadowanie do a wartości z r5 
clr c 			; czyszczenie c 
subb a, #60 		; odjęcie od a wartości 60 (minuty) 
jc sprawdz_sek 		; skok do sprawdz_sek 
mov dptr, #RTChx 	; dziesiątki godzin 
clr a 			; czyszczenie akumulatora 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov dptr, #RTCxh 	;jedności godzin 
movx @dptr, a		; załadowanie do dprt wartości spod a 


sprawdz_sekundy:  
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCsx 	; dziesiatki sekund  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
mov b, #0AH 		; załadowanie do b wartości Ah 
mul ab 			; mnożenie a i b 
mov r5, a 		; załadowanie do r5 wartości spod a 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCxs 	; jednosci sekund  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
add a, r5 		; załadowanie do a wartości z r5 
clr c 			; czyszczenie c 
subb a, #60 		; odjęcie od a wartości 60 (sekundy) 
jc sprawdz_mies 	; skok do sprawdz_mies 
mov dptr, #RTChx 	; dziesiątki godzin 
clr a 			; czyszczenie akumulatora 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov dptr, #RTCxh	; jedności godzin 
movx @dptr, a		; załadowanie do dprt wartości spod a 

 

sprawdz_miesiace:  
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCnx 	; dziesiatki miesiecy  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
mov b, #0AH 		; załadowanie do b wartości Ah 
mul ab 			; mnożenie a i b 
mov r5, a 		; załadowanie do r5 wartości spod a 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCxn	 ; jednosci miesiecy  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
add a, r5 		; dodanie do a wartości z r5 
mov r6, a 		; załadowanie do r6 wartości spod a 
jz mies 			; skok jeśli zero do mies 
clr c 			; czyszczenie c 
subb a, #13 		; odjęcie od a wartości 13 
jc sprawdz_dni		; skok do sprawdz_dni 



miesiace: 	; jeśli podano zły miesiąc do ustawi tą wartość na 1 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCnx 	; załadowanie do dptr wartość dziesiętną miesiąca 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov dptr, #RTCxn 	; załadowanie do dptr wartości jedności miesiąca 
mov a, #1 		; załadowanie do a wartości 1 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov r6, a		; załadowanie do r6 wartości spod a 
 

sprawdz_dni:  
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCdx	 ; dziesiatki dni  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
mov b, #0AH 		; załadowanie do b wartości Ah 
mul ab 			; mnożenie a i b 
mov r5, a 		; załadowanie do r5 wartości spod a 
inc dptr 		; inkrementacja dptr 
clr a 			; czyszczenie akumulatora 
mov dptr, #RTCxd	 ; jednosci dni  
movx a, @dptr 		; załadowanie do a wartości spod dptr 
anl a, #0FH 		; and logiczne a i Fh 
add a, r5 		; dodanie do a wartości z r5 
mov r6, a 		;załadowanie do r6 wartości spod a 
jz dni 			; skok jeśli było zero do dni 
clr c 			; czyszczenie c 
subb a, #32		; odjęcie od a wartości 32 ( czy nie przekroczono maxymalnej liczby dni w miesiącu 
jc skok1		; skok do skok1 


dni: 	;gdy podano zły dzień to ustawi tę wartość na 1 
clr a			; czyszczenie akumulatora 
mov dptr, #RTCdx 	; załadowanie do dptr wartość dziesiętną dni 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov dptr, #RTCxd 	; załadowanie do dptr wartości jedności dni 
mov a, #1 		; załadowanie do a wartości 1 
movx @dptr, a 		; załadowanie do dprt wartości spod a 
mov r6, a		; załadowanie do r6 wartości spod a 

skok1: ret			;wyjście 

 
; program glówny  
start:  
init_LCD			;inicjalizacja LCD 
acall czas_start			; wywołanie startu czasu 
acall data_start			; wywołanie daty 
acall sprawdz_czas			; wywołanie sprawdzenia czasu
  

czas_plynie:  
acall disp_time 			; wywołanie wyświetlenia czasu 
acall disp_date 			; wywołanie wyświetlenia daty 
sjmp czas_plynie 		; skok do czas_płynie 

NOP			; 3 płotki kontrolne, takie że, jeśli przez nie przeskoczy to 
NOP			; wpadnie do nieskończonej pętli 
NOP 
JMP $			;nieskończona pętla 
end start		; koniec programu 
