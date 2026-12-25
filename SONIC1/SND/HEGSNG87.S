*********************************************************
*		HEGSNG87.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S87

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S87 USE CHANNEL >>>>>>>>
FM87	EQU	6		; FM Use Channel for S87
PSG87	EQU	3		; PSG Use Channel for S87
;<<<<<<<<<< S87 TEMPO >>>>>>>>>>>
TP87	EQU	1		; Tempo for S87
DL87	EQU	8		; Delay Counter for S87
;<<<<<<<<< S87 FM BIAS >>>>>>>>>>
FB87M	EQU	0F4H		; MELO
FB87B	EQU	0F4H		; BASS
FB87K1	EQU	0E8H		; BRASS 1
FB87K2	EQU	0E8H		; BRASS 2
FB87K3	EQU	0F4H		; STRINGS
PB87M	EQU	0D0H		; PSG 1
PB87B	EQU	0DCH		; PSG 2
PB87K	EQU	0		; PSG 3
;<<<<<<<<<<< S87 VOLM >>>>>>>>>>>
FA87M	EQU	11H	   	; Melo
FA87B	EQU	07H	    	; Bass
FA87K1	EQU	0FH	    	; BRASS 1
FA87K2	EQU	0FH	    	; BRASS 2
FA87K3	EQU	11H	    	; STRINGS
PA87M	EQU	5		; PSG 1
PA87B	EQU	5		; PSG 2
PA87K	EQU	3		; PSG 3
;<<<<<<<<<<< S87 VIBR >>>>>>>>>>>
PV87M	EQU	0		; PSG 1
PV87B	EQU	0		; PSG 2
PV87K	EQU	0		; PSG 3
;<<<<<<<<<<< S87 ENVE >>>>>>>>>>>
PE87M	EQU	5		; PSG 1
PE87B	EQU	5		; PSG 2
PE87K	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S87:
	TDW	TIMB87,S87		; Voice Top Address
	DB	FM87,PSG87,TP87,DL87	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB87D,S87		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB870,S87		; FM 0ch Table Pointer
	DEFB	FB87M,FA87M	 	; Bias,Volm

	TDW	TAB871,S87		; FM 1ch Table Pointer
	DEFB	FB87B,FA87B		; Bias,Volm

	TDW	TAB872,S87		; FM 2ch Table Pointer
	DEFB	FB87K1,FA87K1		; Bias,Volm

	TDW	TAB873,S87		; FM 4ch Table Pointer
	DEFB	FB87K2,FA87K2		; Bias,Volm

	TDW	TAB874,S87		; FM 5ch Table Pointer
	DEFB	FB87K3,FA87K3		; Bias,Volm

	TDW	TAB870P,S87		; PSG 1ch Table Pointer
	DEFB	PB87M,PA87M,PV87M,PE87M	; Bias,Volm,Vibr,Enve

	TDW	TAB871P,S87		; PSG 2ch Table Pointer
	DEFB	PB87B,PA87B,PV87B,PE87B	; Bias,Volm,Vibr,Enve

	TDW	TAB872P,S87		; PSG 3ch Table Pointer
	DEFB	PB87K,PA87K,PV87K,PE87K	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  SUBMELO  >>>>>>>>>>>>>>>>>>>>>>>>>>
TAB874	EQU	$
	DB	FDT,3
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MELO  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB870	EQU	$
	DB	FEV,0,NL,L1
