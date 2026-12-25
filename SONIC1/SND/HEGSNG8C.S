*********************************************************
*		HEGSNG8C.S     ( Song Data )		*
*  			ORG. MDSNG11E.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S8C

	list off
	include	HEGeq.LIB
	include	HEGmcr.LIB
	include	HEGtb.LIB
	list on

;<<<<<<< S8C USE CHANNEL >>>>>>>>
FM8C	EQU	6		; FM Use Channel for S8C
PSG8C	EQU	3		; PSG Use Channel for S8C
;<<<<<<<<<< S8C TEMPO >>>>>>>>>>>
TP8C	EQU	2		; Tempo for S8C
DL8C	EQU	4		; Delay Counter for S8C
;<<<<<<<<< S8C FM BIAS >>>>>>>>>>
FB8CM	EQU	0E8H		; HARPSI
FB8CB	EQU	0E8H		; BASS
FB8CK1	EQU	0F4H		; BRASS 1
FB8CK2	EQU	0F4H		; STRINGS 1
FB8CK3	EQU	0F4H		; STRINGS 2
PB8CM	EQU	0D0H		; PSG 1
PB8CB	EQU	0D0H		; PSG 2 (BRASS 2)
PB8CK	EQU	0DCH		; PSG 3
;<<<<<<<<<<< S8C VOLM >>>>>>>>>>>
FA8CM	EQU	0FH	   	; HARPSI
FA8CB	EQU	08H	    	; BASS
FA8CK1	EQU	0FH	    	; BRASS 1
FA8CK2	EQU	12H	    	; STRINGS 1
FA8CK3	EQU	12H	    	; STRINGS 2
PA8CM	EQU	03H		; PSG 1
PA8CB	EQU	03H		; PSG 2 (BRASS 2)
PA8CK	EQU	01H		; PSG 3
;<<<<<<<<<<< S8C VIBR >>>>>>>>>>>
PV8CM	EQU	0		; PSG 1
PV8CB	EQU	0		; PSG 2
PV8CK	EQU	0		; PSG 3
;<<<<<<<<<<< S8C ENVE >>>>>>>>>>>
PE8CM	EQU	5		; PSG 1
PE8CB	EQU	5		; PSG 2
PE8CK	EQU	8		; PSG 3

;********************************
;*     HEADDER                  *
;********************************

S8C:
	TDW	TIMB8C,S8C		; Voice Top Address
	DB	FM8C,PSG8C,TP8C,DL8C	; FM Channel,PSG Channel,Tempo,Delay

	TDW	TAB8CD,S8C		; PCMDRUM Table Pointer
	DEFB	0,0			; Bias,Volm

	TDW	TAB8C4,S8C		; FM 0ch Table Pointer
	DEFB	FB8CK3,FA8CK3		; Bias,Volm

	TDW	TAB8C1,S8C		; FM 1ch Table Pointer
	DEFB	FB8CB,FA8CB		; Bias,Volm

	TDW	TAB8C2,S8C		; FM 2ch Table Pointer
	DEFB	FB8CK1,FA8CK1		; Bias,Volm

	TDW	TAB8C3,S8C		; FM 4ch Table Pointer
	DEFB	FB8CK2,FA8CK2		; Bias,Volm

	TDW	TAB8C0,S8C		; FM 5ch Table Pointer
	DEFB	FB8CM,FA8CM	 	; Bias,Volm

	TDW	TAB8C0P,S8C		; PSG 1ch Table Pointer
	DEFB	PB8CM,PA8CM,PV8CM,PE8CM	; Bias,Volm,Vibr,Enve

	TDW	TAB8C1P,S8C		; PSG 2ch Table Pointer
	DEFB	PB8CB,PA8CB,PV8CB,PE8CB	; Bias,Volm,Vibr,Enve

	TDW	TAB8C2P,S8C		; PSG 3ch Table Pointer
	DEFB	PB8CK,PA8CK,PV8CK,PE8CK	; Bias,Volm,Vibr,Enve

;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  HARPSI  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C0	EQU	$
	DB	FEV,5
T8C00	EQU	$
	DB	GF7,L4,GF7,GF7,GF7
	DB	CMVADD,2
	DB	CMCALL
	JDW	SUB8C00

	DB	AN6,GF6
	DB	GN6,GF6,EN6,GF6
	DB	AN6,GF6,GN6,GF6
	DB	DF7,GF6,EN6,GF6

	DB	CMCALL
	JDW	SUB8C00

	DB	BN6,GF6
	DB	AN6,GF6,GN6,GF6
	DB	AN6,GF6,BN6,GF6
	DB	DF7,BN6,FN7,DF7

	DB	CMVADD,-2
T8C0B	EQU	$
	DB	GF7,L16,DN7,L16,GF7,L16,DN7,L16
	DB	CMREPT,0,4
	JDW	T8C0B
	DB	CMJUMP
	JDW	T8C00
SUB8C00	EQU	$
	DB	BN6,L8,GF6,DN7,GF6
	DB	BN6,GF6,EN6,GF6
	DB	BN6,GF6,DN7,GF6
	DB	BN6,GF6,AN6,GF6
	DB	GN6,GF6
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BASS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C1	EQU	$
	DB	FEV,0
T8C10	EQU	$
	DB	SET_TFLG,1

	DB	GF4,L8,GF5,GF4,GF5
	DB	GF4,GF5,GF4,GF5

	DB	CMCALL
	JDW	SUB8C10
	DB	BN3,L8,EN4
	DB	EN4,L4,BN3,L8
	DB	CMCALL
	JDW	SUB8C10
	DB	EN4,L8,DN4
	DB	DN4,L4,DN4,L8
	DB	DF4,L1

	DB	SET_TFLG,1
	DB	CMJUMP
	JDW	T8C10
