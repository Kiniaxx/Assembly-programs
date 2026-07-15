ljmp start  

P5 equ 0F8H			;portem 5 będziemy wybierać wiersz 
P7 equ 0DBH			;portem 7 będziemy sprawdzać kolumny 


LCDstatus equ 0FF2EH   	 ; adres do odczytu gotowosci LCD 
LCDcontrol equ 0FF2CH	 ; adres do podania bajtu sterujacego LCD 
LCDdataWR equ 0FF2DH 	 ; adres do podania kodu ASCII na LCD 


// bajty sterujace LCD, inne dostepne w opisie LCD na stronie WWW 
#define HOME 0x80 		// ustawia kursor na pierwszą linię 
#define INITDISP 0x38 		// inicjalizajca LCD 
#define HOM2 0xc0		// ustawia kursor na drugą linię  
#define LCDON 0x0e	 	// LCD bez migającego kursora 
#define CLEAR 0x01 		// czyści wyświetlacz LCD 

 
// linie klawiatury - sterowanie na port P5  
#define LINE_1 0x7f 		// 0111 1111  
#define LINE_2 0xbf 		// 1011 1111  
#define LINE_3 0xdf 		// 1101 1111  
#define LINE_4 0xef 		// 1110 1111  
#define ALL_LINES 0x0f 	// 0000 1111 


ORG 000BH  			//obsluga przerwania  
MOV TH0, #3CH 		 	//przeladowanie  
MOV TL0, #0B0H  		//stalej timera na 50ms  
DEC R0 				// korekta licznika  
RETI 				//powrót z przerwania  

org 0100H  


// macro do wprowadzenia bajtu sterujacego na LCD 
LCDcntrlWR MACRO x 		; x – parametr wywolania macra – bajt sterujacy 
LOCAL loop 			; LOCAL oznacza ze etykieta loop moze sie powtórzyc w programie 
loop: MOV DPTR,#LCDstatus	 ; DPTR zaladowany adresem statusu 
MOVX A,@DPTR 		; pobranie bajtu z biezacym statusem LCD 
JB ACC.7,loop			 ; testowanie najstarszego bitu akumulatora 
; – wskazuje gotowosc LCD 
MOV DPTR,#LCDcontrol 	; DPTR zaladowany adresem do podania bajtu sterujacego 
MOV A, x			 ; do akumulatora trafia argument wywolania macra–bajt sterujacy 
MOVX @DPTR,A		 ; bajt sterujacy podany do LCD – zadana akcja widoczna na LCD 
ENDM 
 

// macro do wypisania znaku ASCII na LCD, znak ASCII przed wywolaniem macra ma byc w A 
LCDcharWR MACRO 
LOCAL tutu 			; LOCAL oznacza ze etykieta tutu moze sie powtórzyc w programie 
PUSH ACC 			; odlozenie biezacej zawartosci akumulatora na stos 
tutu: MOV DPTR,#LCDstatus 	; DPTR zaladowany adresem statusu 
MOVX A,@DPTR 		; pobranie bajtu z biezacym statusem LCD 
JB ACC.7,tutu 			; testowanie najstarszego bitu akumulatora 
; – wskazuje gotowosc LCD 
MOV DPTR,#LCDdataWR 	; DPTR zaladowany adresem do podania bajtu sterujacego 
POP ACC 			; w akumulatorze ponownie kod ASCII znaku na LCD 
MOVX @DPTR,A 		; kod ASCII podany do LCD – znak widoczny na LCD 
ENDM 


// macro do inicjalizacji wyswietlacza – bez parametrów 
init_LCD MACRO 
LCDcntrlWR #INITDISP 	; wywolanie macra LCDcntrlWR – inicjalizacja LCD 
LCDcntrlWR #CLEAR 		; wywolanie macra LCDcntrlWR – czyszczenie LCD 
LCDcntrlWR #LCDON		 ; wywolanie macra LCDcntrlWR – konfiguracja kursora 
ENDM 

 

// funkcja wypisania liczby dla potrzeb zegara  
putdigitLCD:  
mov b, #10 	; załadowanie wartości 10 do b 
div ab 				; uzyskanie cyfry dziesiatek  
add a, #30H 			;konwersja cyfry na kod ASCII  
acall putcharLCD 		; wywołanie putcharLCD 
mov a, b 			; ladowanie cyfry jednosci  
add a, #30H 			;konwersja na LCD  
acall putcharLCD 		; wywołanie putcharLCD 
ret 				;wyjście 


// funkcaj wypisywania znaku na LCD  
putcharLCD:  
LCDcharWR 			;wywołanie funkcji LCDcharWR 
ret				;wyjście 


