*********************************************************
*		HEGSNG8B.S     ( Song Data )		*
*  			ORG. MDSNG11F.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S8B

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S8B USE CHANNEL >>>>>>>>
FM8B	EQU	6		; FM Use Channel for S8B
PSG8B	EQU	3		; PSG Use Channel for S8B
;<<<<<<<<<< S8B TEMPO >>>>>>>>>>>
TP8B	EQU	1		; Tempo for S8B
DL8B	EQU	5		; Delay Counter for S8B
;<<<<<<<<< S8B FM BIAS >>>>>>>>>>
FB8BM	EQU	0F4H		; MELO
FB8BB	EQU	0F4H		; BASS
FB8BK1	EQU	0F4H		; BRASS 1
FB8BK2	EQU	0F4H		; BRASS 2
FB8BK3	EQU	0F4H		; STRINGS
PB8BM	EQU	0D0H		; PSG 1
PB8BB	EQU	0DCH		; PSG 2
PB8BK	EQU	0		; PSG 3
;<<<<<<<<<<< S8B VOLM >>>>>>>>>>>
FA8BM	EQU	0EH	   	; Melo
FA8BB	EQU	09H	    	; Bass
FA8BK1	EQU	0DH	    	; BRASS 1
FA8BK2	EQU	0DH	    	; BRASS 2
FA8BK3	EQU	17H	    	; STRINGS
PA8BM	EQU	5		; PSG 1
PA8BB	EQU	5		; PSG 2
PA8BK	EQU	3		; PSG 3
;<<<<<<<<<<< S8B VIBR >>>>>>>>>>>
PV8BM	EQU	0		; PSG 1
PV8BB	EQU	0		; PSG 2
PV8BK	EQU	0		; PSG 3
;<<<<<<<<<<< S8B ENVE >>>>>>>>>>>
PE8BM	EQU	5		; PSG 1
PE8BB	EQU	5		; PSG 2
PE8BK	EQU	4		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S8B:
	TDW	TIMB8B,S8B		; Voice Top Address
	DB	FM8B,PSG8B,TP8B,DL8B	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB8BD,S8B		; FM 6ch Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB8B0,S8B		; FM 0ch Table Pointer
	DEFB	FB8BM,FA8BM	 	; Bias,Volm

	TDW	TAB8B1,S8B		; FM 1ch Table Pointer
	DEFB	FB8BB,FA8BB		; Bias,Volm

	TDW	TAB8B2,S8B		; FM 2ch Table Pointer
	DEFB	FB8BK1,FA8BK1		; Bias,Volm

	TDW	TAB8B3,S8B		; FM 4ch Table Pointer
	DEFB	FB8BK2,FA8BK2		; Bias,Volm

	TDW	TAB8B4,S8B		; FM 5ch Table Pointer
	DEFB	FB8BK3,FA8BK3		; Bias,Volm

	TDW	TAB8B0P,S8B		; PSG 1ch Table Pointer
	DEFB	PB8BM,PA8BM,PV8BM,PE8BM	; Bias,Volm,Vibr,Enve

	TDW	TAB8B1P,S8B		; PSG 2ch Table Pointer
	DEFB	PB8BB,PA8BB,PV8BB,PE8BB	; Bias,Volm,Vibr,Enve

	TDW	TAB8B2P,S8B		; PSG 3ch Table Pointer
	DEFB	PB8BK,PA8BK,PV8BK,PE8BK	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  MELO  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B0	EQU	$
	DB	FEV,3
	DB	NL,L1+L1
T8B00	EQU	$
	DB	CMCALL
	JDW	SUB8B00

	DB	NL,L1+L1
	DB	CMVADD,-5
	DB	NL,L4,EN6,L8,NL,BN6,EN6,L8,NL,L4
	DB	EN6,L8,NL,BN6,EN6,L8,NL,L2,CMVADD,5
	DB	NL,L4,AN3,NL,AN3
	DB	NL,LF2,FDT,2,CMVADD,8,AN2,L4+L1+L1
	DB	CMEND
SUB8B00	EQU	$
	DB	NL,L4,DF6,LF4+L16,NL,L16,DF6,L8,NL
	DB	DN6,L4+L16,NL,L16,BN5,L2,NL,L8
	DB	DF6,NL,DF6,NL,DF6,NL,AN5,NL
	DB	GN5,L4+L16,NL,L16,BN5,L2,NL,L8
	DB	CMREPT,0,2
	JDW	SUB8B00
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B1	EQU	$
	DB	FEV,1
	DB	SET_TFLG,1
	DB	NL,L1+L1
T8B10	EQU	$
	DB	AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	GN3,LF4,GF3,L4,GN3,L8,GF3,L4
	DB	AN3,L8,NL,AN3,NL,EN3,NL,EN3,NL
	DB	DN4,LF4,DF4,L4,DN4,L8,DF4,L4
	DB	CMREPT,0,2
	JDW	T8B10

	DB	GN3,L8,NL,EN3,NL,FN3,NL,GF3,NL
	DB	GN3,GN3,EN3,NL,FN3,NL,GN3,NL

	DB	EN3,NL,EN3,NL,AF3,NL,AF3,NL
	DB	BN3,NL,BN3,NL,DN4,NL,DN4,NL
	DB	NL,L4,AN2,LF4,NL,L8,AN2,LF4,AF3,AN3,L8,NL
	DB	CMVADD,-3,AN2,L4+L1+L1
	DB	SET_TFLG,1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B2	EQU	$
	DB	FEV,2
	DB	NL,L1+L1
