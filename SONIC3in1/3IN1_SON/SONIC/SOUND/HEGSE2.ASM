;********************************************************
;*		HEGSE.ASM	( SOUND S.E DATA )	*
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

	public	SB0,SB1,SB2,SB3,SB4,SB5,SB6,SB7,SB8,SB9,SBA,SBB,SBC,SBD,SBE,SBF


;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚O†¤ƒmƒRƒMƒŠ‚Ì‰¹@@@  †¤uƒ`ƒ…ƒC[ƒ“v     * 14 INT.        †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB0:
	TDW	TIMBB0,SB0			; VOICE TOP ADDR.

	DB	1,1				; base,use chian no

	DB	80H,05H				; FLAG,CHIAN
	TDW	TABB00,SB0			; FM 1ch table pointer
	DEFB	0FBH,5			 	; bias,volm
;----------------- TABLE DATA -------------------
TABB00	EQU	$
	DB	FEV,0
TAB0	EQU	$
	DB	0DFH,7FH
TAB1	EQU	$
	DB	0DFH,2,CMVADD,1
	DB	CMREPT,0,1BH
	JDW	TAB1
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBB0	EQU	$
	DB	$83
	DB	$1F,$15,$1F,$1F
	DB	$1F,$1F,$1F,$1F
	DB	$00,$00,$00,$00
	DB	$02,$02,$02,$02
	DB	$2F,$2F,$FF,$3F
	DB	$0B,$16,$01,$82

;	DB	$85
;	DB	$1F,$1E,$4F,$1F
;	DB	$1F,$1F,$1F,$1F
;	DB	$00,$00,$00,$00
;	DB	$02,$02,$02,$02
;	DB	$2F,$2F,$FF,$3F
;	DB	$07,$05,$01,$82

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚P†¤ “d‹C‚Ì‰¹@@@@ @†¤uƒrƒŠ@ƒrƒŠv@@@@@@          †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB1:
	TDW	TIMBB1,SB1			; VOICE TOP ADDR.

	DB	1,1				; base,use chian no

	DB	80H,05H				; FLAG,CHIAN
	TDW	TABB10,SB1			; FM 1ch table pointer
	DEFB	0FBH,2			 	; bias,volm
;----------------- TABLE DATA -------------------
TABB10	EQU	$
	DB	FEV,0
;	DB	FVR,1,1,35H,2
	DB	0B3H,5,NL,1,0B3H,9
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBB1	EQU	$
	DB	$83
	DB	$12,$10,$13,$1E
	DB	$1F,$1F,$1F,$1F
	DB	$00,$00,$00,$00
	DB	$02,$02,$02,$02
	DB	$2F,$2F,$FF,$3F
	DB	$05,$10,$34,$87


;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚Q†¤‚ ‚í‚ð‚Í‚«‚¾‚·‰¹    †¤uƒuƒNƒuƒNv@@@@@              †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB2:
	TDW	TIMBB2,SB2		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,4			; FLAG,CHIAN
	TDW	TABB21,SB2		; FM 1ch table pointer
	DEFB	00CH,004H	 	; bias,volm

	DB	80H,5			; FLAG,CHIAN
	TDW	TABB20,SB2		; FM 1ch table pointer
	DEFB	00EH,002H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABB20	EQU	$
	DB	FEV,0,FVR,1,1,83H,0CH
TB20	EQU	$
	DB	8AH,05H,05H,CMVADD,3
	DB	CMREPT,0,10
	JDW	TB20
	DB	CMEND
TABB21	EQU	$
	DB	NL,6
	DB	FEV,0,FVR,1,1,6FH,0EH
TB21	EQU	$
	DB	8DH,04H,05H,CMVADD,3
	DB	CMREPT,0,10
	JDW	TB21
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBB2	EQU	$
	DB	035H
	DB	014H,01AH,004H,009H
	DB	00EH,010H,011H,00EH
	DB	00CH,015H,003H,006H
	DB	016H,00EH,009H,010H
	DB	02FH,02FH,04FH,04FH
	DB	02FH,012H,012H,080H

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚R†¤‰Î‚Ì”ò‚Ño‚é‰¹ ‚Q   †¤uƒ|ƒb@ƒ|ƒb@ƒ|ƒbv                †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB3:
	TDW	TIMBB3,SB3		; VOICE TOP ADDR.
	DB	1,2			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABB30,SB3		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABB31,SB3		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

;------------------ TABLE DATA ----------------
TABB30	EQU	$
	DB	FEV,0,NL,1
	DB	FVR,1,1,40H,48H
	DB	83H,6,85H,2
	DB	CMEND
TABB31	EQU	$
	DB	EV,0,NL,0BH,CMNOIS,NOIS7,0A7H,25H,TIE
TB31	EQU	$
	DB	2,PVADD,1,TIE
	DB	CMREPT,0,10H
	JDW	TB31
	DB	CMEND

TIMBB3	EQU	$
	DB	0FAH
	DB	002H,003H,000H,005H
	DB	012H,011H,00FH,013H
	DB	005H,018H,009H,002H
	DB	006H,00FH,006H,002H
	DB	01FH,02FH,04FH,02FH
	DB	02FH,01AH,00EH,080H

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚a‚S†¤ƒ{ƒrƒ“‰¹@@@@@@†¤uƒ|[ƒ“v @@                     †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB4:
	TDW	TIMBB4,SB4		; VOICE TOP ADDR.
	DB	1,3			; base,use chian no
	
	DB	80H,5			; FLAG,CHIAN
	TDW	TABB40,SB4		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

	DB	80H,4			; FLAG,CHIAN
	TDW	TABB41,SB4		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

	DB	80H,2			; FLAG,CHIAN
	TDW	TABB42,SB4		; FM 1ch table pointer
	DEFB	0,2		 	; bias,volm

		;------ TABLE DATA --------
TABB40	EQU	$
	DB	FEV,0
	DB	CMJUMP
	JDW	TA40
TABB41	EQU	$
	DB	FEV,0
	DB	FDT,7,NL,1
TA40	EQU	$
	DB	BAH,20H
	DB	CMEND
TABB42	EQU	$
	DB	FEV,1
	DB	9AH,3
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBB4	EQU	$
;----------------< 190 Marimba 4 >----------------
fevB6	equ	$
	CNF	4,7
	MD	5,0,1,0,10,0,1,0
	RSAR	1,22,1,28,1,28,1,28
	D1R	14,17,17,17
	D2R	9,10,6,10
	RRL	15,4,15,3,15,3,15,3
	TL	31,0,43,0
;----------------< 156 Bass Drum 4 >----------------
fev9B	equ	$
	CNF	5,0
	MD	0,0,0,0,0,0,0,0
	RSAR	0,31,0,31,0,31,0,31
	D1R	18,12,12,12
	D2R	18,8,8,8
	RRL	15,1,15,5,15,5,15,5
	TL	7,0,0,0
;----------------< 144 Syn-Sound 11 >----------------
;fevA400	equ	$
;	CNF	3,7
;	MD	2,5,1,3,1,5,1,5
;	RSAR	0,0CH,0,0CH,0,12H,0,12H
;	D1R	0EH,0,0EH,0CH
;	D2R	0,0,0,0EH
;	RRL	15,4,15,0,15,5,15,3
;	TL	15H,13H,1CH,0
;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚a‚T†¤*ƒAƒCƒeƒ€‚ðŽæ‚é‰¹@ †¤uƒLƒ‰ƒ“@ƒLƒ‰ƒ“v                  †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB5:
	TDW	TIMBB5,SB5		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABB50,SB5		; FM 1ch table pointer
	DEFB	000H,005H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABB50	EQU	$
	DB	FEV,0,LRPAN,RSET
TB50	EQU	$
	DB	0C1H,5H,0C4H,5H,0C9H,1BH
	DB	CMEND
	
;----------------- VOICE DATA ---------------
TIMBB5	EQU	$
;----------------< 54 Tubular Bells ( X68000 ) >----------------
	CNF	4,0
	MD	7,3,2,7,7,7,25,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	7,10,7,13
	D2R	0,0BH,0,0BH
	RRL	15,1,15,0,15,1,15,0
	TL	35,0,35,0

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚a‚U†¤‚Æ‚ª‚Á‚½•¨‚ª‚Æ‚Ñ‚¾‚·†¤uƒsƒVƒ…ƒbv                        †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB6:
	TDW	TIMBB6,SB6			; VOICE TOP ADDR.

	DB	1,1				; base,use chian no
	DB	80H,0C0H			; FLAG,CHIAN
	TDW	TABB60,SB6			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

		;------ TABLE DATA --------
TABB60	EQU	$
	DB	FVR,1,1,0F0H,8,CMNOIS,NOIS7
	DB	0C1H,7				; 0D0H,4
TB6	EQU	$
	DB	0D0H,1,PVADD,1,CMREPT,0,CH
	JDW	TB6
	DB	CMEND

		;------- VOICE DATA --------
TIMBB6	EQU	$
	
;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚V†¤*“‡‚ª•‚‚©‚Ñã‚ª‚é‰¹ †¤uƒSƒSƒSv@                        †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB7:
	TDW	TIMBB7,SB7		; VOICE TOP ADDR.

	db	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABB70,SB7		; FM 1ch table pointer
	DEFB	00H,000H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABB70	EQU	$
	DB	FEV,0
	DB	FVR,1,1,20H,8
TB70	EQU	$
	DB	8BH,0AH,CMREPT,0,8
	JDW	TB70
TB71	DB	8BH,16,CMVADD,3,CMREPT,0,9
	JDW	TB71
	DB	CMEND

TIMBB7	EQU	$
;----------------< 1 Grand Piano >----------------
fevC100	EQU	$
	CNF	2,31
	MD	1,2,0,3,0,1,2,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	5,24,9,2
	D2R	6,15,6,2
	RRL	15,1,15,2,15,4,15,2
	TL	15,26,14,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚W†¤‚Æ‚ª‚Á‚½•¨‚ª‚³‚³‚é‰¹†¤uƒUƒN@ƒUƒNv                      †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB8:
	TDW	TIMBB8,SB8			; VOICE TOP ADDR.

	DB	1,1				; base,use chian no
	DB	80H,0C0H			; FLAG,CHIAN
	TDW	TABB80,SB8			; FM 1ch table pointer
	DEFB	0,0		 		; bias,volm

		;------ TABLE DATA --------
TABB80	EQU	$
	DB	FVR,1,1,0F0H,8,CMNOIS,NOIS7
	DB	0B4H,8				; 0D0H,4
TB8	EQU	$
	DB	0B0H,2,PVADD,1,CMREPT,0,3
	JDW	TB8
	DB	CMEND

		;------- VOICE DATA --------
TIMBB8	EQU	$

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚a‚X†¤”š”­‰¹@@          †¤uƒhƒbƒJ[ƒ“v * MUTE 2ch,5ch       †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SB9:
	TDW	TIMBB9,SB9		; VOICE TOP ADDR.

	DB	1,4			; base,use chian no

	DB	80H,2			; FLAG,CHIAN
	TDW	TABB93,SB9		; FM 1ch table pointer
	DEFB	10H,000H	 	; bias,volm

	DB	80H,4			; FLAG,CHIAN
	TDW	TABB92,SB9		; FM 1ch table pointer
	DEFB	00H,000H	 	; bias,volm

	DB	80H,5			; FLAG,CHIAN
	TDW	TABB90,SB9		; FM 1ch table pointer
	DEFB	10H,000H	 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABB91,SB9		; FM 1ch table pointer
	DEFB	00H,000H	 	; bias,volm

		;------ TABLE DATA --------
TABB93	EQU	$
	DB	LRPAN,RSET
	DB	NL,2
	DB	CMJUMP
	JDW	TB90

TABB90	EQU	$
	DB	LRPAN,LSET
	DB	NL,1

TABB92	EQU	$
TB90	EQU	$
	DB	FEV,0
	DB	FVR,3,1,20H,4
TB92	EQU	$
	DB	81H,24,CMVADD,0AH,CMREPT,0,6
	JDW	TB92
	DB	CMEND

TABB91	EQU	$
	DB	FVR,1,1,15,5,CMNOIS,NOIS7
TB91	EQU	$
	DB	0B0h,24,TIE,PVADD,3,CMREPT,0,5
	JDW	TB91
	DB	CMEND

		;------- VOICE DATA --------
TIMBB9	EQU	$
	CNF	1,31
	MD	1,2,0,3,0,1,2,3
	RSAR	0,31,0,31,0,31,0,31
	D1R	5,24,9,2
	D2R	11,31,16,5
	RRL	15,1,15,2,15,4,15,2
	TL	0EH,07H,04H,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚`†¤@ƒuƒƒbƒN“–‚½‚é‰¹‚P†¤@uƒRƒ“v@@@@@@@@@@@@@†¤
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  

