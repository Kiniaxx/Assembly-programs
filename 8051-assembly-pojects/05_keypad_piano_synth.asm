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


ORG 000BH ; obsluga przerwania  
CPL P3.2 		; ruch membraną brzęczyka  
PUSH ACC 		; na wszelki wypadek  
MOV A, R6 		; przeładowanie  
MOV TH0, A 		; stalej timera  
MOV A, R7  
MOV TL0, A  
POP ACC 		; odtworzenie akumulatora  
RETI 			; powrót z przerwania 

org 0477H 	 

;Przypisanie każdemu klawiszowi odpowiedniego napisu, który będzie wyświetlany w momencie, gdy klawisz ten jest wciśnięty 
jeden:  
db "C1",00 org 057BH 	; na przyklad gdy zostanie wcisniete “1”, na ekranie pojawi się napis “C1” - nazwa dzwieku granego wtedy, gdy wciskany jest przycisk “1” 

dwa:  
db "CIS1",00 org 047DH 	;wszystkie pozostale jak wyzej 

trzy:  
db "D1",00 org 067EH  

AA:  
db "DIS1",00 org 04B7H  

cztery:  
db "E1",00 org 05BBH  

piec:  
db "F1",00 org 04BDH  

szesc:  
db "FIS1",00 org 05BEH  

BB:  
db "G1",00 org 04D7H  

siedem:  
db "GIS1",00 org 05DBH 

osiem:  
db "A1",00 org 04DDH  

dziewiec: 
db "B1",00 org 05DEH  

CC:  
db "H1",00 org 04E7H  

gwiazda:  
db "C2",00 org 05EBH  

zero:  
db "CIS2",00 org 04EDH  

plotek:  
db "D2",00 org 06EEH  

DD: 
db "DIS2",00 

org 0100H 

// macro do wprowadzenia bajtu sterujacego na LCD – dodane do tego programu, żeby można było sterować LCD 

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

 
// macro do wypisania znaku ASCII na LCD, znak ASCII przed wywolaniem macra ma byc w //A.  Do programu zostało dodane, żeby móc wypisywać napisy na wyświetlaczu LCD 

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


// funkcaj wypisywania znaku na LCD  
putcharLCD:  
LCDcharWR 			;wywołanie funkcji LCDcharWR 
ret				;wyjście 

 
// tablica przekodowania klawisze - dzwieki w XRAM 
keyascii:  

;przypisanie każdemu klawiszowi odpowiedniego dźwięku 
mov dptr, #8077H 		;załadowanie 8077h do dptr 
mov a, #89H 			;załadowanie 89h do akumulatora 
movx @dptr, a                                  ;załadowanie zawartości a do adresu wskazanego przez dptr 

