*********************************************************
*		HEGSNG8E.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S8E

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S8E USE CHANNEL >>>>>>>>
FM8E	EQU	6		; FM Use Channel for S8E
PSG8E	EQU	3		; PSG Use Channel for S8E
;<<<<<<<<<< S8E TEMPO >>>>>>>>>>>
TP8E	EQU	2		; Tempo for S8E
DL8E	EQU	3		; Delay Counter for S8E
;<<<<<<<<< S8E FM BIAS >>>>>>>>>>
FB8EM	EQU	0F4H		; FM Melo -> OR F4H
FB8EB	EQU	0DCH		; FM Bass
FB8EK1	EQU	0F4H		; FM Back 1
FB8EK2	EQU	0F4H		; FM Back 2
FB8EK3	EQU	0F4H		; FM Back 3
PB8EM	EQU	0D0H		; PSG 1
PB8EB	EQU	0DCH		; PSG 2
PB8EK	EQU	0DCH		; PSG 3
;<<<<<<<<<<< S8E VOLM >>>>>>>>>>>
FA8EM	EQU	0AH	   	; FM Melo
FA8EB	EQU	0AH	    	; FM Bass
FA8EK1	EQU	15H	    	; FM Back 1
FA8EK2	EQU	15H	    	; FM Back 2
FA8EK3	EQU	14H	    	; FM Back 3
PA8EM	EQU	5		; PSG 1
PA8EB	EQU	7		; PSG 2
PA8EK	EQU	0		; PSG 3
;<<<<<<<<<<< S8E VIBR >>>>>>>>>>>
PV8EM	EQU	0		; PSG 1
PV8EB	EQU	0		; PSG 2
PV8EK	EQU	0		; PSG 3
;<<<<<<<<<<< S8E ENVE >>>>>>>>>>>
PE8EM	EQU	5		; PSG 1
PE8EB	EQU	5		; PSG 2
PE8EK	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S8E:
	TDW	TIMB8E,S8E		; Voice Top Address
	DB	FM8E,PSG8E,TP8E,DL8E	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB8ED,S8E		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB8E0,S8E		; FM 0ch Table Pointer
	DEFB	FB8EM,FA8EM	 	; Bias,Volm

	TDW	TAB8E1,S8E		; FM 1ch Table Pointer
	DEFB	FB8EB,FA8EB		; Bias,Volm

	TDW	TAB8E2,S8E		; FM 2ch Table Pointer
	DEFB	FB8EK1,FA8EK1		; Bias,Volm

	TDW	TAB8E3,S8E		; FM 4ch Table Pointer
	DEFB	FB8EK2,FA8EK2		; Bias,Volm

	TDW	TAB8E4,S8E		; FM 5ch Table Pointer
	DEFB	FB8EK3,FA8EK3		; Bias,Volm

	TDW	TAB8E0P,S8E		; PSG 1ch Table Pointer
	DEFB	PB8EM,PA8EM,PV8EM,PE8EM	; Bias,Volm,Vibr,Enve

	TDW	TAB8E1P,S8E		; PSG 2ch Table Pointer
	DEFB	PB8EB,PA8EB,PV8EB,PE8EB	; Bias,Volm,Vibr,Enve

	TDW	TAB8E2P,S8E		; PSG 3ch Table Pointer
	DEFB	PB8EK,PA8EK,PV8EK,PE8EK	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MELO  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1 (SUBMELO)  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E0	EQU	$
	DB	FEV,0
TAB8E0P	EQU	$
	DB	NL,L8,GN4,AN4,BN4
	DB	CN5,DN5,EN5,FN5
	DB	GN5,L4,BN6,2,TIE,CN7,L16-2,BN6,L16,GN6
	DB	FVR,0CH,1,8,4
	DB	AN6,L16+L1

	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E1	EQU	$
	DB	FEV,1
	DB	CMGATE,0BH
	DB	SET_TFLG,1,GN5,L16,GN5,GN4,L8,GN4
	DB	GN5,L16,GN5,GN4,L8,GN4
	DB	GN5,L16,GN5,NL,L8,NL,L4
	DB	GN4,LF8,CMGATE,OFF,AN4,L16+L1,SET_TFLG,1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E2	EQU	$
	DB	LRPAN,LSET
	DB	FEV,2
	DB	CMGATE,6
	DB	CN6,L16,CN6,NL,L4
	DB	CN6,L16,CN6,NL,L4
	DB	CN6,L16,CN6,NL,L8+L4,CMGATE,OFF
	DB	CN6,LF8,DN6,L16+L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E3	EQU	$
	DB	LRPAN,RSET
	DB	FEV,2
	DB	CMGATE,6
	DB	AN5,L16,AN5,NL,L4
	DB	AN5,L16,AN5,NL,L4
	DB	AN5,L16,AN5,NL,L8+L4,CMGATE,OFF
	DB	AN5,LF8,BN5,L16+L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  HORN  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2 (SUBHORN) >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E4	EQU	$
	DB	FEV,3
	DB	FVR,0DH,1,2,5
TAB8E1P	EQU	$
	DB	GN5,L8,CN6,BN5,GN5
	DB	CN6,BN5,GN5,CN6
	DB	BN5,L4,CN6,LF8,BN5,L16+L1
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8E2P	EQU	$
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8ED	EQU	$
	DB	S,L16,S,B,L8,B
	DB	S,L16,S,B,L8,B
	DB	S,L16,S,TP1,TP1,TP4
	DB	TP4,L16,TP4,TP4,S,LF8,L16+L1
	DB	CMEND


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB8E	EQU	$
;----------------< 59 Strings Ensemble 6 >----------------
fev00	equ	$
	CNF	5,7
	MD	1,0,2,0,0,0,1,0
	RSAR	0,31,0,14,0,14,0,14
	D1R	7,31,31,31
	D2R	0,0,0,0
	RRL	15,1,15,0,15,0,15,0
	TL	23,13,12,12
;----------------< @003 ( 日本ファルコム ) >----------------
fev01	equ	$
	CNF	2,7
	MD	1,6,12,3,4,1,1,3
	RSAR	2,28,3,27,2,28,3,26
	D1R	4,9,4,3
	D2R	3,1,3,0
	RRL	15,1,15,0,15,0,15,0
	TL	33,71,49,0
;----------------< 67 Trumpet 2 >----------------
fev02	equ	$
	CNF	5,7
	MD	1,0,1,0,1,0,1,0
	RSAR	2,14,1,18,0,20,1,12
	D1R	8,8,14,3
	D2R	0,0,0,0
	RRL	15,1,15,1,15,1,15,1
	TL	27,0,0,27
;----------------< 67 Trumpet 2 >----------------
fev03	equ	$
	CNF	5,7
	MD	1,0,1,0,1,0,1,0
	RSAR	2,14,1,18,0,20,1,12
	D1R	8,8,14,3
	D2R	0,0,0,0
	RRL	15,1,15,1,15,1,15,1
	TL	27,0,0,27
;----------------< 70 Trombone >----------------
fev04	equ	$
	CNF	5,7
	MD	1,0,2,0,2,0,2,0
	RSAR	0,16,1,16,1,16,1,16
	D1R	7,8,8,8
	D2R	1,0,0,0
	RRL	15,2,15,1,15,1,15,1
	TL	28,2,2,2

