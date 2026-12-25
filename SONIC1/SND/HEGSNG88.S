*********************************************************
*		HEGSNG88.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1988.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S88

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S88 USE CHANNEL >>>>>>>>
FM88	EQU	6		; FM Use Channel for S88
PSG88	EQU	3		; PSG Use Channel for S88
;<<<<<<<<<< S88 TEMPO >>>>>>>>>>>
TP88	EQU	2		; Tempo for S88
DL88	EQU	5		; Delay Counter for S88
;<<<<<<<<< S88 FM BIAS >>>>>>>>>>
FB88M	EQU	0E8H		; BRASS 1
FB88B	EQU	0E8H		; BRASS 2
FB88K1	EQU	0E8H		; BRASS 3
FB88K2	EQU	0E8H		; BRASS 1 SUB
FB88K3	EQU	0E8H		; BRASS 3 SUB
PB88M	EQU	0D0H		; PSG 1
PB88B	EQU	0DCH		; PSG 2
PB88K	EQU	0DCH		; PSG 3
;<<<<<<<<<<< S88 VOLM >>>>>>>>>>>
FA88M	EQU	10H	   	; FM Melo
FA88B	EQU	10H	    	; FM Bass
FA88K1	EQU	10H	    	; FM Back 1
FA88K2	EQU	10H	    	; FM Back 2
FA88K3	EQU	10H	    	; FM Back 3
PA88M	EQU	6		; PSG 1
PA88B	EQU	6		; PSG 2
PA88K	EQU	0		; PSG 3
;<<<<<<<<<<< S88 VIBR >>>>>>>>>>>
PV88M	EQU	0		; PSG 1
PV88B	EQU	0		; PSG 2
PV88K	EQU	0		; PSG 3
;<<<<<<<<<<< S88 ENVE >>>>>>>>>>>
PE88M	EQU	5		; PSG 1
PE88B	EQU	5		; PSG 2
PE88K	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S88:
	TDW	TIMB88,S88		; Voice Top Address
	DB	FM88,PSG88,TP88,DL88	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB88D,S88		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB880,S88		; FM 0ch Table Pointer
	DEFB	FB88M,FA88M	 	; Bias,Volm

	TDW	TAB881,S88		; FM 1ch Table Pointer
	DEFB	FB88B,FA88B		; Bias,Volm

	TDW	TAB882,S88		; FM 2ch Table Pointer
	DEFB	FB88K1,FA88K1		; Bias,Volm

	TDW	TAB883,S88		; FM 4ch Table Pointer
	DEFB	FB88K2,FA88K2		; Bias,Volm

	TDW	TAB884,S88		; FM 5ch Table Pointer
	DEFB	FB88K3,FA88K3		; Bias,Volm

	TDW	TAB880P,S88		; PSG 1ch Table Pointer
	DEFB	PB88M,PA88M,PV88M,PE88M	; Bias,Volm,Vibr,Enve

	TDW	TAB881P,S88		; PSG 2ch Table Pointer
	DEFB	PB88B,PA88B,PV88B,PE88B	; Bias,Volm,Vibr,Enve

	TDW	TAB882P,S88		; PSG 3ch Table Pointer
	DEFB	PB88K,PA88K,PV88K,PE88K	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1 SUB  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB883	EQU	$
	DB	FDT,3,LRPAN,RSET
	DB	CMJUMP
	JDW	BRASS_1
TAB880	EQU	$
	DB	LRPAN,LSET
BRASS_1	EQU	$
	DB	FEV,0,CMGATE,6
	DB	EN7,L8,L16,L16,L8,L8
	DB	CMGATE,OFF,GF7,LF8,DN7,DF7,L8
	DB	EN7,L2
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB881	EQU	$
	DB	FEV,1,CMGATE,6
	DB	SET_TFLG,1,CS7,L8,L16,L16,L8,L8
	DB	CMGATE,OFF,DN7,LF8,BN6,AN6,L8
	DB	CS7,L2,SET_TFLG,1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB884	EQU	$
	DB	FDT,3,LRPAN,RSET
	DB	CMJUMP
	JDW	BRASS_3
TAB882	EQU	$
	DB	LRPAN,LSET
BRASS_3	EQU	$
	DB	FEV,2
	DB	AN4,L4,NL,L8,AN4,GN4,NL,L16,GN4,L8,NL,L16
	DB	GN4,L8
	DB	AN4,L2
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1 (SUBBRASS 2 )  >>>>>>>>>>>>>>>>>>>>>>>>
TAB880P	EQU	$
	DB	CMGATE,6,CS7,L8,L16,L16,L8,L8
	DB	CMGATE,OFF,DN7,LF8,BN6,AN6,L8
	DB	CS7,L2
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB881P	EQU	$
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB882P	EQU	$
	DB	CMEND

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB88D	EQU	$
	DB	TP1,LF4,L8,TP4,LF8,LF8,L8
	DB	TP1,L8,TP3,TP1,TP3,TP1,L4
	DB	ITEM_END

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB88	EQU	$
;----------------< 66 Trumpet 1 REMAKE >----------------
fev00	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,0
	RRL	15,1,15,15,15,1,15,0
	TL	24,4EH,22,0		;24,40,39,0
;----------------< 66 Trumpet 1 >----------------
fev01	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,0
	RRL	15,1,15,15,15,1,15,0
	TL	24,40,39,0
;----------------< 66 Trumpet 1 REMAKE >----------------
fev02	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,7
	RRL	15,1,15,15,15,1,15,0
	TL	24,40,39,0
