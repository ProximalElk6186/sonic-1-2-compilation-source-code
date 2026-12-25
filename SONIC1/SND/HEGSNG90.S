*********************************************************
*		HEGSNG90.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S90

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S90 USE CHANNEL >>>>>>>>
FM90	EQU	6		; FM Use Channel for S90
PSG90	EQU	3		; PSG Use Channel for S90
;<<<<<<<<<< S90 TEMPO >>>>>>>>>>>
TP90	EQU	1		; Tempo for S90
DL90	EQU	7		; Delay Counter for S90
;<<<<<<<<< S90 FM BIAS >>>>>>>>>>
FB90M	EQU	0E8H-3		; BRASS 1
FB90B	EQU	0E8H		; BRASS 2
FB90K1	EQU	0F4H		; BRASS 3
FB90K2	EQU	0F4H		; BRASS 1 SUB
FB90K3	EQU	0F4H		; BRASS 3 SUB
PB90M	EQU	0D0H		; PSG 1
PB90B	EQU	0DCH		; PSG 2
PB90K	EQU	0DCH		; PSG 3
;<<<<<<<<<<< S90 VOLM >>>>>>>>>>>
FA90M	EQU	08H	   	; FM Melo
FA90B	EQU	08H	    	; FM Bass
FA90K1	EQU	0FH	    	; FM Back 1
FA90K2	EQU	0FH	    	; FM Back 2
FA90K3	EQU	0AH	    	; FM Back 3
PA90M	EQU	3		; PSG 1
PA90B	EQU	6		; PSG 2
PA90K	EQU	0		; PSG 3
;<<<<<<<<<<< S90 VIBR >>>>>>>>>>>
PV90M	EQU	0		; PSG 1
PV90B	EQU	0		; PSG 2
PV90K	EQU	0		; PSG 3
;<<<<<<<<<<< S90 ENVE >>>>>>>>>>>
PE90M	EQU	5		; PSG 1
PE90B	EQU	5		; PSG 2
PE90K	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S90:
	TDW	TIMB90,S90		; Voice Top Address
	DB	FM90,PSG90,TP90,DL90	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB90D,S90		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB900,S90		; FM 0ch Table Pointer
	DEFB	FB90M,FA90M	 	; Bias,Volm

	TDW	TAB901,S90		; FM 1ch Table Pointer
	DEFB	FB90B,FA90B		; Bias,Volm

	TDW	TAB902,S90		; FM 2ch Table Pointer
	DEFB	FB90K1,FA90K1		; Bias,Volm

	TDW	TAB903,S90		; FM 4ch Table Pointer
	DEFB	FB90K2,FA90K2		; Bias,Volm

	TDW	TAB904,S90		; FM 5ch Table Pointer
	DEFB	FB90K3,FA90K3		; Bias,Volm

	TDW	TAB900P,S90		; PSG 1ch Table Pointer
	DEFB	PB90M,PA90M,PV90M,PE90M	; Bias,Volm,Vibr,Enve

	TDW	TAB901P,S90		; PSG 2ch Table Pointer
	DEFB	PB90B,PA90B,PV90B,PE90B	; Bias,Volm,Vibr,Enve

	TDW	TAB902P,S90		; PSG 3ch Table Pointer
	DEFB	PB90K,PA90K,PV90K,PE90K	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  SAX  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB900	EQU	$
	DB	FEV,0
	DB	NL,L1

T9000	EQU	$
	DB	CMBIAS,1
	DB	NL,L4,EF6,LF4,NL,L8,EF6,NL
	DB	EN6,L4,NL,L8,DF6,L2,NL,L8
	DB	CMREPT,0,3
	JDW	T9000
	DB	FN6,L8,NL,FN6,NL,FN6,NL,CN6,NL
	DB	BF5,L4,NL,L8,DN6,L8+L2+L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB901	EQU	$
	DB	FEV,1,CMVADD,2,CMBIAS,-12
	DB	SET_TFLG,1
	DB	AN5,L4,AF5,GN5,GF5,CMVADD,-2,CMBIAS,12
	DB	FEV,2
T9010	EQU	$
	DB	AN4,L8,NL,AN4,NL,EN4,NL,EN4,NL
	DB	GN4,LF4,GF4,L4,GN4,L8,GF4,L4
	DB	CMBIAS,1
	DB	CMREPT,0,3
	JDW	T9010
	DB	CMBIAS,-3

	DB	BN4,L8,NL,BN4,NL,GF4,NL,GF4,NL
	DB	EN5,L4,NL,L8,EF5,L8+L2+L1
	DB	SET_TFLG,1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MARIMBA 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB902	EQU	$
	DB	FEV,3
	DB	NL,L1
T9020	EQU	$
	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	DN6,LF4,DN6,L2+L8
	DB	CMREPT,0,3
	JDW	T9020

	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	GN6,L4,NL,L8,GN6,L8+L2
	DB	TIE,L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MARIMBA 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB903	EQU	$
	DB	FEV,3
	DB	NL,L1
T9030	EQU	$
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	BN5,LF4,BN5,L2+L8
	DB	CMREPT,0,3
	JDW	T9030
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	DN6,L4,NL,L8,DN6,L8+L2+L1
TAB904	EQU	$
TAB900P	EQU	$
TAB901P	EQU	$
TAB902P	EQU	$
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB90D	EQU	$
	DB	NL,L1
T90D0	EQU	$
	DB	B,L4,S
	DB	CMREPT,0,7*2
	JDW	T90D0
	DB	B,L4,S,L8,B,L4
	DB	CMEND


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB90	EQU	$
;----------------< 101 Saxophone 1 REMAKE >----------------
fev00	equ	$
	CNF	2,7
	MD	1,5,8,0,1,5,2,0
	RSAR	0,30,0,30,0,30,0,16
	D1R	31,31,31,15
	D2R	0,0,0,2
	RRL	15,0,15,0,15,0,15,1
	TL	24,36,34,1
;----------------< 144 Syn-Sound 11 REMAKE-BIAS-12 >----------------
fev01	equ	$
	CNF	3,7
	MD	2,5,1,3,1,3,1,5
	RSAR	0,18,0,20,0,18,0,20
	D1R	13,0,13,2
	D2R	0,0,0,1
	RRL	15,4,15,0,15,5,15,3
	TL	30,24,45,0
;----------------< @003 ( MOKO MOKO BASS ) >----------------
fev02	EQU	$
	CNF	2,7
	MD	1,6,12,3,4,1,1,3
	RSAR	2,28,3,27,2,28,3,26
	D1R	4,9,4,3
	D2R	3,1,3,0
	RRL	15,1,15,0,15,0,15,10
	TL	33,71,49,0
;----------------< 10 Electric Piano 3 REMAKE >----------------
fev03	equ	$
	CNF	4,3
	MD	15,6,1,0,1,2,1,7
	RSAR	2,31,3,27,2,30,1,30
	D1R	15,7,6,7
	D2R	8,10,11,0
	RRL	15,8,15,8,15,15,15,15
	TL	18H,13,26H,0
