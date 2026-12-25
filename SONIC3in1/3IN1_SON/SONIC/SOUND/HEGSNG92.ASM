*********************************************************
*		HEGSNG92.S     ( Song Data )		*
*  			ORG. MDSNG111.S			*
*		'HEDGE'					*
*		 for Mega Drive (68k)			*
*			Ver  1.1 / 1990.7.3		*
*				       By Y.MAKINO	*
*********************************************************

	public	S92,TIMB92

	list off
	include	HEGEQ.LIB
	include	HEGMCR.LIB
	include	HEGTB.LIB
	list on


VOICE	MACRO	X1
	TDW	X1,S92
	ENDM

FMCH	MACRO	X1
	DB	X1
	ENDM

PSGCH	MACRO	X1
	DB	X1
	ENDM

TEMPO	MACRO	X1
	DB	X1
	ENDM

DELAY	MACRO	X1
	DB	X1
	ENDM

FMH	MACRO	X1,X2,X3
	TDW	X1,S92
	DB	X2,X3
	ENDM

PSGH	MACRO	X1,X2,X3,X4,X5
	TDW	X1,S92
	DB	X2,X3,X4,X5
	ENDM


;---------------------------------------;
;					;
;		 HEADER			;
;					;
;---------------------------------------;

S92:
	VOICE	TIMB92
	FMCH	6
	PSGCH	0
	TEMPO	1
	DELAY	2

	FMH	TAB92D,+00,+00H
	FMH	TAB920,+12,+08H
	FMH	TAB921,-24,+0EH
	FMH	TAB922,-12,+40H
	FMH	TAB924,+06,+11H
	FMH	TAB925,+12,+19H

;-----------------------------------------------;
;		     FM 0ch			;
;-----------------------------------------------;
TAB920	EQU	$
;	DB	FEV,90H
	DB	FEV,0
	DB	SET_TFLG,1
	DB	CMGATE,5
T9200	EQU	$
	DB	CMCALL
	JDW	SUB002
	DB	TEMPO_CHG,3
	DB	CMCALL
	JDW	SUB002
	DB	TEMPO_CHG,4
	DB	CMCALL
	JDW	SUB002
	DB	TEMPO_CHG,6
	DB	CMCALL
	JDW	SUB002
	DB	TEMPO_CHG,10
	DB	CMCALL
	JDW	SUB002
	DB	CN5,L8
	DB	SET_TFLG,1
	DB	CMEND

;-----------------------------------------------;
;		     FM 1ch			;
;-----------------------------------------------;
;	BASS

TAB921	EQU	$
;	DB	FEV,7BH
	DB	FEV,1
T9210	EQU	$
	DB	CMVADD,-1
	DB	CMCALL
	JDW	SUB001
	DB	CMREPT,0,10
	JDW	T9210
	DB	CN5,L8
	DB	CMEND

;-----------------------------------------------;
;		     FM 2ch			;
;-----------------------------------------------;
;	BACK

TAB922	EQU	$
;	DB	FEV,94H
	DB	FEV,2
T9220	EQU	$
	DB	CMVADD,-2
	DB	TIE,CN6,2,TIE,DF6,TIE,CN6,TIE,DF6,TIE
	DB	CN6,TIE,DF6,TIE,CN6,TIE,DF6
	DB	CMREPT,0,5*3*2
	JDW	T9220
	DB	CN6,L8
	DB	CMEND
;-----------------------------------------------;
;		     FM 4ch			;
;-----------------------------------------------;
;	MELO BACK

TAB924	EQU	$
;	DB	FEV,96H
	DB	FEV,3
	DB	CMGATE,5
	DB	NL,3
T9240	EQU	$
	DB	LRPAN,RSET,CN4,L8,CN5
	DB	LRPAN,LRSET,CN4,CN5
	DB	LRPAN,LSET,DF4,DF5
	DB	LRPAN,LRSET,DF4,DF5
	DB	CMREPT,0,10
	JDW	T9240
	DB	CMEND
;-----------------------------------------------;
;		     FM 5ch			;
;-----------------------------------------------;
;	MELO DELAY

TAB925	EQU	$
;	DB	FEV,90H
	DB	FEV,0
	DB	CMGATE,5
	DB	NL,4
T9250	EQU	$
	DB	LRPAN,LSET,CN4,L8,CN5
	DB	LRPAN,LSET,CN4,CN5
	DB	LRPAN,RSET,DF4,DF5
	DB	LRPAN,RSET,DF4,DF5
	DB	CMREPT,0,10
	JDW	T9250
	DB	CMEND
;-----------------------------------------------;
;		     DRUMS			;
;-----------------------------------------------;
TAB92D	EQU	$
	DB	S,L4,S,S,S
	DB	CMREPT,0,10
	JDW	TAB92D
	DB	S,L8
	DB	CMEND


SUB002	EQU	$
	DB	CN4,L8,CN5,CN4,CN5,DF4,DF5,DF4,DF5
SUB001	EQU	$
	DB	CN4,L8,CN5,CN4,CN5,DF4,DF5,DF4,DF5
	DB	CMRET

;---------------------------------------;
;					;
;		  VOICE			;
;					;
;---------------------------------------;
TIMB92	EQU	$
;----------------< 145 Syn-Sound 12 ( Organ Brass ) >----------------
fev00	equ	$
	CNF	4,7
	MD	1,3,2,5,0,5,0,3
	RSAR	1,18,1,19,1,18,1,19
	D1R	8,0,8,0
	D2R	4,0,4,0
	RRL	15,1,15,0,15,1,15,0
	TL	26,0,22,0
;----------------< 124 Fretless Bass >----------------
fev01	equ	$
	CNF	0,3
	MD	7,3,0,3,0,3,1,3
	RSAR	2,30,3,28,0,28,2,28
	D1R	13,6,4,1
	D2R	8,10,3,5
	RRL	15,11,15,11,15,3,15,2
	TL	44,34,20,0
;----------------< 149 Syn-Sound 16 >----------------
fev02	equ	$
	CNF	4,5
	MD	2,5,8,5,4,3,4,3
	RSAR	0,31,0,18,0,31,0,18
	D1R	0,10,0,10
	D2R	0,0,0,0
	RRL	15,0,15,1,15,0,15,1
	TL	21,2,20,2
;----------------< 151 Syn-Sound 18 >----------------
fev03	EQU	$
	CNF	7,0
	MD	4,3,1,3,4,5,1,5
	RSAR	0,20,0,20,0,20,0,20
	D1R	0,0,0,0
	D2R	0,0,0,0
	RRL	15,0,15,0,15,0,15,0
	TL	17,17,17,17


	IF	0
;----------------< 144 Syn-Sound 11 REMAKE-BIAS-12 >----------------
fev00	equ	$
	CNF	3,7
	MD	2,5,1,3,1,3,1,5
	RSAR	0,18,0,20,0,18,0,20
	D1R	13,0,13,2
	D2R	0,0,0,1
	RRL	15,4,15,0,15,5,15,3
	TL	30,24,45,0
	ENDIF
