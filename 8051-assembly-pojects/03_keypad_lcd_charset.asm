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

 

// funkcja opóznienia 
delay:  
mov r1, #0FFH 		;ustawienie zewnętrznej pętli na 255 powtórzeń 
dwa: 	mov r2, #0FFH 		;ustawienie środkowej pętli na 255 powtórzeń 
trzy: 	djnz r2, trzy		;dekrementuje i skacze do trzy jeśli r2 jest różne od zera 
djnz r1, dwa                       ;dekrementuje r1 i skacze do dwa jeśli r1 jest różne od zera 
ret			;wyjście 


// funkcja wypisania znaku  
putcharLCD:  
LCDcharWR 		;wywołanie funkcji LCDcharWR 
ret			;wyjście 


// tablica przekodowania klawiszy według zestawu * - małe litery od a do m 
keyascii_gwiazdka:  
mov dptr, #80EBH 	;ładuje adres 80EBH (heksadecymalnie) do dptr 
mov a, #"m" 		;ładuje do akumulatora kod ascii znaku m (109 w ascii) 
movx @dptr, a		;w miejsce wskazane przez dptr zapisuje wartość a 


mov dptr, #8077H	;ładuje adres 8077H (heksadecymalnie) do dptr 
mov a, #"a"		;ładuje do akumulatora kod ascii znaku a (97 w ascii) 
movx @dptr, a		;w miejsce wskazane przez dptr zapisuje wartość a 
 
mov dptr, #807BH	;cała reszta analogicznie do trzech poprzednich wierszy kodu 
mov a, #"b" 
movx @dptr, a 
 
mov dptr, #807DH 
mov a, #"c" 
movx @dptr, a 
 
mov dptr, #80B7H 
mov a, #"d" 
movx @dptr, a 
 
mov dptr, #80BBH 
mov a, #"e" 
movx @dptr, a 
 
mov dptr, #80BDH 
mov a, #"f" 
movx @dptr, a 
 
mov dptr, #80D7H 
mov a, #"g" 
movx @dptr, a 
 
mov dptr, #80DBH 
mov a, #"h" 
movx @dptr, a 
 
mov dptr, #80DDH 
mov a, #"i" 
movx @dptr, a 
 
mov dptr, #807EH 
mov a, #"j" 
movx @dptr, a 
 
mov dptr, #80BEH 
mov a, #"k" 
movx @dptr, a 
 
mov dptr, #80DEH 
mov a, #"l" 
movx @dptr, a 
 
mov dptr, #80EEH 
mov a, #"D" 
movx @dptr, a 
 
mov dptr, #80E7H 
mov a, #"*" 
movx @dptr, a 
 
mov dptr, #80EDH 
mov a, #"#" 
movx @dptr, a 
 
ret 
  

// tablica przekodowania klawiszy według zestawu # - duże litery do A do M 
keyascii_hash: 				;analogicznie do keyascii_gwiazdka 
mov dptr, #80EBH  
mov a, #"M"  
movx @dptr, a 


mov dptr, #8077H 
mov a, #"A" 
movx @dptr, a 
 
mov dptr, #807BH 
mov a, #"B" 
movx @dptr, a 
 
mov dptr, #807DH 
mov a, #"C" 
movx @dptr, a 
 
mov dptr, #80B7H 
mov a, #"D" 
movx @dptr, a 
 
mov dptr, #80BBH 
mov a, #"E" 
movx @dptr, a 
 
mov dptr, #80BDH 
mov a, #"F" 
movx @dptr, a 
 
mov dptr, #80D7H 
mov a, #"G" 
movx @dptr, a 
 
mov dptr, #80DBH 
mov a, #"H" 
movx @dptr, a 
 
mov dptr, #80DDH 
mov a, #"I" 
movx @dptr, a 
 
mov dptr, #807EH 
mov a, #"J" 
movx @dptr, a 
 
mov dptr, #80BEH 
mov a, #"K" 
movx @dptr, a 
 
mov dptr, #80DEH 
mov a, #"L" 
movx @dptr, a 
 
mov dptr, #80EEH 
mov a, #"D" 
movx @dptr, a 
 
mov dptr, #80E7H 
mov a, #"*" 
movx @dptr, a 
 
mov dptr, #80EDH 
mov a, #"#" 
movx @dptr, a 
 
ret 
  

// tablica przekodowania klawiszy według zestawu D - cyfry od 0 do 9 oraz znaki A, B, C 
keyascii_d: 			;odpowiada procedurze keyascii z zadania numer 2 
mov dptr, #80EBH  
mov a, #"0"  
movx @dptr, a 


mov dptr, #8077H 
mov a, #"1" 
movx @dptr, a 
 
mov dptr, #807BH 
mov a, #"2" 
movx @dptr, a 
 
mov dptr, #807DH 
mov a, #"3" 
movx @dptr, a 
 
mov dptr, #80B7H 
mov a, #"4" 
movx @dptr, a 
 
mov dptr, #80BBH 
mov a, #"5" 
movx @dptr, a 
 
