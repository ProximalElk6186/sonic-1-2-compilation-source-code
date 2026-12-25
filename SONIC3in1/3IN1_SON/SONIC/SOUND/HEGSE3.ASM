;********************************************************
;*		HEGSE.ASM	( SOUND S.E DATA )	*
;*  			ORG. M5SE10.ASM               	*
;*		HEDGE HOG                               *
;*		 for Mega Drive (68k)			*
;*			VER  1.1/1990.7,3		*
;*				BY        Y.Makino      *
;********************************************************


	list off
	include HEGeq.lib
	include HEGmcr.lib
	include HEGtb.lib
	list on

	public	SC0,SC1,SC2,SC3,SC4,SC5,SC6,SC7,SC8,SC9,SCA,SCB,SCC,SCD,SCE,SCF

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²
;†¤‚r‚b‚O†¤‚±‚¤‚à‚è‚Ì”ò‚Ô‰¹@@†¤uƒpƒbƒT@ƒpƒbƒTv                  †¤
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º
SC0:
	TDW	TIMBC0,SC0		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABC00,SC0		; FM 1ch table pointer
	DEFB	0,3		 	; bias,volm

;----------------- TABLE DATA -------------------
TABC00	EQU	$
	DB	FEV,0
TC0	EQU	$
	DB	94H,5,NL,5,94H,4,NL,4
	DB	CMEND
	