T8B20	EQU	$
	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	DN6,LF4,DN6,L2+L8
	DB	EN6,L8,NL,EN6,NL,DF6,NL,DF6,NL
	DB	GN6,LF4,GN6,L2+L8
	DB	CMREPT,0,2
	JDW	T8B20
	
	DB	NL,L4,DN6,LF4,NL,L8,DN6,NL
	DB	DF6,LF4,DN6,DF6,L4
	DB	AF5,L2,BN5
	DB	DN6,AF6
	DB	NL,L4,EN6,NL,EN6,LF4,EF6,EN6,L8,NL
	DB	CMVADD,-8,FEV,1,FDT,3,AN2,L4+L1+L1
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 2(SUBSTRINGS)  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B3	EQU	$
	DB	FEV,2
	DB	NL,L1+L1
T8B30	EQU	$
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	BN5,LF4,BN5,L8+L2
	DB	DF6,L8,NL,DF6,NL,AN5,NL,AN5,NL
	DB	DN6,LF4,DN6,L8+L2
	DB	CMREPT,0,2
	JDW	T8B30

	DB	FDT,3,CMVADD,8
	DB	CMCALL
	JDW	SUB8B40
	DB	CMVADD,-16,FEV,1,FVR,0,1,6,4,AN2,L4+L1+L1
	DB	CMEND
SUB8B40	EQU	$
	DB	FEV,0
	DB	NL,L4,GN6,BN6,DN7
	DB	GF7,L4,NL,L8,GF7,L4,GN7,L8,GF7,L4
	DB	AF7,L1+L1
	DB	AN7,L4,NL,AN7,NL
	DB	NL,L8,AF7,LF4,AN7,L4
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  STRINGS(SUBMELO)  >>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B4	EQU	$
	DB	FEV,3,FDT,3,CMVADD,-9
	DB	NL,L1+L1
	DB	CMCALL
	JDW	SUB8B00

	DB	CMVADD,9
	DB	FVR,0,1,6,4
	DB	CMCALL
	JDW	SUB8B40
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1(BRASS 2)  >>>>>>>>>>>>>>>>>>>>>>>>
TAB8B0P	EQU	$
	DB	NL,L1+L1,NL,NL,NL,NL

	DB	NL,L4,BN5,LF4,NL,L8,BN5,NL
	DB	AN5,LF4,BN5,AN5,L4
	DB	EN5,L2,AF5
	DB	BN5,DN6
	DB	NL,L4,DF6,NL,DF6,LF4,CN6,DF6,L8
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2(SUBMELO)  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B1P	EQU	$
	DB	FDT,1
	DB	NL,L1+L1,NL,NL,NL,NL,NL
	DB	NL,L4,EN6,L8,NL,BN6,EN6,NL,L4
	DB	EN6,L8,NL,BN6,EN6,NL,L2
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8B2P	EQU	$
	DB	CMNOIS,NOIS7
T8B2P	EQU	$
	DB	CMGATE,3,0C6H,L4,CMGATE,0CH,L4,CMGATE,3,L4,CMGATE,0CH,L4
	DB	CMREPT,0,15
	JDW	T8B2P
	DB	CMGATE,3,0C6H,L8,CMGATE,0EH,LF4,CMGATE,3,L4,CMGATE,0FH,L4
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8BD	EQU	$
	DB	B,L4,S,B,S
	DB	B,L4,S,B,L8,NL,L16_3,S,S,S,LF8,S,L16
T8BD	EQU	$
	DB	B,L4,S,B,S
	DB	B,L4,S,B,S
	DB	B,L4,S,B,S
	DB	B,L4,S,B,L8,NL,L16_3,S,S,S,LF8,S,L16
	DB	CMREPT,0,3
	JDW	T8BD
	DB	B,L4,S,B,S,B,L8,S,LF4,S,L4,B
	DB	CMEND


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  VOICE   >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB8B	EQU	$
;----------------< 43 Violin 1 >----------------
fev00	equ	$
	CNF	5,7
	MD	1,0,2,0,2,0,2,0
	RSAR	0,20,0,14,2,12,0,14
	D1R	8,5,2,5
	D2R	0,0,0,0
	RRL	15,1,15,1,15,1,15,1
	TL	26,0,0,0
;----------------< 120 Chopper Bass 1 >----------------
fev01	EQU	$
	CNF	0,4
	MD	6,3,5,3,0,3,1,3
	RSAR	3,31,3,31,2,31,2,31
	D1R	7,6,9,6
	D2R	7,6,6,8
	RRL	15,2,15,1,15,1,15,15
	TL	25,55,19,0

;----------------< 66 Trumpet 1 >----------------
fev02	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,0
	RRL	15,1,15,15,15,1,15,0
	TL	24,40,39,0
;----------------< 101 Saxophone 1 REMAKE >----------------
fev03	equ	$
	CNF	2,7
	MD	1,5,8,0,1,5,2,0
	RSAR	0,30,0,30,0,30,0,16
	D1R	31,31,31,15
	D2R	0,0,0,2
	RRL	15,0,15,0,15,0,15,1
	TL	24,36,34,1