mov dptr, #80BDH 
mov a, #"6" 
movx @dptr, a 
 
mov dptr, #80D7H 
mov a, #"7" 
movx @dptr, a 
 
mov dptr, #80DBH 
mov a, #"8" 
movx @dptr, a 
 
mov dptr, #80DDH 
mov a, #"9" 
movx @dptr, a 
 
mov dptr, #807EH 
mov a, #"A" 
movx @dptr, a 
 
mov dptr, #80BEH 
mov a, #"B" 
movx @dptr, a 
 
mov dptr, #80DEH 
mov a, #"C" 
movx @dptr, a 
 
mov dptr, #80EEH 
mov a, #"D" 
movx @dptr, a 
 
mov dptr, #80E7H 
mov a, #"*" 
movx @dptr, a 
 
mov dptr, #80EDH 
mov a, #"#" 
movx @dptr, a 
 
ret 
  

// program glówny  
start:  
init_LCD		 ;inicjalizacja LCD 
acall keyascii_gwiazdka	; wywołanie funkcji zapisującej w tablicy przekodowane klawisze według zestawu * (małe litery od a do m) 
mov r7, #10h		;wpisuje 10h (heksadecymalnie) (16 dziesiętnie) do r7 do               kontrolowania 16 znaków na każdy wiersz wyświetlacza LCD 
mov r6, #01h		;wpisuje 01h (heksadecymalnie) (1 dziesiętnie) do ustawienia na pierwszej linii wyświetlacza LCD 
  

check_char:  
mov a, r7 		;ładuje do akumulatora zawartość r7 
jz check_line 		;skok jeśli zero do check_line, czyli jeżeli a=0 
jmp key_1		;bezwarunkowy skok do key_1 


check_line:  
mov a, r6 		;ładuje do akumulatora zawartość r6 
jnz set_line2		;skok jeśli nie zero do set_line2, czyli jeżeli a!=0 
 

set_line1: 			;jeżeli a było zerem to znaczy że musimy się ustawić na pierwszej linii 
LCDcntrlWR #CLEAR 	;makro wywołujące czyszczenie LCD 
LCDcntrlWR #HOME	;ustawia kursor na początek pierwszej linii 
mov r7, #10h 		;ustawienie wartości 10( heksadecymalnie) (16 dziesiętnie) do r7 
mov r6, #01h 		;ustawienie wartości 01 (heksadecymalnie) (1 dziesiętnie) do r6 
jmp key_1		;skok do key_1 by ominąć ustawienie się na drugiej linii 
 

set_line2: 			;ustawienie na drugiej linii 
LCDcntrlWR #HOM2 	;makro ustawiające kursor na początek drugiej linii 
mov r6, #00h 		;ustawienie wartości 00( heksadecymalnie) do r6 - druga linia 
mov r7, #10h		;ustawienie wartości 10 (heksadecymalnie) (16 dziesiętnie) do r7 


key_1:  
mov r0, #LINE_1 	;wczytanie adresu LINE_1 do r0 
mov a, r0 		;wczytanie r0 do akumulatora a 
mov P5, a 		;wczytanie do portu P5 wartość a 
mov a, P7 		;wczytanie do akumulatora a wartość z portu P7 
anl a, r0 		;logiczne and a oraz r0 
mov r2, a 		;wczytanie do r2 wartości akumulatora a 
clr c 			;czyszczenie flagi przeniesienia 
subb a, r0		;odejmowanie od a r0 
jz key_2 		;jeśli było równe zero to skacze do key_2 
mov a, r2 		;wczytanie do akumulatora a wartość r2 
mov dph, #80h		;wczytanie do dph wartości 80h (heksadecymalnie) 
mov dpl, a 		;wczytanie do dpl wartości z a 
movx a,@dptr 		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
mov P1, a 		;wczytanie na port 1 znak a 
acall putcharLCD 	;wywołanie putcharLCD 
acall delay 		;wywołanie opóźnienia 
dec r7			;dekrementacja r7, czyli zmniejszamy licznik możliwych do wpisania znaków na danej linii 


key_2:  
mov r0, #LINE_2 	;wczytanie adresu LINE_2 do r0 
mov a, r0 		;wczytanie r0 do akumulatora a 
mov P5, a 		;wczytanie do portu P5 wartość a 
mov a, P7 		;wczytanie do akumulatora a wartość z portu P7 
anl a, r0 		;logiczne and a oraz r0 
mov r2, a 		;wczytanie do r2 wartości akumulatora a 
clr c 			;czyszczenie flagi przeniesienia 
subb a, r0		;odejmowanie od a r0 
jz key_3 		;jeśli było równe zero to skacze do key_3 
mov a, r2 		;wczytanie do akumulatora a wartość r2 
mov dph, #80h		;wczytanie do dph wartości 80h (heksadecymalnie) 
mov dpl, a 		;wczytanie do dpl wartości z a 
movx a,@dptr 		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
mov P1, a 		;wczytanie na port 1 znak a 
acall putcharLCD 	;wywołanie putcharLCD 
acall delay 		;wywołanie opóźnienia 
dec r7			;dekrementacja r7, czyli zmniejszamy licznik możliwych do wpisania znaków na danej linii 

 