SBA:
	TDW	TIMBBA,SBA			; VOICE TOP ADDR.
	DB	1,1				; base,use chian no
	
	DB	80H,5				; FLAG,CHIAN
	TDW	TABBA0,SBA			; FM 1ch table pointer
	DEFB	0,7		 		; bias,volm

		;------ TABLE DATA --------	; C.F.  9F
TABBA0	EQU	$
	DB	FEV,0
	DB	0AEH,8
	DB	CMEND

		;------- VOICE DATA --------	; C.F.  B3~B6
TIMBBA	EQU	$
	CNF	4,3
	MD	14,2,2,0,15,0,2,0
	RSAR	0,31,0,31,0,31,0,31
	D1R	24,15,20,14
	D2R	0,0,0,0
	RRL	15,15,15,15,15,15,15,15
	TL	32,0,27,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚a†¤*‚Ó‚½‚Ì•Â‚Ü‚é‰¹     †¤uƒoƒ^ƒ“v                          †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SBB:
	TDW	TIMBBB,SBB		; VOICE TOP ADDR.

	DB	1,1			; base,use chian no
	DB	80H,5			; FLAG,CHIAN
	TDW	TABBB0,SBB		; FM 1ch table pointer
	DEFB	0f4H,000H	 	; bias,volm

;----------------- TABLE DATA -------------------
TABBB0	EQU	$
	DB	FEV,0
	DB	09BH,4,NL		; CF:09BH,4,NL
	DB	0A0H,6			; CF:0A5H,6
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBBB	EQU	$
	CNF	4,7
	MD	0,0,0,0,0,0,0,0
	RSAR	0,31,0,31,0,31,0,31
	D1R	0,22,15,15
	D2R	0,0,0,0
	RRL	15,0,15,10,15,15,15,15
	TL	0,0,10,0

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚b†¤ƒ_ƒbƒVƒ…‚Ì‰¹@      †¤uƒsƒVƒ…[ƒ“v@@                  †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SBC:
	TDW	TIMBBC,SBC		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,05H			; FLAG,CHIAN
	TDW	TABBC0,SBC		; FM 1ch table pointer
	DEFB	90H,0		 	; bias,volm

	DB	80H,0C0H		; FLAG,CHIAN
	TDW	TABBC1,SBC		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

;----------------- TABLE DATA -------------------
TABBC0	EQU	$
	DB	FEV,0
	DB	FVR,1,1,0C5H,1AH
	DB	0CDH,07
	DB	CMEND
TABBC1	EQU	$
	DB	EV,7,NL,7
	DB	FVR,1,2,5,FFH
	DB	CMNOIS,NOIS7,0BBH,4FH	; 0C6H,4FH
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBBC	EQU	$
fevBC00	EQU	$
	DB	0FDH
	DB	009H,003H,000H,000H
	DB	01FH,01FH,01FH,01FH
	DB	010H,00CH,00CH,00CH
	DB	00BH,01FH,010H,005H
	DB	01FH,02FH,04FH,02FH
	DB	009H,084H,092H,08EH

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;†¤‚r‚a‚c†¤’Ý‚è“Vˆä‚Ì—Ž‚¿‚é‰¹  †¤uƒWƒƒƒL[ƒ“v                      †¤  
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  
SBD:
	TDW	TIMBBD,SBD		; VOICE TOP ADDR.

	DB	1,2			; base,use chian no

	DB	80H,5			; FLAG,CHIAN
	TDW	TABBD0,SBD		; FM 1ch table pointer
	DEFB	10H,0AH		 	; bias,volm

	DB	80H,4			; FLAG,CHIAN
	TDW	TABBD1,SBD		; FM 1ch table pointer
	DEFB	0,0		 	; bias,volm

;----------------- TABLE DATA ---------------
TABBD0	EQU	$
	DB	FEV,0
	DB	FVR,1,1,60H,1
	DB	0A7H,08H		; 8EH
	DB	CMEND
TABBD1	EQU	$
	DB	NL,08H,FEV,1,84H,22H
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBBD	EQU	$
FEVBD0	EQU	$
	DB	0FAH
	DB	021H,03AH,019H,030H
	DB	01FH,01FH,01FH,01FH
	DB	005H,018H,009H,002H
	DB	00BH,01FH,010H,005H
	DB	01FH,02FH,04FH,02FH
	DB	00EH,007H,004H,080H
FEVBD1	EQU	$
	DB	0FAH
	DB	031H,030H,010H,032H
	DB	01FH,01FH,01FH,01FH
	DB	005H,018H,005H,010H
	DB	00BH,01FH,010H,010H
	DB	01FH,02FH,01FH,02FH
	DB	00DH,000H,001H,080H
;	DB	004H
;	DB	037H,072H,077H,049H
;	DB	01FH,01FH,01FH,01FH
;	DB	007H,00AH,007H,00DH
;	DB	000H,00BH,000H,00BH
;	DB	01FH,00FH,01FH,00FH
;	DB	023H,080H,023H,080H

;  †®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²  
;™†¤‚r‚a‚d†¤‰ñ“]‰¹@@          †¤uƒMƒ…[ƒ“v@                      †¤  
;  †¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º  

SBE:
	TDW	TIMBBE,SBE		; VOICE TOP ADDR.

	DB	1,1			; BASE, USE CHAN. NO
	DB	80H,4			; FLAG, CHAN.
	TDW	TABBE1,SBE		; FM 1ch TABLE POINTER
	DEFB	0CH,005H	 	; BIAS, VOLM

;----------------- TABLE DATA -------------------
TABBE1	EQU	$
	DB	FEV,0
	DB	NL,1
	DB	FVR,3,1,9H,FFH
	DB	CAH,25H
	DB	VROFF
TBE0	DB	CMTAB,CMVADD,1,D0H,2
	DB	CMREPT,0,2AH
	JDW	TBE0
	DB	CMEND

;----------------- VOICE DATA ---------------
TIMBBE	EQU	$
	DB	$3C			; FBCN
	DB	$00,$44,$02,$02		; detune / mult
	DB	$1F,$1F,$1F,$15		; KS / AR
	DB	$00,$1F,$00,$00		; AMON / DR
	DB	$00,$00,$00,$00		; SR
	DB	$0F,$0F,$0F,$0F		; SL / RR
	DB	$0D,$00,$28,$00		; total level

;†®†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Î†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†²
;†¤‚r‚a‚e†¤@ƒRƒ“ƒeƒBƒjƒ…[‰¹@        †¤@uƒLƒ‰ƒ‰v@@@  @@@†¤
;†¶†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†Ö†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†¢†º
SBF:
	TDW	TIMBBF,SBF			; VOICE TOP ADDR.
	DB	1,3				; BASE,USE CHAN NO

	DB	80H,2				; FLAG,CHAN
	TDW	TABBF0,SBF			; TABLE POINTER
	DEFB	0F4H,6		 		; BIAS,VOLM

	DB	80H,4				; FLAG,CHAN
	TDW	TABBF1,SBF			; TABLE POINTER
	DEFB	0F4H,6		 		; BIAS,VOLM

	DB	80H,5				; FLAG,CHAN
	TDW	TABBF2,SBF			; TABLE POINTER
	DEFB	0F4H,6		 		; BIAS,VOLM

	;---------- TABLE DATA ----------
TABBF0	EQU	$
	DB	FEV,0
	DB	CN6,7,EN6,GN6,DN6,FN6,AN6,EN6,GN6,BN6,FN6,AN6,CN7
TABF01	EQU	$
	DB	GN6,7,BN6,DN7,CMVADD,5
	DB	CMREPT,0,8
	JDW	TABF01
	DB	CMEND
TABBF1	EQU	$
	DB	FEV,0,FDT,1
	DB	NL,7,EN6,21,FN6,GN6,AN6
TABF11	EQU	$
	DB	BN6,21,CMVADD,5
	DB	CMREPT,0,8
	JDW	TABF11
	DB	CMEND
TABBF2	EQU	$
	DB	FEV,0,FDT,1
	DB	CN6,21,DN6,EN6,FN6
TABF21	EQU	$
	DB	GN6,21,CMVADD,5
	DB	CMREPT,0,8
	JDW	TABF21
	DB	CMEND

		;------- VOICE DATA --------
TIMBBF	EQU	$
	DB	$14
	DB	$25,$33,$36,$11
	DB	$1F,$1F,$1F,$1F
	DB	$15,$18,$1C,$13
	DB	$0B,$08,$0D,$09
	DB	$0F,$9F,$8F,$0F
	DB	$24,$05,$0A,$80

