;********************************************************
;*		HEGSE.ASM	( SOUND S.E DATA )	*
;*  			ORG. M5SE11.ASM               	*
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

	public	SA0,SA1,SA2,SA3,SA4,SA5,SA6,SA7,SA8,SA9,SAA,SAB,SAC,SAD,SAE,SAF


;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚O„ ƒvƒŒƒCƒ„[@ƒWƒƒƒ“ƒv†¤uƒsƒ‡[ƒ“v@                      †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA0:

	TDW	TIMBA0,SA0		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,080H		; FLAG,CHIAN
	TDW	TABA00,SA0		; FM 1ch table pointer
	DEFB	0F4H,0		 	; bias,volm


;----------------- TABLE DATA ----------------
TABA00	EQU	$
	DB	EV,0
	DB	9EH,5
	DB	FVR,2,1,F8H,65H
	DB	A3H,15H
	DB	CMEND

TIMBA0	EQU	$

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚P†¤ƒZ[ƒu‰¹          @†¤@uƒsƒ“ƒ|ƒ“v@@@@@@@@@@@†¤
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  

SA1:
	TDW	TIMBA1,SA1		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABA11,SA1		; FM 1ch table pointer
	DEFB	0,1		 	; bias,volm

;----------------- TABLE DATA -------------------
TABA11	EQU	$
	DB	FEV,0
	DB	0BDH,6,0BAH,16H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA1	EQU	$
	DB	$3C
	DB	$05,$01,$0A,$01
	DB	$56,$5C,$5C,$5C
	DB	$0E,$11,$11,$11
	DB	$09,$0A,$06,$0A
	DB	$4F,$3F,$3F,$3F
	DB	$17,$80,$20,$80

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚Q†¤‚Ô‚Â‚©‚è‰¹@        †¤uƒhƒJƒ“v @@@@@               †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA2:
	TDW	TIMBA2,SA2			; VOICE TOP ADDR.
	DB	1,1				; base,use chian no

	DB	80H,0C0H			; FLAG,CHIAN
	TDW	TABA20,SA2			; FM 1ch table pointer
	DEFB	00H,0		 		; bias,volm

		;------ TABLE DATA --------
TABA20	EQU	$
	DB	FVR,1,1,0F0H,8,CMNOIS,NOIS7
	DB	0C0H,4,0CAH,4
TA20	EQU	$
	DB	0C0H,1,PVADD,1,CMREPT,0,6
	JDW	TA20
	DB	CMEND

		;------- VOICE DATA --------
TIMBA2	EQU	$

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚R†¤ƒoƒEƒ“ƒh‰¹          †¤uƒ{ƒˆƒ“v@                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA3:
	TDW	TIMBA3,SA3		; VOICE TOP ADDR.
	DB	1,1			; base,use chian no
	
	DB	80H,5			; FLAG,CHIAN
	TDW	TABA30,SA3		; FM 1ch table pointer
	DEFB	0F4H,000H	 	; bias,volm

		;------ TABLE DATA --------
TABA30	EQU	$
	DB	FEV,0
	DB	B0H,7H,CMTAB,ADH
TA30	EQU	$
	DB	1,CMVADD,1,CMREPT,0,2FH
	JDW	TA30
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA3	EQU	$
;----------------< 123 Wood Bass >----------------
	CNF	0,6
	MD	0,3,0,3,0,3,0,3
	RSAR	2,30,3,24,3,28,3,28
	D1R	14,10,4,5
	D2R	8,8,8,8
	RRL	15,11,15,11,15,11,15,11
	TL	20,60,20,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚S†¤Ž~‚Ü‚è‰¹            †¤uƒLƒL[ƒbv                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA4:
	TDW	TIMBA4,SA4		; VOICE TOP ADDR.
	DB	1,2			; base,use chian no

	DB	80H,0A0H		; FLAG,CHIAN
	TDW	TABA40,SA4		; FM 1ch table pointer
	DEFB	0F4H,0		 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABA41,SA4		; FM 1ch table pointer
	DEFB	0F4H,0		 	; bias,volm

;----------------- TABLE DATA --------------

TABA40	EQU	$
	DB	EV,0
	DB	0AFH,1,NL,0AFH,NL,3
TA40	EQU	$
	DB	0AFH,1,NL,1
	DB	CMREPT,0,0BH
	JDW	TA40
	DB	CMEND


TABA41	EQU	$
	DB	EV,0
	DB	NL,1,0ADH,NL,0ADH,NL,3
TA41	EQU	$
	DB	0ADH,1,NL,1
	DB	CMREPT,0,0BH
	JDW	TA41
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA4	EQU	$

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚T†¤”R‚¦‚é‰¹@@@@    †¤uƒ{ƒbv@@                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA5:
	TDW	TIMBA5,SA5			; VOICE TOP ADDR.
	DB	1,1				; base,use chian no

	DB	80H,5				; FLAG,CHIAN
	TDW	TABA50,SA5			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

		;------ TABLE DATA --------
TABA50	EQU	$
	DB	FEV,0
	DB	NL,1
	DB	8BH,0AH,NL,2
	DB	CMEND

	;------- VOICE DATA --------
TIMBA5	EQU	$
	DB	$FA
	DB	$21,$30,$10,$32
	DB	$2F,$1F,$2F,$2F
	DB	$05,$08,$09,$02
	DB	$06,$0F,$06,$02
	DB	$1F,$2F,$4F,$2F
	DB	$0F,$1A,$0E,$80

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚U†¤‚Æ‚ª‚Á‚½•¨‚É‚Â‚Â‚©‚ê‚é†¤uƒ`ƒN[ƒ“v                      †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA6:
	TDW	TIMBA6,SA6		; VOICE TOP ADDR.
	DB	1,1			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABA60,SA6		; FM 1ch table pointer
	DEFB	F2H,0		 	; bias,volm

;----------------- TABLE DATA ---------------
TABA60	EQU	$
	DB	FEV,0
	DB	FVR,1,1,10H,FFH
	DB	CFH,5,D7H,25H
	DB	CMEND
	
;----------------- VOICE DATA ---------------
TIMBA6	EQU	$
	CNF	3,7
	MD	12,3,9,3,0,3,1,3
	RSAR	3,31,0,31,0,31,3,31
	D1R	4,5,4,1
	D2R	4,4,4,2
	RRL	15,15,15,0,15,1,15,10
	TL	41,32,15,0
	
;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚V†¤‚·‚é‰¹@@@        †¤uƒYƒYƒb@ƒYƒYƒbv                  †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA7:
	TDW	TIMBA7,SA7		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no

	DB	80H,4			; FLAG,CHIAN
	TDW	TABA70,SA7		; FM 1ch table pointer
	DEFB	0,6		 	; bias,volm

;----------------- TABLE DATA -------------------
TABA70	EQU	$
	DB	FEV,0
	DB	8FH,7,NL,2,8FH,6,NL
	PUBLIC	SUKIMA
SUKIMA	EQU	$
	DB	10H
	DB	BLOCK_END
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA7	EQU	$
	DB	$FA
	DB	$21,$30,$10,$32
	DB	$1F,$1F,$1F,$1F
	DB	$05,$18,$09,$02
	DB	$06,$0F,$06,$02
	DB	$1F,$2F,$4F,$2F
	DB	$0F,$0E,$0E,$80

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;  †¤‚r‚`‚W†¤ƒ}ƒbƒv‰ñ“]‰¹@@@  †¤uƒMƒ…[ƒ“v                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA8:
	TDW	TIMBA8,SA8		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABA81,SA8		; FM 1ch table pointer
	DEFB	0F2H,004H	 	; bias,volm


;----------------- TABLE DATA -------------------
TABA81	EQU	$
	DB	FEV,0
	DB	0A6H
TA80	EQU	$
	DB	2,CMTAB,0A4H,1,CMTAB,CMBIAS,2
	DB	CMREPT,0,26H
	JDW	TA80
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA8	EQU	$
	CNF	3,7
	MD	12,3,9,3,0,3,1,3
	RSAR	3,31,0,31,0,31,3,31
	D1R	4,5,4,1
	D2R	4,4,4,2
	RRL	15,15,15,0,15,1,15,10
	TL	41,32,15,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚X†¤@ƒuƒƒbƒN“–‚½‚é‰¹‚Q†¤@uƒsƒv@@@@@@@@@@@@@†¤
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SA9:
	TDW	TIMBA9,SA9		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,0A0H		; FLAG,CHIAN
	TDW	TABA90,SA9		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm


;----------------- TABLE DATA -------------------
TABA90	EQU	$
	DB	FVR,1,1,0E6H,35H
	DB	8EH,6
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBA9	EQU	$

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚`†¤…‚Ì‚Í‚Ë‚é‰¹        †¤uƒhƒbƒ|[ƒ“v                      †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  

SAA:
	TDW	TIMBAA,SAA			; VOICE TOP ADDR.
	DB	1,2				; base,use chian no
	
	DB	80H,0C0H			; FLAG,CHIAN
	TDW	TABAA0,SAA			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

	DB	80H,5				; FLAG,CHIAN
	TDW	TABAA1,SAA			; FM 1ch table pointer
	DEFB	0,3		 		; bias,volm

		;------ TABLE DATA --------
TABAA0	EQU	$
		DB	EV,0
		DB	CMNOIS,NOIS7,C2H,5
		DB	C6H,5,TIE
TAA0	EQU	$
		DB	7,PVADD,1,TIE
		DB	CMREPT,0,FH
		JDW	TAA0
		DB	CMEND
TABAA1	EQU	$
		DB	FEV,0
		DB	A6H,14H
		DB	CMEND

		;------- VOICE DATA --------
TIMBAA	EQU	$
;----------------< 174 Conga >----------------
	CNF	0,0
	MD	0,0,3,0,2,0,0,0
	RSAR	3,25,3,31,0,31,0,31
	D1R	18,17,20,15
	D2R	10,0,10,13
	RRL	15,15,15,15,15,15,15,15
	TL	34,7,39,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚a†¤…‚«‚è‰¹            †¤uƒsƒVƒƒƒb@ƒsƒVƒƒƒbv              †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SAB:
	TDW	TIMBAB,SAB			; VOICE TOP ADDR
	DB	1,1				; base,use chian no

	DB	80H,0C0H			; FLAG,CHIAN
	TDW	TABAB0,SAB			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

		;------ TABLE DATA --------
TABAB0	EQU	$
		DB	EV,0
		DB	CMNOIS,NOIS7,C6H,3,80H,3
		DB	C6H,1,TIE
TAB0	EQU	$
		DB	1,PVADD,1,TIE
		DB	CMREPT,0,15H
		JDW	TAB0
		DB	CMEND

		;------- VOICE DATA --------
TIMBAB	EQU	$

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚`‚b†¤ƒGƒlƒ~[”š”­‰¹  ‚P  †¤ uƒ{ƒ“v                           †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SAC:
	TDW	TIMBAC,SAC			; VOICE TOP ADDR.
	DB	1,1				; base,use chian no

	DB	80H,05H				; FLAG,CHIAN
	TDW	TABAC0,SAC			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

		;------ TABLE DATA --------
TABAC0	EQU	$
	DB	FEV,0
	DB	FVR,1,1,0CH,1
TAC0	EQU	$
	DB	81H,0AH,CMVADD,10H,CMREPT,0,4
	JDW	TAC0
	DB	CMEND

		;------- VOICE DATA --------
TIMBAC	EQU	$
	CNF	1,31
	MD	1,2,0,3,0,1,2,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	5,24,9,2
	D2R	11,31,16,5
	RRL	15,1,15,2,15,4,15,2
	TL	0EH,07H,04H,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚c†¤ ‚ ‚í‚ðH‚×‚é‰¹@‚P †¤ uƒpƒNv@@                       †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SAD:
	TDW	TIMBAD,SAD			; VOICE TOP ADDR.

	DB	1,1				; base,use chian no

	DB	80H,05H				; FLAG,CHIAN
	TDW	TABAD0,SAD			; FM 1ch table pointer
	DEFB	0EH,0			 	; bias,volm

;----------------- TABLE DATA -------------------
TABAD0	EQU	$
	DB	FEV,0,FVR,1,1,21H,6EH
	DB	0A6H,7,NL,6
	DB	FVR,1,1,44H,1EH,0ADH,8
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBAD	EQU	$
	DB	035H
	DB	005H,009H,008H,007H
	DB	01EH,00DH,00DH,00EH
	DB	00CH,015H,003H,006H
	DB	016H,00EH,009H,010H
	DB	02FH,02FH,01FH,01FH
	DB	015H,012H,012H,080H

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚d†¤ ‰Î‚Ì”ò‚Ño‚é‰¹@@ †¤ uƒ|ƒb@ƒ|ƒbv                     †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SAE:
	TDW	TIMBAE,SAE		; VOICE TOP ADDR.
	DB	1,2			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABAE0,SAE		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABAE1,SAE		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

;------------------ TABLE DATA ----------------
TABAE0	EQU	$
	DB	FEV,0,NL,1
	DB	FVR,1,1,40H,48H
	DB	83H,6,85H,2
	DB	CMEND
TABAE1	EQU	$
	DB	EV,0,NL,0BH,CMNOIS,NOIS7,C6H,1,TIE
TAE1	EQU	$
	DB	2,PVADD,1,TIE
	DB	CMREPT,0,10H
	JDW	TAE1
	DB	CMEND

;------------------ VOICE DATA ----------------
TIMBAE	EQU	$
FEV000	EQU	$
	DB	0FAH
	DB	002H,003H,000H,005H
	DB	012H,011H,00FH,013H
	DB	005H,018H,009H,002H
	DB	006H,00FH,006H,002H
	DB	01FH,02FH,04FH,02FH
	DB	02FH,01AH,00EH,080H

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚`‚e†¤ ƒoƒŠƒA‚Ì‰¹@@@@ „  uƒrƒ…ƒƒ“v@@                   †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SAF:
	TDW	TIMBAF,SAF		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABAF0,SAF		; FM 1ch table pointer
	DEFB	0CH,0		 	; bias,volm

;----------------- TABLE DATA -------------------
TABAF0	EQU	$
	DB	FEV,0
	DB	NL,1,0A3H,5H,CMTAB,0A4H,26H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBAF	EQU	$
	DB	$30
	DB	$30,$30,$30,$30
	DB	$9E,$A8,$AC,$DC
	DB	$0E,$0A,$04,$05
	DB	$08,$08,$08,$08
	DB	$BF,$BF,$BF,$BF
	DB	$04,$2C,$14,$80