mov dptr, #807BH		; dla całej reszty analogicznie jak wyżej 
	mov a, #0F4H 
	movx @dptr, a 
 
	mov dptr, #807DH 
	mov a, #5AH 
	movx @dptr, a 

 
	mov dptr, #807EH 
	mov a, #0B9H 
	movx @dptr, a 
 
	mov dptr, #80B7H 
	mov a, #13H 
	movx @dptr, a 
 
	mov dptr, #80BBH 
	mov a, #68H 
	movx @dptr, a 
 
	mov dptr, #80BDH 
	mov a, #0B9H 
	movx @dptr, a 
 
	mov dptr, #80BEH 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #80D7H 
	mov a, #4CH 
	movx @dptr, a 
		 
	mov dptr, #80DBH 
	mov a, #90H 
	movx @dptr, a 
 
	mov dptr, #80DDH 
	mov a, #0CFH 
	movx @dptr, a 
 
	mov dptr, #80DEH 
	mov a, #0CH 
	movx @dptr, a 
 
	mov dptr, #80E7H 
	mov a, #45H 
	movx @dptr, a 
 
	mov dptr, #80EBH 
	mov a, #7AH 
	movx @dptr, a 
 
	mov dptr, #80EDH 
	mov a, #0ADH 
	movx @dptr, a 
 
	mov dptr, #80EEH 
	mov a, #0DDH 
	movx @dptr, a 
 
	mov dptr, #8177H 
	mov a, #0F8H 
	movx @dptr, a 
 
	mov dptr, #817BH 
	mov a, #0F8H 
	movx @dptr, a 
	mov dptr, #817DH 
	mov a, #0F9H 
	movx @dptr, a 
 
	mov dptr, #817EH 
	mov a, #0F9H 
	movx @dptr, a 
 
	mov dptr, #81B7H 
	mov a, #0FAH 
	movx @dptr, a 
 
	mov dptr, #81BBH 
	mov a, #0FAH 
	movx @dptr, a 
 
	mov dptr, #81BDH 
	mov a, #0FAH 
	movx @dptr, a 
 
	mov dptr, #81BEH 
	mov a, #0FBH 
	movx @dptr, a 
 
	mov dptr, #81D7H 
	mov a, #0FBH 
	movx @dptr, a 
 
	mov dptr, #81DBH 
	mov a, #0FBH 
	movx @dptr, a 
 
	mov dptr, #81DDH 
	mov a, #0FBH 
	movx @dptr, a 
 
	mov dptr, #81DEH 
	mov a, #0FCH 
	movx @dptr, a 
 
	mov dptr, #81E7H 
	mov a, #0FCH 
	movx @dptr, a 
 
	mov dptr, #81EBH 
	mov a, #0FCH 
	movx @dptr, a 
 
	mov dptr, #81EDH 
	mov a, #0FCH 
	movx @dptr, a 
 
	mov dptr, #81EEH 
	mov a, #0FCH 
	movx @dptr, a 
 
// prefiksy dla dzwieku 
	mov dptr, #8277H 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #827BH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #827DH 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #827EH 
	mov a, #06H 
	movx @dptr, a 
 
	mov dptr, #82B7H 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #82BBH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #82BDH 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #82BEH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #82D7H 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #82DBH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #82DDH 
	mov a, #04H 
	movx @dptr, a 
	mov dptr, #82DEH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #82E7H 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #82EBH 
	mov a, #05H 
	movx @dptr, a 
 
	mov dptr, #82EDH 
	mov a, #04H 
	movx @dptr, a 
 
	mov dptr, #82EEH 
	mov a, #06H 
	movx @dptr, a 
 
	ret 
  

putstrLCD:  
clr a  			; czyszczenie akumulatora 
movc a, @a+dptr 	;przypisze do a bajt spod adresu wskazanego przez dptr 
jz koniec 		; skok jeśli zero do koniec 
push dph 		; odłożenie na stos dph 
push dpl 		; odłożenie na stos dpl 
acall putcharLCD 	; wypisanie znaku 
pop dpl 		; zdjęcie dpl ze stosu 
pop dph 		; zdjęcie ze stosu dph 
inc dptr 		; zwiększenie dptr o jeden 
sjmp putstrLCD 	;skok na początek putstrLCD 
koniec:     ret			; wyjście z procedury 


// program glówny  
start:  
acall keyascii 			;wywołanie zakodowania klawiatury 
MOV TMOD, #01H 		; konfiguracja timera 
MOV IE, #82H 			; przerwania wlacz 

graj:  
MOV r4, #00H 		; dotychczasowy klawisz  
CLR TR0 		; timer stop  
LCDcntrlWR #CLEAR 	; czyszczenie wyswietlacza 
LCDcntrlWR #HOME	; ustawienie na 1 linii wyświetlacza 