// wyznaczanie biezacej wartosci zegara i jego wyswietlanie na LCD  
ZEGAR:  
INC R7 			; licznik sekund  
MOV A, R7 		; obsługa sekund  
CLR C 			; czyszczenie flagi przeniesienia 
SUBB A, #60 		; przepełnienie sekund  
JZ MINUTY 	;skok jeśli zero do minuty by zwiększyć ilość minut i wyzerować sekundy 
LCDcntrlWR #HOME 	; wyświetlenie całego zegara  
MOV A, R5 		; załadowanie godzin  
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R6		; załadowanie minut  
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R7 		; załadowanie sekund  
ACALL putdigitLCD 	; wywołanie putdigitLCD 
JMP FINAL		; skok do final 

 
MINUTY:  
MOV R7, #00H 		; zerowanie sekund  
INC R6 			; licznik minut  
MOV A, R6 		; obsluga minut  
CLR C 			;czyszczenie flagi przeniesienia 
SUBB A, #60		; sprawdzanie czy nastąpiło przepełnienie minut  
JZ GODZINY 	; skok jeśli zero, tzn skok do godziny jeśli było już 60 minut by je wyzerować i zwiększyć liczbę godzin 
LCDcntrlWR #HOME 	; wyswietlenie calego zegara  
MOV A, R5 		; załadowanie  godzin 
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R6 		; załadowanie minut 
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R7 		; załadowanie sekund 
ACALL putdigitLCD 	; wywołanie putdigitLCD 
JMP FINAL 		; skok do final 
 

GODZINY:  
MOV R6, #00H		 ; zerowanie minut  
INC R5 			; licznik godzin  
MOV A, R5 		; załadowanie godzin 
CLR C 			; czyszczenie flagi przeniesienia 
SUBB A, #24 		; przepelenienie godzin - doba  
JNZ EKRAN 		; skok jeśli nie zero do ekran 
MOV R5, #00H 		; jeśli było zero, tzn upłynęła doba - zerowanie godzin  
EKRAN: LCDcntrlWR #HOME	 ; wyswietlenie calego zegara  
MOV A, R5 		; załadowanie godzin  
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R6 		; minuty  
ACALL putdigitLCD 	; wywołanie putdigitLCD 
MOV A, #":" 		; separator  
ACALL putcharLCD 	; wywołanie putcharLCD 
MOV A, R7 		; sekundy  
ACALL putdigitLCD 	; wywołanie putdigitLCD 


FINAL:	 
RET 			;wyjście 
 

// program glówny  
START:  
init_LCD 		; inicjalizacja LCD 
mov r4, #0h 		; załadowanie do rejestru r4 wartości 0 
MOV TMOD, #01H 	; konfiguracja timera  
MOV TH0, #3CH 	; ladowanie  
MOV TL0, #0B0H 	; stalej timera na 50ms  
SETB TR0		 ; timer start  
MOV IE, #82H		 ; przerwania włącz  
MOV R5, #00H 		; inicjacja zegara na 00:00:00 
MOV R6, #00H  
MOV R7, #0FFH  
ACALL ZEGAR 		; wyswietlenie zainicjowanego zegara  
MOV A, #0FH 		;załadowanie wartości 0fh do akumulatora 
MOV P1, A 		; załadowanie wartości z akumulatora na port 1 
MOV R0, #20 		; ustawienie rejestru r0 na 20 


// pętla sprawdzająca naciśnięcie klawiszy 
CZEKAM:  
key_1:  
mov r1, #LINE_1 	; załadowanie adresu linii do rejestru r1 
mov a, r1 		; wczytanie do r1 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r1 		; logiczne and a oraz r1 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r1 		; odejmowanie od a r1 
jz key_2 		; jeśli było równe zero to skacze do key_2 

mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #7eh 		;odejmowanie od a wartości 7eh 
jnz key_2 		; skok do key_2 jeśli nie było równe zero 


MOV TH0, #3H  
MOV TL0, #0B0H  
SETB TR0		; timer start 
key_2:  
mov r1, #LINE_2 	;wczytanie adresu LINE_2 do r1 
mov a, r1 		; wczytanie do r1 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r1 		; logiczne and a oraz r1 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r1 		; odejmowanie od a r1 

 
jz key_3 		;skok do key_3 jeśli było zero 
 

mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #0beh 		; odejmowanie od a wartości 0beh 
jnz key_3 		; skok jeśli nie zero do key_3 
clr TR0 			;zatrzymanie timera 
jmp key_3		;skok do key_3 


pomocniczy_skok:		;pomocniczy skok dla skoku z funkcji pomiń 
ljmp czekam		;ponieważ czekam było poza jego zasięgiem  