key_3:  
mov r0, #LINE_3 	;wczytanie adresu LINE_3 do r0 
mov a, r0 		;wczytanie r0 do akumulatora a 
mov P5, a 		;wczytanie do portu P5 wartość a 
mov a, P7 		;wczytanie do akumulatora a wartość z portu P7 
anl a, r0 		;logiczne and a oraz r0 
mov r2, a 		;wczytanie do r2 wartości akumulatora a 
clr c 			;czyszczenie flagi przeniesienia 
subb a, r0		;odejmowanie od a r0 
jz key_4 		;jeśli było równe zero to skacze do key_4 
mov a, r2 		;wczytanie do akumulatora a wartość r2 
mov dph, #80h		;wczytanie do dph wartości 80h (heksadecymalnie) 
mov dpl, a 		;wczytanie do dpl wartości z a 
movx a,@dptr 		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
mov P1, a 		;wczytanie na port 1 znak a 
acall putcharLCD 	;wywołanie putcharLCD 
acall delay 		;wywołanie opóźnienia 
dec r7			;dekrementacja r7, czyli zmniejszamy licznik możliwych do wpisania znaków na danej linii 

 

key_4:  
mov r0, #LINE_4 	;wczytanie adresu LINE_4 do r0 
mov a, r0 		;wczytanie r0 do akumulatora a 
mov P5, a 		;wczytanie do portu P5 wartość a 
mov a, P7 		;wczytanie do akumulatora a wartość z portu P7 
anl a, r0 		;logiczne and a oraz r0 
mov r2, a 		;wczytanie do r2 wartości akumulatora a 
clr c 			;czyszczenie flagi przeniesienia 
subb a, r0		;odejmowanie od a r0 
jz jump_help 		;jeśli było równe zero to skacze do jump_help 
mov a, r2 		;wczytanie do akumulatora a wartość r2 
clr c 			;czyszczenie flagi przeniesienia 


subb a, #0E7h		;odejmowanie od a kodu znaku *, by sprawdzić czy trzeba zmienić zestaw guzików 
jz to_gwiazdka 		;skok jeśli zero do to_gwiazdka, czyli przełączenie zestawu 
clr c 			;czyszczenie flagi przeniesienia 
mov a, r2 		;wczytanie do akumulatora a wartość r2 

subb a, #0EDh 		;odejmowanie od a kodu znaku #, by sprawdzić czy trzeba zmienić zestaw guzików 
jz to_hash 		;skok jeśli zero do to_hash, czyli przełączenie zestawu 
clr c 			;czyszczenie flagi przeniesienia 
mov a, r2 		;wczytanie do akumulatora a wartość r2 


subb a, #0EEh 		;odejmowanie od a kodu znaku D, by sprawdzić czy trzeba zmienić zestaw guzików 
jz to_d 			;skok jeśli zero do to_d, czyli przełączenie zestawu 
clr c 			;czyszczenie flagi przeniesienia 
mov a, r2 		;wczytanie do akumulatora a wartość r2 

 
skip: 	;jeśli wciśnięto inny przycisk niż te zmieniające zestaw, to wypisuje odpowiedni znak spod tego przycisku 
mov dph, #80h		;wczytanie do dph wartości 80h (heksadecymalnie) 
mov dpl, a 		;wczytanie do dpl wartości z a 
movx a,@dptr 		;wczytanie do a wartości spod adresu wskazywanego przez dptr 
mov P1, a 		;wczytanie na port 1 znak a 
acall putcharLCD 	;wywołanie putcharLCD 
acall delay 		;wywołanie opóźnienia 
dec r7			;dekrementacja r7, czyli zmniejszamy licznik możliwych do wpisania znaków na danej linii 
ljmp check_char		;długi skok do check_chars, by sprawdzić, czy zapełniliśmy linijkę 

jump_help:  
ljmp check_char		;długi skok do check_chars, by sprawdzić, czy zapełniliśmy linijkę 


to_gwiazdka:  
acall keyascii_gwiazdka 		;ustawienie zestawu na *  
ljmp check_char 	;długi skok do check_chars, by sprawdzić, czy zapełniliśmy linijkę 


to_hash:  
acall keyascii_hash 		;ustawienie zestawu na # 
ljmp check_char 	;długi skok do check_chars, by sprawdzić, czy zapełniliśmy linijkę 


to_d:  
acall keyascii_d 		;ustawienie zestawu na D- odpowiadający temu z zadania 2 
ljmp check_char		;długi skok do check_chars, by sprawdzić, czy zapełniliśmy linijkę 


nop 			; 3 płotki kontrolne, takie że, jeśli przez nie przeskoczy to 
nop			; wpadnie do nieskończonej pętli 
nop  

jmp $ 			;nieskończona pętla 

end start		;koniec programu