SUB8C10	EQU	$
	DB	BN3,L8,BN3,DN4,DN4
	DB	DF4,DF4,CN4,CN4
	DB	BN3,LF4,GF4,L8,BN4,L4,AN4
	DB	GN4,L8,GN4,L4,DN4,L8,GN4
	DB	GN4,L4,GF4,L8
	DB	EN4,EN4,L4
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 2 (BRASS 2) >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  BRASS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C1P	EQU	$
	DB	FDT,2
	DB	CMJUMP
	JDW	T8C20
TAB8C2	EQU	$
	DB	FEV,1
	DB	LRPAN,LSET
T8C20	EQU	$
	DB	NL,L1

	DB	CMCALL
	JDW	SUB8C20
	DB	EN5,LF4,NL,DN6,L16,NL,DF6,NL,AN5,LF4
	DB	CMCALL
	JDW	SUB8C20
	DB	EN5,L4,BN5,L16,NL,EN6,NL,EN6,L4,EN6,L16,NL,FN6,NL
	DB	FN6,L4,FN6,L16,NL
	DB	FS6,L1
	DB	CMJUMP
	JDW	T8C20
SUB8C20	EQU	$
	DB	NL,L2+L8,GF5,L16,NL,BN5,NL,DF6,NL,DN6,L1
	DB	NL,LF4,BN5,L16,NL,GN5,NL
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  STRINGS 2  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C4	EQU	$
	DB	FDT,3
	DB	CMJUMP
	JDW	T8C300
;<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<  STRINGS 1  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C3	EQU	$
	DB	LRPAN,RSET
T8C300	EQU	$
	DB	FEV,2
	DB	FVR,0CH,1,4,6
TAB8C0P	EQU	$
T8C30	EQU	$
	DB	NL,L1
	DB	CMCALL
	JDW	SUB8C30
	DB	EN7
	DB	CMCALL
	JDW	SUB8C30
	DB	EN7,L2,FN7
	DB	GF7,L1
	DB	CMJUMP
	JDW	T8C30
SUB8C30	EQU	$
	DB	BN6,L8_3,AN6,CN7,BN6,LF2
	DB	NL,L4,GF6,BN6,DF7
	DB	DN7,L1
	DB	CMRET
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  PSG 3  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8C2P	EQU	$
	DB	CMEND
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<  DRUMS  >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TAB8CD	EQU	$
	DB	TP1,L8,TP3,TP1,TP3,TP1,TP3,TP1,TP3
T8CD0	EQU	$
	DB	S,L4,S,L8_3,S,S,S,L8,S,L4,S,L8
	DB	S,LF4,S,L8,S,L4,S,L4
	DB	CMREPT,0,3
	JDW	T8CD0
	DB	S,L4,S,L8_3,S,S,S,L8,S,L4,S,L8
	DB	S,L8,S,L4,S,L8,S,L8,S,L4,S,L8
	DB	S,1,TP1,L8-1,TP3,L8,TP1,TP3,TP1,TP3,TP1,TP3
	DB	CMJUMP
	JDW	TAB8CD


;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<   VOICE     >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
TIMB8C	EQU	$
;----------------< 130 Electric Bass 1 >----------------
fev00	equ	$
	CNF	0,1
	MD	10,0,0,7,0,3,0,0
	RSAR	0,31,0,31,1,31,1,31
	D1R	18,14,10,10
	D2R	0,4,4,3
	RRL	15,2,15,2,15,2,15,2
	TL	36,45,19,0
;----------------< 66 Trumpet 1 >----------------
fev01	equ	$
	CNF	2,7
	MD	1,0,7,0,1,0,1,0
	RSAR	2,14,2,14,2,13,1,19
	D1R	14,14,14,3
	D2R	0,0,0,0
	RRL	15,1,15,15,15,1,15,0
	TL	24,40,39,0
;----------------< 43 Violin 1 >----------------
fev02	equ	$
	CNF	5,7
	MD	1,0,2,0,2,0,2,0
	RSAR	0,20,0,14,2,12,0,14
	D1R	8,5,2,5
	D2R	0,0,0,0
	RRL	15,1,15,1,15,1,15,1
	TL	26,18,39,0

;----------------< 123 Wood Bass >----------------
fev03	equ	$
	CNF	0,6
	MD	0,3,0,3,0,3,0,3
	RSAR	2,30,3,24,3,28,3,28
	D1R	14,10,4,5
	D2R	8,8,8,8
	RRL	15,11,15,11,15,11,15,11
	TL	20,60,20,0
;----------------< 128 Syn-Bass 4 REMAKE >----------------
fev04	equ	$
	CNF	1,7
	MD	1,0,1,5,0,0,0,0
	RSAR	0,31,1,31,1,31,1,31
	D1R	16,17,9,9
	D2R	7,0,0,0
	RRL	15,2,15,2,15,2,15,1	;2F,2F,2F,1F
	TL	20H,22H,20H,0		;20,22,20,80
;----------------< 116 Distortion Guitar 2 REMAKE >----------------
fev05	equ	$
	CNF	2,7
	MD	2,4,3,4,4,1,1,7
	RSAR	0,31,0,18,0,31,0,31
	D1R	4,2,4,10
	D2R	1,1,2,0BH
	RRL	15,1,15,1,15,1,15,1
	TL	26,22,25,0