key_3:  
mov r1, #LINE_3	 ; załadowanie adresu linii do rejestru r1 
mov a, r1 		; wczytanie do r1 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r1 		; logiczne and a oraz r1 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r1 		; odejmowanie od a r1 
jz key_4 		;skok jeśli zero do key_4 


mov a, r4 		;wczytanie do akumulatora a wartość z r4 
clr c 			;czyszczenie flagi przeniesienia  
subb a, r2 		;odejmowanie od a r2  
jz key_4 		;jeśli było równe zero to skacze do key_2 (wciśnięty ten sam)  
mov a, r2 		;wczytanie do akumulatora wartości z r2  
mov r4, a 		;wczytanie do r4 a wartość z a  
clr c 			;czyszczenie flagi przeniesienia  
mov a, r2 		;wczytanie do akumulatora wartości z r2  
subb a, #0FFH 		;odejmowanie od a wartość 0FF (255 dziesiętnie)  
jz clear_temp 		;jeśli było równe zero to skacze do clear_temp (jeśli puszczono)  


mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #0deh 		; odejmowanie od a wartości 0deh 
jnz key_4 		;jeśli nie zero to skok do key_4 


mov a, r5 		; wczytanie do akumulatora a wartość r5 (godziny) 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #23 	; odejmowanie od a wartości 23 by sprawdzić czy dodając godzinę osiągnęliśmy dobę 
jz dalej 			; jeśli zero skok do dalej (ustawienie godziny na 0) 

inc r5			; jeśli nie osiągnięto doby to zwiększ liczbę godzin 


key_4:  
mov r1, #LINE_4 	; załadowanie adresu linii do rejestru r1 
mov a, r1 		; wczytanie do r1 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r1 		; logiczne and a oraz r1 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r1 		; odejmowanie od a r1 
jz pomin 		;jeśli było zero to skok do pomin 


mov a, r4 		;wczytanie do akumulatora a wartość z r4  
clr c 			;czyszczenie flagi przeniesienia  
subb a, r2 		;odejmowanie od a r2  
jz pomin		;jeśli było równe zero to skacze do pomin  
mov a, r2 		;wczytanie do akumulatora wartości z r2  
mov r4, a 		;wczytanie do r5 a wartość z a  
clr c 			;czyszczenie flagi przeniesienia  
mov a, r2 		;wczytanie do akumulatora wartości z r2  
subb a, #0FFH 		;odejmowanie od a wartość 0FF (255 dziesiętnie)  
jz clear_temp 		;jeśli było równe zero to skacze do clear_temp  


mov a, r2 		;wczytanie do akumulatora wartości z r2  
clr c 			;czyszczenie flagi przeniesienia  
subb a, #0eeh 		;odejmowanie od a wartość 0ee 
jnz pomin 		; jeśli nie było zero to skok do pomin 

mov a, r5 		; wczytanie do akumulatora wartości z r5 (godziny) 
clr c 			; czyszczenie flagi przeniesienia 
subb a, #0 	; odejmowanie od a wartości 0 w celu sprawdzenia czy nie zmiejszyliśmy godziny do 0 (będziemy musieli godziny ustawić na 23) 
jz dalej2 		; jeśli było zero to skok do dalej2 (ustawienie godziny na 23)
 
dec r5 			; zmniejszenie liczby godzin 

jmp pomin 		;skok do pomin 

pomin:  
MOV A, R0 			; czekam na timer  
JNZ pomocniczy_skok 		; mierzy łączny czas 1s  
MOV R0, #20 	; po zgłoszeniu przerwania - ustawiam na nowo licznik odmierzeń 20 x 50ms  
ACALL ZEGAR 		; uruchomienie procedury obsługi i wyświetlenia zegara  
MOV A, P1 		; zmiana  
CPL A 			; świecenia  
MOV P1, A 		; diód  

clear_temp:  
mov r4, #0h 		; zerowanie r4 
ljmp pomin 		;długi skok do pomin 

JMP CZEKAM 		; czekam na kolejna sekunde  
NOP 			; 3 płotki kontrolne, takie że, jeśli przez nie przeskoczy to 
NOP			; wpadnie do nieskończonej pętli 
NOP  
JMP $ 			;nieskończona pętla 


// pomocnicza funkcja do ustawienia godziny na 23 
dalej2:  
mov a, #23 		; ustawienie a na 23 
mov r5, a 		; przeniesienie wartości  z a do r5 
ljmp pomin 		; długi skok do pomin 

// pomocnicza funkcja do ustawienia godziny na 0 
dalej:  
mov a, #0 		;załadowanie wartości 0 do akumulatora 
mov r5, a 		; ustawienie r5 na a 
ljmp pomin 		; długi skok do pomin 

END START			;koniec programu
