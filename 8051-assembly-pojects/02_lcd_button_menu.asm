ljmp start 
 
LCDstatus equ 0FF2EH 		; adres do odczytu gotowosci LCD 
LCDcontrol equ 0FF2CH 	; adres do podania bajtu sterujacego LCD 
LCDdataWR equ 0FF2DH	; adres do podania kodu ASCII na LCD 
 
// bajty sterujace LCD, inne dostepne w opisie LCD na stronie WWW 
#define HOME 0x80 	// ustawia kursor na pierwszą linię 
#define INITDISP 0x38 	// inicjalizajca LCD 
#define HOM2 0xc0	 // ustawia kursor na drugą linię  
#define LCDON 0x0e	 // LCD bez migającego kursora 
#define CLEAR 0x01 	// czysci wyświetlacz LCD 
 
org 0100H 
 
// deklaracje tekstów 
text1: db "raz",00		;00 oznacza koniec tekstu 
text2: db "dwa",00 
text3: db "trzy",00 
text4: db "cztery",00 
 
// macro do wprowadzenia bajtu sterujacego na LCD 
LCDcntrlWR MACRO x 		; x – parametr wywolania macra – bajt sterujacy 
LOCAL loop 			; LOCAL oznacza ze etykieta loop moze sie powtórzyc w programie 
loop: MOV DPTR,#LCDstatus 	; DPTR zaladowany adresem statusu 
MOVX A,@DPTR 		; pobranie bajtu z biezacym statusem LCD 
JB ACC.7,loop 			; testowanie najstarszego bitu akumulatora 
; – wskazuje gotowosc LCD 
MOV DPTR,#LCDcontrol 	; DPTR zaladowany adresem do podania bajtu sterujacego 
MOV A, x 			; do akumulatora trafia argument wywolania macra–bajt sterujacy 
MOVX @DPTR,A		; bajt sterujacy podany do LCD – zadana akcja widoczna na LCD 
ENDM 
 
// macro do wypisania znaku ASCII na LCD, znak ASCII przed wywolaniem macra ma byc w A 
LCDcharWR MACRO 
LOCAL tutu 			; LOCAL oznacza ze etykieta tutu moze sie powtórzyc w programie 
PUSH ACC 			; odlozenie biezacej zawartosci akumulatora na stos 
tutu: MOV DPTR,#LCDstatus	; DPTR zaladowany adresem statusu 
MOVX A,@DPTR 		; pobranie bajtu z biezacym statusem LCD 
JB ACC.7,tutu			; testowanie najstarszego bitu akumulatora 
; – wskazuje gotowosc LCD 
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
 
// funkcja opóznienia 
delay:  
mov r0, #15H			;ustawienie zewnętrznej pętli na 21 powtórzeń 
one: mov r1, #0FFH		;ustawienie środkowej pętli na 255 powtórzeń 
dwa: mov r2, #0FFH		;ustawienie bardziej środkowej pętli też na 255 powtórzeń 
trzy: djnz r2, trzy		;dekrementuje i skacze do trzy jeśli r2 jest różne od zera 
djnz r1, dwa			;dekrementuje r1 i skacze do dwa jeśli r1!= 0 
djnz r0, one			;dekrementuje r0 i skacze do one jeśli r0!=0 
ret				;wyjście 
 
// funkcja wypisania znaku 
putcharLCD:  
LCDcharWR 		;wywołanie funkcji LCDcharWR 
ret 
 
//funkcja wypisania łańcucha znaków 
putstrLCD:  

clr a			;czyszczenie rejestru akumulatora 
movc a, @a+dptr	; w miejsce a pobiera bajt kolejnego znaku wskazywanego przez dptr 
jz koniec		; jeśli a było zerem to skoczy na koniec 
push dph		; odłożenie dph na stos 
push dpl		;odłożenie dpl na stos 
acall putcharLCD	; wywołanie putcharLCD 
pop dpl			;zdjęcie wartości dpl ze stosu 
pop dph		; zdjęcie wartości dph ze stosu 
inc dptr			; inkrementuje dptr 
sjmp putstrLCD		; skok do putstrLCD 
koniec: ret		; powraca 
 
//obsługiwanie przycisków 
przycisk1:  
LCDcntrlWR #CLEAR		; czyści ekran 
LCDcntrlWR #HOME		; ustawia kursor na początek pierwszej linii 
mov dptr, #text1		; ładuje adres tekstu 1 do dptr 
acall putstrLCD			; wywołuje putstrLCD 
ljmp poczatek			; skok do początek 
 
przycisk2:  
LCDcntrlWR #CLEAR		; czyści ekran 
LCDcntrlWR #HOME		; ustawia kursor na początek pierwszej linii 
mov dptr, #text2		; ładuje adres tekstu 2 do dptr 
acall putstrLCD			; wywołuje putstrLCD 
ljmp poczatek			; skok do początek 
 
przycisk3:  
LCDcntrlWR #CLEAR		; czyści ekran 
LCDcntrlWR #HOME		; ustawia kursor na początek pierwszej linii 
mov dptr, #text3		; ładuje adres tekstu 3 do dptr 
acall putstrLCD			; wywołuje putstrLCD 
ljmp poczatek			; skok do początek 
 
przycisk4:  
LCDcntrlWR #CLEAR		; czyści ekran 
LCDcntrlWR #HOME		; ustawia kursor na początek pierwszej linii 
mov dptr, #text4		; ładuje adres tekstu 4 do dptr 
acall putstrLCD			; wywołuje putstrLCD 
ljmp poczatek			; skok do początek 
 
// program główny 
start:  
init_LCD			; inicjalizacja LCD 
 
poczatek:  
clr c			; czyści flagę przeniesienia 
mov a, p3		; wczyta stan portu 3 do a 
subb a, #0dfh 		; odejmie od a 0dfh (czyli dla przycisku 1) 
jnz omin1		; jeśli nie było równe zero to skoczy do omin1 
 
skok1: 
ljmp przycisk1		; jeśli nie skoczyło wcześniej do ominięcia to znaczy, że wciśnięto przycisk 1 
 
omin1: 
mov a, p3		; wczyta stan portu 3 do a 
subb a, #0efh 		; odejmie od a 0efh (czyli dla przycisku 2) 
jnz omin2		; jeśli nie było równe zero to skoczy do omin2 
 
skok2: 
ljmp przycisk2		; jeśli nie ominęło to znaczy, że wciśnięto przycisk 2, więc skoczy do przycisk2 
 
omin2: 
mov a, p3		; wczyta stan portu 3 do a 
subb a, #0f7h 		; odejmie od a 0f7h (czyli dla przycisku 3) 
jnz omin3		; jeśli nie było równe zero to skoczy do omin3 
 
skok3: 
ljmp przycisk3		; jeśli nie ominęło to znaczy, że wciśnięto przycisk 3, więc skoczy do przycisk3 
 
omin3: 
mov a, p3		; wczyta stan portu 3 do a 
subb a, #0fbh 		; odejmie od a 0fbh (czyli dla przycisku 4) 
jnz omin4		; jeśli nie było równe zero to skoczy do omin4 
 
skok4: 
ljmp przycisk4		; jeśli nie ominęło to znaczy, że wciśnięto przycisk 4, więc skoczy do przycisk4 
 
omin4: 
sjmp poczatek		; skok do początku 
 
koniec:  
LCDcntrlWR #CLEAR	;czyści wyświetlacz 
nop			; 3 płotki kontrolne, takie że, jeśli przez nie przeskoczy to 
nop			; wpadnie do nieskończonej pętli 
nop 
jmp $			; nieskończona pętla 
end start		; koniec programu 