;----------------- VOICE DATA ---------------
TIMBC0	EQU	$
	CNF	0,7
	MD	8,0,8,0,8,0,8,0
	RSAR	0,31,0,31,0,31,0,14
	D1R	0,0,0,0
	D2R	0,0,0,0
	RRL	15,0,15,0,15,0,15,1
	TL	0,0,0,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚P†¤ƒGƒlƒ~[”š”­‰¹  ‚Q  †¤uƒ|ƒD[ƒ“v@@                    †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC1:
	TDW	TIMBC1,SC1		; VOICE TOP ADDR.
	DB	1,2			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABC10,SC1		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

	DB	80H,C0H			; FLAG,CHIAN
	TDW	TABC11,SC1		; FM 1ch table pointer
	DEFB	0,2		 	; bias,volm

;----------------- TABLE DATA -------------------
TABC10	EQU	$
	DB	FVR,3,1,72H,0BH,FEV,0
	DB	0BAH,16H
	DB	CMEND
TABC11	EQU	$
	DB	EV,1,CMNOIS,NOIS7
	DB	B0H,1BH
	DB	CMEND

TIMBC1	EQU	$
;----------------< 45 Snare Drum ( X68000 ) >----------------
	CNF	4,7
	MD	15,0,1,0,3,0,1,0
	RSAR	0,31,0,31,0,31,0,31
	D1R	25,18,25,0EH
	D2R	5,18,0,15
	RRL	15,0,15,7,15,15,15,15
	TL	0,0,0,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚Q†¤”Žš‚Ì‰¹@@@@@@†¤uƒvƒbv@@                        †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC2:
	TDW	TIMBC2,SC2		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABC20,SC2		; FM 1ch table pointer
	DEFB	12,8		 	; bias,volm

;----------------- TABLE DATA ---------------
TABC20	EQU	$
	DB	FEV,0
	DB	0BAH,8,0BAH,25H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBC2	EQU	$
	DB	$14
	DB	$25,$33,$36,$11
	DB	$1F,$1F,$1F,$1F
	DB	$15,$18,$1C,$13
	DB	$0B,$08,$0D,$09
	DB	$0F,$9F,$8F,$0F
	DB	$24,$05,$0A,$80

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚R†¤ƒŠƒ“ƒO‚É”ò‚Ñž‚Þ‰¹@†¤uƒoƒqƒ…[ƒ“v                      †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC3:
	TDW	TIMBC3,SC3		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,4			; FLAG,CHIAN
	TDW	TABC30,SC3		; FM 1ch table pointer
	DEFB	0CH,0		 	; bias,volm

	DB	80H,5			; FLAG,CHIAN
	TDW	TABC31,SC3		; FM 1ch table pointer
	DEFB	0,13H		 	; bias,volm

;----------------- TABLE DATA -------------------
TABC30	EQU	$
	DB	FEV,1
	DB	NL,1,0A2H,8H
	DB	FEV,0
	DB	CMTAB,0ADH,26H
	DB	CMEND
TABC31	EQU	$
	DB	FEV,2,FVR,6,1,3,0FFH,NL,10
TC311	EQU	$
	DB	0C3H,6
	DB	CMREPT,0,5
	JDW	TC311
	DB	0C3H,17H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBC3	EQU	$
	DB	$30
	DB	$30,$5C,$34,$30
	DB	$9E,$A8,$AC,$DC
	DB	$0E,$0A,$04,$05
	DB	$08,$08,$08,$08
	DB	$BF,$BF,$BF,$BF
	DB	$24,$1C,$04,$80

	DB	$30
	DB	$30,$5C,$34,$30
	DB	$9E,$A8,$AC,$DC
	DB	$0E,$0A,$04,$05
	DB	$08,$08,$08,$08
	DB	$BF,$BF,$BF,$BF
	DB	$24,$2C,$04,$80

	DB	$04
	DB	$37,$72,$77,$49
	DB	$1F,$1F,$1F,$1F
	DB	$07,$0A,$07,$0D
	DB	$00,$0B,$00,$0B
	DB	$1F,$0F,$1F,$0F
	DB	$13,$81,$13,$88

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚S†¤ƒGƒlƒ~[”š”­‰¹  ‚R  †¤uƒ{ƒ“v                            †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC4:
	TDW	TIMBC4,SC4		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABC40,SC4		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

		;------ TABLE DATA --------
TABC40	EQU	$
	DB	FEV,0
	DB	8AH,22H			;83H-> ~8AH
	DB	CMEND

		;------- VOICE DATA --------
TIMBC4	EQU	$
;----------------< 50 Bongo ( X68000 ) (Remake)>----------------
	CNF	2,31
	MD	1,2,0,3,0,1,2,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	5,24,5,10H
	D2R	11,31,16,10H
	RRL	15,1,15,2,15,4,15,2
	TL	0DH,07H,04H,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚T†¤ƒXƒRƒAWŒv‰¹        †¤uƒaƒƒƒŠƒ“v                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC5:
	TDW	TIMBC5,SC5		; VOICE TOP ADDR.

	DB	1,3			; BASE,USE CHAN NO

	DB	80H,005H		; FLAG,CHAN
	TDW	TABC50,SC5		; FM 1ch TABLE POINTER
	DEFB	0,0		 	; BIAS,VOLM

	DB	80H,004H		; FLAG,CHAN
	TDW	TABC52,SC5		; FM 1ch TABLE POINTER
	DEFB	0,0		 	; BIAS,VOLM

	DB	80H,0C0H		; FLAG,CHAN
	TDW	TABC51,SC5		; FM 1ch TABLE POINTER
	DEFB	0,0		 	; BIAS,VOLM

;----------------- TABLE DATA -------------------
TABC50	EQU	$
	DB	FEV,0
	DB	8AH,8,NL,2,8AH,8
	DB	CMEND
TABC52	EQU	$
	DB	FEV,1,NL,12H
	DB	0C6H,55H
	DB	CMEND
TABC51	EQU	$
	DB	EV,2
	DB	CMNOIS,NOIS7,NL,2
TC50	EQU	$
	DB	0C2H,5,0C4H,4,0C2H,5,0C4H,4
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBC5	EQU	$
;----------------< 50 Bongo ( X68000 ) >----------------
FEV00	EQU	$
	CNF	3,7
	MD	3,0,2,0,2,0,6,0
	RSAR	0,24,0,26,0,26,2,22
	D1R	23,14,10,16
	D2R	0,0,0,0
	RRL	15,15,15,15,15,15,15,15
	TL	0,40,57,0
;----------------< 54 Tubular Bells ( X68000 ) >----------------
FEV01	EQU	$
	CNF	4,0
	MD	7,3,2,7,7,7,25,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	7,10,7,13
	D2R	0,0BH,0,0BH
	RRL	15,1,15,0,15,1,15,0
	TL	35,0,35,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²
;™†¤‚r‚b‚U†¤ƒŠƒ“ƒO‚Ì‚¿‚ç‚Î‚è‰¹  †¤uƒ`ƒƒƒŠƒŠƒŠ[ƒ“v                  †¤
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º
SC6:
	TDW	TIMBC6,SC6		; VOICE TOP ADDR.

	DB	1,2			; BASE,USE CHAN NO

	DB	80H,4			; FLAG,CHAN
	TDW	TABC60,SC6		; FM 1ch TABLE POINTER
	DEFB	0,005H		 	; BIAS,VOLM

	DB	80H,5			; FLAG,CHAN
	TDW	TABC61,SC6		; FM 1ch TABLE POINTER
	DEFB	0,008H		 	; BIAS,VOLM

;----------------- TABLE DATA ---------------
TABC60	EQU	$
	DB	FEV,0
TC60	EQU	$
	DB	0C6H,2,5,5,5,5,5,5,3AH
	DB	CMEND
TABC61	EQU	$
	DB	FEV,0
	DB	NL,2,0C4H,2,5,15H,2,5,32H
	DB	CMEND
;	DB	NL,2
;	DB	CMJUMP
;	JDW	TABC60

;----------------- VOICE DATA ---------------
TIMBC6	EQU	$
;----------------< 54 Tubular Bells ( X68000 ) >----------------
	CNF	4,0
	MD	7,3,2,7,7,7,25,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	7,10,7,13
	D2R	0,0BH,0,0BH
	RRL	15,1,15,0,15,1,15,0
	TL	35,0,35,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚V†¤’Ý‚è“VˆäŠª‚«‚Æ‚è‰¹@†¤uƒJƒ‰ƒJƒ‰ƒJƒ‰v@@@              †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC7:
	TDW	TIMBC7,SC7		; VOICE TOP ADDR.

	DB	1,1			; BASE,USE CHAN NO
	DB	80H,5			; FLAG,CHAN
	TDW	TABC70,SC7		; FM 1ch TABLE POINTER
	DEFB	0,0		 	; BIAS,VOLM

;----------------- TABLE DATA ---------------
TABC70	EQU	$
	DB	FEV,0
TC70	EQU	$
	DB	0BEH,5,NL,4,0BEH,4,NL,4
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBC7	EQU	$
	DB	$28
	DB	$2F,$5F,$37,$2B
	DB	$1F,$1F,$1F,$1F
	DB	$15,$15,$15,$13
	DB	$13,$0C,$0D,$10
	DB	$2F,$2F,$3F,$2F
	DB	$00,$10,$1F,$80

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚W†¤‰Š@@@            †¤uƒuƒH[v                          †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC8:
	TDW	TIMBC8,SC8		; VOICE TOP ADDR.

	DB	1,1			; BASE,USE CHAN NO

	DB	80H,0C0H		; FLAG,CHAN
	TDW	TABC80,SC8		; FM 1ch TABLE POINTER
	DEFB	0,0		 	; BIAS,VOLM

		;------ TABLE DATA --------
TABC80	EQU	$
	DB	EV,0,CMNOIS,NOIS7
	DB	0A7H,25H
	DB	CMEND

		;------ VOICE DATA --------
TIMBC8	EQU	$

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚X†¤“_”‚Ì‚Å‚é‰¹@@    †¤uƒpƒDƒH[ƒ“v@                    †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SC9:
	TDW	TIMBC9,SC9			; VOICE TOP ADDR.
	DB	1,1				; BASE,USE CHAN NO

	DB	80H,5				; FLAG,CHAN
	TDW	TABC91,SC9			; TABLE POINTER
	DEFB	0EH,0		 		; BIAS,VOLM

	;---------- TABLE DATA ----------
TABC91	EQU	$
	DB	FEV,0,FVR,1,1,33H,18H
	DB	0B9H,1AH
	DB	CMEND

		;------- VOICE DATA --------
TIMBC9	EQU	$
	DB	$3B
	DB	$0A,$31,$05,$02
	DB	$5F,$5F,$5F,$5F
	DB	$04,$14,$16,$0C
	DB	$00,$04,$00,$00
	DB	$1F,$6F,$D8,$FF
	DB	$03,$25,$00,$80

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚`†¤‰æ–Ê‚«‚è‚©‚¦‰¹      †¤uƒ^ƒbƒ^ƒbƒ^ƒbvuƒVƒƒƒRƒVƒƒƒRv@@†¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCA:
	TDW	TIMBCA,SCA		; VOICE TOP ADDR.

	DB	1,1			; BASE,USE CHAN NO
	DB	80H,05H			; FLAG,CHAN
	TDW	TABCA0,SCA		; FM 1ch TABLE POINTER
	DEFB	0,2		 	; BIAS,VOLM

;----------------- TABLE DATA -------------------
TABCA0	EQU	$
	DB	FEV,0
	DB	FVR,1,1,5BH,2
	DB	0CCH,65H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBCA	EQU	$
	DB	$20
	DB	$36,$35,$30,$31
	DB	$41,$49,$3B,$4B
	DB	$09,$06,$09,$08
	DB	$01,$03,$02,$A9
	DB	$0F,$0F,$0F,$0F
	DB	$29,$27,$23,$80

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚a†¤”š”­‰¹@iŒyj@@@†¤uƒhƒbƒJ[ƒ“v@                    †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCB:
	TDW	TIMBCB,SCB		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABCB2,SCB		; FM 1ch table pointer
	DEFB	00H,000H	 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABCB1,SCB		; FM 1ch table pointer
	DEFB	00H,000H	 	; bias,volm

		;------ TABLE DATA --------
TABCB2	EQU	$
TCB0	EQU	$
	DB	FEV,0
	DB	FVR,3,1,20H,4
TCB2	EQU	$
	DB	81H,24,CMVADD,0AH,CMREPT,0,6
	JDW	TCB2
	DB	CMEND

TABCB1	EQU	$
	DB	FVR,1,1,15,5,CMNOIS,NOIS7
TCB1	EQU	$
	DB	0B0h,24,TIE,PVADD,3,CMREPT,0,5
	JDW	TCB1
	DB	CMEND

		;------- VOICE DATA --------
TIMBCB	EQU	$
	CNF	1,31
	MD	1,2,0,3,0,1,2,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	5,24,9,2
	D2R	11,31,16,5
	RRL	15,1,15,2,15,4,15,2
	TL	0EH,07H,04H,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚b†¤ƒX[ƒp[ƒWƒƒƒ“ƒv@@†¤uƒsƒ…[v                          †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCC:
	TDW	TIMBCC,SCC		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,4			; FLAG,CHIAN
	TDW	TABCC0,SCC		; FM 1ch table pointer
	DEFB	000H,002H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABCC0	EQU	$
	DB	FEV,0
	DB	NL,1
	DB	FVR,3,1,5DH,0FH
	DB	0B0H,0CH
	DB	VROFF
TACC	DB	CMTAB,CMVADD,2,0BDH,2
	DB	CMREPT,0,19H
	JDW	TACC
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBCC	EQU	$
;----------------< 120 Chopper Bass 1 (REMAKE) >----------------
fev77	EQU	$
	CNF	0,4
	MD	6,3,5,3,0,3,1,3
	RSAR	3,31,3,31,2,31,2,31
	D1R	7,6,9,6
	D2R	7,6,6,8
	RRL	15,2,15,1,15,1,15,15
	TL	22,48,19,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚b‚c†¤ƒXƒRƒAƒJƒEƒ“ƒg@@@†¤uƒsƒbv@@@@@@@              †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCD:
	TDW	TIMBCD,SCD		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABCD0,SCD		; FM 1ch table pointer
	DEFB	000H,000H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABCD0	EQU	$
	DB	0BBH,2
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBCD	EQU	$

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚d†¤*ƒAƒCƒeƒ€‚ðŽæ‚é‰¹@ †¤uƒLƒ‰ƒ“@ƒLƒ‰ƒ“v                  †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCE:
	TDW	TIMBCE,SCE		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,4			; FLAG,CHIAN
	TDW	TABCE0,SCE		; FM 1ch table pointer
	DEFB	000H,005H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABCE0	EQU	$
	DB	FEV,0,LRPAN,LSET
	DB	0C1H,4H,0C4H,5H,0C9H,1BH
	DB	CMEND
	
;----------------- VOICE DATA ---------------
TIMBCE	EQU	$
;----------------< 54 Tubular Bells ( X68000 ) >----------------
	CNF	4,0
	MD	7,3,2,7,7,7,25,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	7,10,7,13
	D2R	0,0BH,0,0BH
	RRL	15,1,15,0,15,1,15,0
	TL	35,0,35,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚b‚e†¤ƒJƒ“ƒoƒ“‚Ì‰ñ‚é‰¹    †¤@@@@@@@@@@@              †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SCF:
	TDW	TIMBCF,SCF		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,4			; FLAG,CHIAN
	TDW	TABCF0,SCF		; FM 1ch table pointer
	DEFB	27H,3		 	; bias,volm

	DB	80H,5			; FLAG,CHIAN
	TDW	TABCF1,SCF		; FM 1ch table pointer
	DEFB	27H,0		 	; bias,volm

;----------------- TABLE DATA -------------------
TABCF0	EQU	$
	DB	NL,4
TABCF1	EQU	$
	DB	FEV,0
TCF0	EQU	$
	DB	0B4H,5,CMVADD,2
	DB	CMREPT,0,15H
	JDW	TCF0
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBCF	EQU	$
;-----------< SUZU NO MOTO (REMAKE) >-------------
	DB	0F4H
	DB	006H,004H,00FH,00EH
	DB	01FH,01FH,01FH,01FH
	DB	000H,000H,00BH,00BH
	DB	000H,000H,005H,008H
	DB	00FH,00FH,0FFH,0FFH
	DB	00CH,08BH,003H,080H