key_1:  
mov r0, #LINE_1 	; załadowanie adresu linii do rejestru r0 
mov a, r0 		; wczytanie do r0 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r0`		; logiczne and a oraz r0 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r0 		; odejmowanie od a r0 
jz key_2 		; jeśli było równe zero to skacze do key_2 


mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r4 		; sprawdzenie czy ten sam guzik znów naciśnięty  
jz key_1			; wciśnięty ten sam to skacze do key_1 i „czeka” aż puści 
 

mov a, r2		; wczytanie do akumulatora a wartość r2 
	mov r4,a 		; aktualizacja nowego guzika naciśniętego 
	mov dph, #81h 		; ładowanie wartości TH0 i R6 
	mov dpl, a		;wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R6, a		; przeniesienie do r6 wartości z a 
	mov TH0, a		; ustawia wyższy bajt timera na wartość z akumulatora 
	mov a, r2		; wczytanie do akumulatora a wartość r2 
 
	mov dph, #80h		 ; ładowanie wartości TL0 i R7 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R7, a		; przeniesienie do r7 wartości z a 
	mov TL0, a		; ustawia dolny bajt timera na wartość z a 
	setb TR0 		; wlaczenie timera - wlaczenie dzwieku 
 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dph, #82h		;wczytanie do dph wartości 82h (heksadecymalnie) 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a, @dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov dph, a		; wczytanie do dph wartości z a 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dpl, a		; wczytanie do dpl wartości z a 
	clr a			; czyszczenie akumulatora 
	movc a, @a+dptr	; łąduje do a wartość spod adresu a+dptr 
	push dph		;załadowanie na stos dph 
	push dpl		; załadowanie na stos dpl 
	LCDcntrlWR #CLEAR	; czyszczenie wyswietlacza 

LCDcntrlWR #HOME	; ustawienie na 1 linii wyświetlacza 
	pop dpl			; zdjęcie ze stosu dpl 
	pop dph		;zdjęcie ze stosu dph 
	acall putstrLCD		;wywołanie wypisanie napisu 
	jmp key_1		;skok do key_1 
 

key_2:  
mov r0, #LINE_2 	; załadowanie adresu linii do rejestru r0 
mov a, r0 		; wczytanie do r0 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r0`		; logiczne and a oraz r0 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r0 		; odejmowanie od a r0 
jz key_3 		; jeśli było równe zero to skacze do key_3 

 
mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r4 		; sprawdzenie czy ten sam guzik znów naciśnięty  
jz key_2			; wciśnięty ten sam to skacze do key_2 i „czeka” aż puści 
 

mov a, r2		; wczytanie do akumulatora a wartość r2 
	mov r4,a 		; aktualizacja nowego guzika naciśniętego 
	mov dph, #81h 		; ładowanie wartości TH0 i R6 
	mov dpl, a		;wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R6, a		; przeniesienie do r6 wartości z a 
	mov TH0, a		; ustawia wyższy bajt timera na wartość z akumulatora 
	mov a, r2		; wczytanie do akumulatora a wartość r2 
 

mov dph, #80h		 ; ładowanie wartości TL0 i R7 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R7, a		; przeniesienie do r7 wartości z a 
	mov TL0, a		; ustawia dolny bajt timera na wartość z a 
	setb TR0 		; wlaczenie timera - wlaczenie dzwieku 
 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dph, #82h		;wczytanie do dph wartości 82h (heksadecymalnie) 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a, @dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov dph, a		; wczytanie do dph wartości z a 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dpl, a		; wczytanie do dpl wartości z a 
	clr a			; czyszczenie akumulatora 
	movc a, @a+dptr	; łąduje do a wartość spod adresu a+dptr 

push dph		;załadowanie na stos dph 
	push dpl		; załadowanie na stos dpl 
	LCDcntrlWR #CLEAR	; czyszczenie wyswietlacza 

LCDcntrlWR #HOME	; ustawienie na 1 linii wyświetlacza 
	pop dpl			; zdjęcie ze stosu dpl 
	pop dph		;zdjęcie ze stosu dph 
	acall putstrLCD		;wywołanie wypisanie napisu 
	jmp key_2		; skok do key_2 
  