T870A	EQU	$
	DB	NL,L4,DF6,LF4+L16,NL,L16,DF6,L8,NL
	DB	DN6,L4+L16,NL,L16,BN5,L2,NL,L8
	DB	DF6,L8,NL,DF6,NL,DF6,NL,AN5,NL

	DB	GN5,L4+L16,NL,L16,BN5,L2,NL,L8
	DB	NL,L4,DF6,LF4+L16,NL,L16,DF6,L8,NL
	DB	DN6,L4+L16,NL,L16,BN5,L2,NL,L8

	DB	DF6,L8,NL,DF6,NL,DF6,NL,AN5,NL
	DB	GN5,L4+L16,NL,L16,BN5,L2,NL,L8,CMVADD,-3
	DB	NL,L1,NL,AN5,L8_3,BN5,DF6,DN6,EN6,GF6,BN5,DF6,EF6,EN6,GF6,AF6
	DB	DF6,EF6,FN6,GF6,AF6,BF6,FN6,GF6,AF6,BF6,CN7,DF7,CMVADD,3
	DB	CMJUMP
	JDW	T870A

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB871	EQU	$
	DB	SET_TFLG,1,FEV,1,NL,L1
T871A	EQU	$
	DB	AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	GN3,LF4,GF3,L4,GN3,L8,GF3,L4
	DB	AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	DN4,LF4,DF4,L4,DN4,L8,DF4,L4
	DB	CMREPT,0,2
	JDW	T871A
T871B	EQU	$
	DB	BN2,L8,GN2,LF4,AN2,L8,NL,BN2,NL
	DB	CMREPT,0,2
	JDW	T871B
	DB	AN2,L4,BN2,DF3,EF3,BN2,L8,DF3,EF3,FN3,DF3,EF3,FN3,GF3
	DB	SET_TFLG,1
	DB	CMJUMP
	JDW	T871A

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB872	EQU	$
	DB	FEV,0,NL,L1
T872A	EQU	$
	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	DN6,LF4,DN6,L2+L8
	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	GN6,LF4,GN6,L2+L8
	DB	CMREPT,0,2
	JDW	T872A
T872B	EQU	$
	DB	NL,L8,GN5,LF4,AN5,L8,NL,LF4
	DB	CMREPT,0,4
	JDW	T872B
	DB	CMJUMP
	JDW	T872A

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB873	EQU	$
	DB	FEV,0,NL,L1
T873A	EQU	$
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	BN5,LF4,BN5,L8+L2
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	DN6,LF4,DN6,L8+L2
	DB	CMREPT,0,2
	JDW	T873A
T873B	EQU	$
	DB	NL,L8,BN5,LF4,CS6,L8,NL,LF4
	DB	CMREPT,0,4
	JDW	T873B
	DB	CMJUMP
	JDW	T873A

;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1(BRASS 2)  >>>>>>>>>>>>>>>>>>>>>>>>
TAB870P	EQU	$

;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2(SUBMELO)  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB871P	EQU	$
	DB	CMEND

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB872P	EQU	$
	DB	CMNOIS,NOIS7,NL,L1
T872P	EQU	$
	DB	CMGATE,3,0C6H,L4,CMGATE,0CH,L4,CMGATE,3,L4,CMGATE,0CH,L4
	DB	CMJUMP
	JDW	T872P

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB87D	EQU	$
	DB	S,L8,S,S,S,S,2,S,L8-2,B,LF4
T87D	EQU	$
	DB	B,L4,S,B,S
	DB	B,L4,S,B,S
	DB	B,L4,S,B,S
	DB	B,L4,S,B,L8_3,NL,S,S,L4
	DB	CMREPT,0,2
	JDW	T87D
	DB	B,L8,S,LF4,B,L4,S,S,L8,B,LF4,B,L4,S,S,L8,B,LF4,B,L4,S
	DB	S,L8_3,S,S,S,S,S,S,S,S,S,S,S
	DB	CMJUMP
	JDW	T87D
	DB	CMEND


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB87	EQU	$
;----------------< 66 Trumpet 1 >----------------
fev00	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,0
	RRL	15,1,15,15,15,1,15,0
	TL	24,40,39,0

;----------------< @003 >----------------
fev01	EQU	$
	CNF	2,7
	MD	1,6,12,3,4,1,1,3
	RSAR	2,28,3,27,2,28,3,26
	D1R	4,9,4,3
	D2R	3,1,3,0
	RRL	15,1,15,0,15,0,15,10
	TL	33,71,49,0
