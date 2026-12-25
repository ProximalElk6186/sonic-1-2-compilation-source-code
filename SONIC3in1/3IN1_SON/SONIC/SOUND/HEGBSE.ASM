;********************************************************
;*		HEGBSE.ASM	( SOUND S.E DATA )	*
;*  			ORG. M5SE10.ASM               	*
;*		HEDGE HOG                               *
;*		 for Mega Drive (68k)			*
;*			VER  1.1/1990.7.3		*
;*				BY        Y.Makino      *
;********************************************************


	list off
	include HEGeq.lib
	include HEGmcr.lib
	include HEGtb.lib
	list on

	public	SD0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚c‚O†¤…‚Ì—¬‚ê‚é‰¹i‘êj  †¤uƒhƒhƒhEEEv                    †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SD0:
	TDW	TIMBD0,SD0		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,4			; FLAG,CHIAN
	TDW	TABD00,SD0		; FM 1ch table pointer
	DEFB	00H,010H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABD00	EQU	$
	DB	FEV,0
	DB	0D0H,2
TD00	EQU	$
	DB	TIE,1
	DB	CMREPT,0,40H
	JDW	TD00
TD01	EQU	$
	DB	TIE,1,CMVADD,1,CMREPT,0,22H
	JDW	TD01
	DB	NL,1
	DB	BACKEND

;----------------- VOICE DATA ---------------
TIMBD0	EQU	$
	CNF	0,7
	MD	15,0,15,0,15,0,15,0
	RSAR	0,31,0,31,0,31,0,14
	D1R	0,0,0,0
	D2R	0,0,0,0
	RRL	15,0,15,0,15,0,15,1
	TL	0,0,0,0