key_3:  
mov r0, #LINE_3 	; załadowanie adresu linii do rejestru r0 
mov a, r0 		; wczytanie do r0 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r0`		; logiczne and a oraz r0 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r0 		; odejmowanie od a r0 
jz key_4 		; jeśli było równe zero to skacze do key_4 


mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r4 		; sprawdzenie czy ten sam guzik znów naciśnięty  
jz key_3		; wciśnięty ten sam to skacze do key_3 i „czeka” aż puści 

 

mov a, r2		; wczytanie do akumulatora a wartość r2 
	mov r4,a 		; aktualizacja nowego guzika naciśniętego 
	mov dph, #81h 		; ładowanie wartości TH0 i R6 
	mov dpl, a		;wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R6, a		; przeniesienie do r6 wartości z a 
	mov TH0, a		; ustawia wyższy bajt timera na wartość z akumulatora 

mov a, r2		; wczytanie do akumulatora a wartość r2 
 

mov dph, #80h		 ; ładowanie wartości TL0 i R7 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R7, a		; przeniesienie do r7 wartości z a 
	mov TL0, a		; ustawia dolny bajt timera na wartość z a 
	setb TR0 		; wlaczenie timera - wlaczenie dzwieku 
 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dph, #82h		;wczytanie do dph wartości 82h (heksadecymalnie) 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a, @dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov dph, a		; wczytanie do dph wartości z a 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dpl, a		; wczytanie do dpl wartości z a 
	clr a			; czyszczenie akumulatora 
	movc a, @a+dptr	; łąduje do a wartość spod adresu a+dptr 
	push dph		;załadowanie na stos dph 
	push dpl		; załadowanie na stos dpl 
	LCDcntrlWR #CLEAR	; czyszczenie wyswietlacza 

LCDcntrlWR #HOME	; ustawienie na 1 linii wyświetlacza 
	pop dpl			; zdjęcie ze stosu dpl 
	pop dph		;zdjęcie ze stosu dph 
	acall putstrLCD		;wywołanie wypisanie napisu 

jmp key_3		; skok do key_3 
  
key_4:  
mov r0, #LINE_4 	; załadowanie adresu linii do rejestru r0 
mov a, r0 		; wczytanie do r0 akmulatora a 
mov P5, a		; wczytanie do portu P5 wartości a  
mov a, P7 		; wczytanie do akumulatora a wartość z portu P7 
anl a, r0`		; logiczne and a oraz r0 
mov r2, a 		; wczytanie do r2 wartości akumulatora a 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r0 		; odejmowanie od a r0 
jz dalej 			; jeśli było równe zero to skacze do dalej 

mov a, r2 		; wczytanie do akumulatora a wartość r2 
clr c 			; czyszczenie flagi przeniesienia 
subb a, r4 		; sprawdzenie czy ten sam guzik znów naciśnięty  
jz key_4		; wciśnięty ten sam to skacze do key_4 i „czeka” aż puści 

mov a, r2		; wczytanie do akumulatora a wartość r2 
	mov r4,a 		; aktualizacja nowego guzika naciśniętego 
	mov dph, #81h 		; ładowanie wartości TH0 i R6 
	mov dpl, a		;wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R6, a		; przeniesienie do r6 wartości z a 
	mov TH0, a		; ustawia wyższy bajt timera na wartość z akumulatora 
	mov a, r2		; wczytanie do akumulatora a wartość r2 
 

mov dph, #80h		 ; ładowanie wartości TL0 i R7 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a,@dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov R7, a		; przeniesienie do r7 wartości z a 
	mov TL0, a		; ustawia dolny bajt timera na wartość z a 
	setb TR0 		; wlaczenie timera - wlaczenie dzwieku 
 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dph, #82h		;wczytanie do dph wartości 82h (heksadecymalnie) 
	mov dpl, a		; wczytanie do dpl wartości z a 
	movx a, @dptr		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
	mov dph, a		; wczytanie do dph wartości z a 
	mov a, r4		; wczytanie do a wartości z r4 
	mov dpl, a		; wczytanie do dpl wartości z a 
	clr a			; czyszczenie akumulatora 
	movc a, @a+dptr	; łąduje do a wartość spod adresu a+dptr 
	push dph		;załadowanie na stos dph 
	push dpl		; załadowanie na stos dpl 
	LCDcntrlWR #CLEAR	; czyszczenie wyswietlacza 

LCDcntrlWR #HOME	; ustawienie na 1 linii wyświetlacza 
	pop dpl			; zdjęcie ze stosu dpl 
	pop dph		;zdjęcie ze stosu dph 
	acall putstrLCD		;wywołanie wypisanie napisu 

 
	jmp key_4		; skok do key_4 
  

dalej:     
jmp graj 		; skok do graj 
NOP			; 3 płotki kontrolne, takie że, jeśli przez nie przeskoczy to 
NOP			; wpadnie do nieskończonej pętli 
NOP 
JMP $			;nieskończona pętla 
end start		; koniec programu 
