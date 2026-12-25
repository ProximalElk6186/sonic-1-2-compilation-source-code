*********************************************************
*		HEGSNG8F.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S8F

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S8F USE CHANNEL >>>>>>>>
FM8F	EQU	6		; FM Use Channel for S8F
PSG8F	EQU	3		; PSG Use Channel for S8F
;<<<<<<<<<< S8F TEMPO >>>>>>>>>>>
TP8F	EQU	2		; Tempo for S8F
DL8F	EQU	13H		; Delay Counter for S8F
;<<<<<<<<< S8F FM BIAS >>>>>>>>>>
FB8FM	EQU	0E8H		; SAX
FB8FB	EQU	0F4H		; MARIMBA 1
FB8FK1	EQU	0F4H		; MARIMBA 2
FB8FK2	EQU	0F4H		; BRASS
FB8FK3	EQU	0DCH		; SUBBACK
PB8FM	EQU	0D0H		; PSG 1
PB8FB	EQU	0DCH		; PSG 2
PB8FK	EQU	0DCH		; PSG 3
;<<<<<<<<<<< S8F VOLM >>>>>>>>>>>
FA8FM	EQU	0AH	   	; FM Melo
FA8FB	EQU	0FH	    	; FM Bass
FA8FK1	EQU	0FH	    	; FM Back 1
FA8FK2	EQU	0DH	    	; FM Back 2
FA8FK3	EQU	16H	    	; FM Back 3
PA8FM	EQU	3		; PSG 1
PA8FB	EQU	6		; PSG 2
PA8FK	EQU	0		; PSG 3
;<<<<<<<<<<< S8F VIBR >>>>>>>>>>>
PV8FM	EQU	0		; PSG 1
PV8FB	EQU	0		; PSG 2
PV8FK	EQU	0		; PSG 3
;<<<<<<<<<<< S8F ENVE >>>>>>>>>>>
PE8FM	EQU	5		; PSG 1
PE8FB	EQU	5		; PSG 2
PE8FK	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S8F:
	TDW	TIMB8F,S8F		; Voice Top Address
	DB	FM8F,PSG8F,TP8F,DL8F	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB8FD,S8F		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB8F0,S8F		; FM 0ch Table Pointer
	DEFB	FB8FM,FA8FM	 	; Bias,Volm

	TDW	TAB8F1,S8F		; FM 1ch Table Pointer
	DEFB	FB8FB,FA8FB		; Bias,Volm

	TDW	TAB8F2,S8F		; FM 2ch Table Pointer
	DEFB	FB8FK1,FA8FK1		; Bias,Volm

	TDW	TAB8F3,S8F		; FM 4ch Table Pointer
	DEFB	FB8FK2,FA8FK2		; Bias,Volm

	TDW	TAB8F4,S8F		; FM 5ch Table Pointer
	DEFB	FB8FK3,FA8FK3		; Bias,Volm

	TDW	TAB8F0P,S8F		; PSG 1ch Table Pointer
	DEFB	PB8FM,PA8FM,PV8FM,PE8FM	; Bias,Volm,Vibr,Enve

	TDW	TAB8F1P,S8F		; PSG 2ch Table Pointer
	DEFB	PB8FB,PA8FB,PV8FB,PE8FB	; Bias,Volm,Vibr,Enve

	TDW	TAB8F2P,S8F		; PSG 3ch Table Pointer
	DEFB	PB8FK,PA8FK,PV8FK,PE8FK	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  SAX  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8F0	EQU	$
	DB	FEV,0
	DB	FVR,20H,1,4,5
	DB	NL,L4,DF6,LF4,NL,L8,DF6,NL
	DB	DN6,LF4,BN5,L2+L8
 	DB	DF6,L8,NL,DF6,NL,DF6,NL,AN5,NL
	DB	GN5,LF4,BN5,L4,NL,L4+L8

	DB	CN6,L8_3,NL,CN6,BN5,L8,NL,BF5,NL,AN5,NL
	DB	FVR,28H,1,18H,5
	DB	AF5,L1+L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MARINBA 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8F1	EQU	$
	DB	FEV,1
	DB	NL,1,EN7,L8,NL,EN7,NL,DF7,NL,DF7,NL
	DB	DN7,L4+LF8,DN7,L2+L16
	DB	EN7,L8,NL,EN7,NL,DF7,NL,DF7,NL
	DB	GN7,L4+LF8,GN7,L2+L16
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MARINBA 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8F2	EQU	$
	DB	FEV,1
	DB	DF7,L4,DF7,AN6,AN6
	DB	BN6,L4+LF8,BN6,L2+L16
	DB	DF7,L4,DF7,AN6,AN6
	DB	DN7,L4+LF8,DN7,L2+L16
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8F3	EQU	$
	DB	FEV,2
	DB	SET_TFLG,1,AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	GN3,L4+LF8,GF3,L4,GN3,L16,GF3,L4
	DB	AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	DN4,L4+LF8,DF4,L4,DN4,L16,DF4,L4

	DB	AN3,L8_3,NL,AN3,AF3,L8,NL,GN3,NL,GF3,NL
	DB	GF3,L1+L1,SET_TFLG,1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<< SUBBACK   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8F4	EQU	$
	DB	FEV,3
	DB	NL,L1
	DB	DN7,LF4,NL,L16,DN7,L2+L16
	DB	NL,L1
	DB	GN7,LF4,NL,L16,GN7,L2+L16
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1  >>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2  >>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>
TAB8F0P	EQU	$
TAB8F1P	EQU	$
TAB8F2P	EQU	$
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>
TAB8FD	EQU	$
	DB	NL,L2,B
	DB	CMREPT,0,4
	JDW	TAB8FD
	DB	CMEND


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB8F	EQU	$
;----------------< 101 Saxophone 1 REMAKE >----------------
fev00	equ	$
	CNF	2,7
	MD	1,5,8,0,1,5,2,0
	RSAR	0,30,0,30,0,30,0,16
	D1R	31,31,31,15
	D2R	0,0,0,2
	RRL	15,0,15,0,15,0,15,1
	TL	24,36,34,1
;----------------< 189 Marimba 3 >----------------
fev01	equ	$
	CNF	4,7
	MD	3,3,0,3,3,7,0,7
	RSAR	2,20,2,31,2,22,2,31
	D1R	18,0,20,15
	D2R	4,10,4,13
	RRL	15,2,15,0,15,4,15,2
	TL	51,0,26,0
;----------------< 66 Trumpet 1 REMAKE >----------------
fev02	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,7
	RRL	15,1,15,15,15,1,15,0
	TL	1CH,28H,27H,0
;----------------< 34 Electric Organ 3 >----------------
fev03	equ	$
	CNF	7,3
	MD	6,6,1,3,3,5,2,2
	RSAR	0,28,2,24,0,31,0,31
	D1R	18,15,15,15
	D2R	0,0,0,0
	RRL	15,15,15,0,15,0,15,0
	TL	12,13,10,11
