;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	bgspr,bgsprp
	xdef	frntlitpat,nemotopat,feetpat,fall0fpat,rope04pat,lavabubpat
	xdef	feetpat2

	xref	actionsub,frameout,dualmodesub,patchg,frameoutchk
	xref	hashipat,hashi08pat,hashi00pat,cablecarpat

;------------------------------------------------------------------------------
dclwb	macro	dclwb1,dclwb2,dclwb3,dclwb4,dclwb5
	dc.l	(dclwb1)+(dclwb3*$1000000)
	dc.w	(dclwb2)
	dc.b	(dclwb4),(dclwb5)
	endm
;------------------------------------------------------------------------------
bgspr:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgspr_move_tbl(pc,d0.w),d1
	jmp	bgspr_move_tbl(pc,d1.w)
bgspr_move_tbl:
	dc.w	bgsprinit-bgspr_move_tbl
	dc.w	bgsprmove-bgspr_move_tbl
;------------------------------------------------------------------------------
;		patbase,sproffset,patno,sprhsize,sprpri
	extern	hashi00pat_0,cablecarpat_1,cablecarpat_3,cablecarpat_4

bgsprtbl:
	dclwb	rope04pat,$43fd,00,$08/2,6	;00: rope 04
	dclwb	rope04pat,$43fd,01,$08/2,6	;01: rope 04

;;;@@@	dclwb	hashi00pat,$43b6,01,$08/2,1	;02: hashi00 pole
;;;	dc.l	(hashi00pat)+(01*$1000000)
	dc.l	hashi00pat_0
	dc.w	$43b6
	dc.b	$08/2,1

	dclwb	rope04pat,$23fd,02,$20/2,6	;03: scrtip

;;;@@@	dclwb	cablecarpat,$43e6,3,$10/2,4	;04: cablecar pole
;;;	dc.l	(cablecarpat)+(3*$1000000)
	dc.l	cablecarpat_3
	dc.w	$43e6
	dc.b	$10/2,4

;;;@@@	dclwb	cablecarpat,$43e6,4,$10/2,4	;05: cablecar pole
;;;	dc.l	(cablecarpat)+(4*$1000000)
	dc.l	cablecarpat_4
	dc.w	$43e6
	dc.b	$10/2,4

;;;@@@	dclwb	cablecarpat,$43e6,1,$40/2,1	;06: cablecar pole
;;;	dc.l	(cablecarpat)+(1*$1000000)
	dc.l	cablecarpat_1
	dc.w	$43e6
	dc.b	$40/2,1

	dclwb	nemotopat,$4000,0,$10/2,1	;07: cablecar pole nemoto
	dclwb	nemotopat,$4000,1,$10/2,1	;08: cablecar pole nemoto

	dclwb	fall0fpat,$4428,0,$08/2,4	;09: fall0fpat

	dclwb	feetpat,$4346,0,$08/2,4		;10: feet
	dclwb	feetpat,$4346,1,$08/2,4		;11: feet
	dclwb	feetpat,$4346,2,$08/2,4		;12: feet
	dclwb	feetpat,$4346,3,$08/2,4		;13: feet
	dclwb	feetpat,$4346,4,$08/2,4		;14: feet
	dclwb	feetpat,$4346,5,$08/2,4		;15: feet
	dclwb	feetpat2,$4346,0,$30/2,4	;16: feet
	dclwb	feetpat2,$4346,1,$30/2,4	;17: feet
	dclwb	feetpat2,$4346,2,$10/2,4	;18: feet
	dclwb	feetpat2,$4346,3,$10/2,4	;19: feet
	dclwb	feetpat2,$4346,4,$10/2,4	;20: feet
bgsprvsizetbl:
	dc.b	$00/2,$00/2,$00/2,$00/2,$00/2
	dc.b	$00/2,$00/2,$00/2,$00/2,$00/2
	dc.b	$00/2,$00/2,$00/2,$60/2,$80/2
	dc.b	$c0/2,$00/2,$00/2,$60/2,$80/2
	dc.b	$a0/2
;;;	even
;------------------------------------------------------------------------------
bgsprinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	d0,d1
	lsl.w	#3,d0
	lea	bgsprtbl(pc),a1
	lea	(a1,d0.w),a1
	move.b	(a1),patno(a0)
	move.l	(a1)+,patbase(a0)
	move.w	(a1)+,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	(a1)+,sprhsize(a0)
	move.b	(a1)+,sprpri(a0)
	lea	bgsprvsizetbl(pc),a1
	move.b	(a1,d1.w),d1
	beq.b	?end
	move.b	d1,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
?end:
bgsprmove:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
bgsprp:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgsprp_move_tbl(pc,d0.w),d1
	jmp	bgsprp_move_tbl(pc,d1.w)
bgsprp_move_tbl:
	dc.w	bgsprpinit-bgsprp_move_tbl
	dc.w	bgsprpmove-bgsprp_move_tbl
;------------------------------------------------------------------------------
;		patbase,sproffset,patno,sprhsize,sprpri
	extern	hashi08pat_0
bgsprptbl:
;;;@@@	dclwb	hashi08pat,$6300,03,$08/2,1	;00: hashi08 pole
;;;	dc.l	(hashi08pat)+(03*$1000000)
	dc.l	hashi08pat_0
	dc.w	$6300
	dc.b	$08/2,1

	dclwb	frntlitpat,$e35a,00,$20/2,1	;01: frntlite
	dclwb	lavabubpat,$4536,00,$20/2,1	;02: lavabub 04

;------------------------------------------------------------------------------
bgsprpinit:
	addq.b	#word,r_no0(a0)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lsl.w	#3,d0
	lea	bgsprptbl(pc),a1
	lea	(a1,d0.w),a1
	move.b	(a1),patno(a0)
	move.l	(a1)+,patbase(a0)
	move.w	(a1)+,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	(a1)+,sprhsize(a0)
	move.b	(a1)+,sprpri(a0)

	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	lsr.b	#4,d0
	move.b	d0,mstno(a0)
bgsprpmove:
	lea	bgsprpchg,a1
	bsr.w	patchg
	bra.w	frameoutchk
;------------------------------------------------------------------------------
bgsprpchg:
	dc.w	hashi08chg00-bgsprpchg
	dc.w	frnt08chg01-bgsprpchg
	dc.w	lavabubchg02-bgsprpchg
	dc.w	lavabubchg03-bgsprpchg
hashi08chg00:
	dc.b	09-1	;timer
	dc.b	03,03,04,05,05,04,-1

frnt08chg01:
	dc.b	06-1	;timer
	dc.b	00,00,00,01,02,03,03,02,01,02,03,03,01,-1

lavabubchg02:
	dc.b	12-1	;timer
	dc.b	00,01,02,03,04,05,-3,03
lavabubchg03:
	dc.b	128-1	;timer
	dc.b	06,-3,02

;;;	even
;------------------------------------------------------------------------------
frntlitpat:
	dc.w	frntlitsp00-frntlitpat
	dc.w	frntlitsp01-frntlitpat
	dc.w	frntlitsp02-frntlitpat
	dc.w	frntlitsp03-frntlitpat
frntlitsp00:
; 1                Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0000,$f4

frntlitsp01:
; 2                Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0009,$f4

frntlitsp02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$0012,$f0
	spno	$00,$0d,$1812,$f0

frntlitsp03:
; 4                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$001a,$f0
	spno	$00,$0d,$181a,$f0

;------------------------------------------------------------------------------
nemotopat:
	dc.w	nemotosp00-nemotopat
	dc.w	nemotosp01-nemotopat
nemotosp00:
; NE_L             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0002,$f8

nemotosp01:
; NE_R             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006,$f8

;------------------------------------------------------------------------------
fall0fpat:
	dc.w	fall0fsp00-fall0fpat
	dc.w	fall0fsp01-fall0fpat
fall0fsp00:
; 1                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0000,$fc

fall0fsp01:
; 2                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0002,$fc

;------------------------------------------------------------------------------
feetpat:
	dc.w	feetsp00-feetpat
	dc.w	feetsp01-feetpat
	dc.w	feetsp02-feetpat
	dc.w	feetsp03-feetpat
	dc.w	feetsp04-feetpat
	dc.w	feetsp05-feetpat
feetsp00:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0000,$fc

feetsp01:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f0,$03,$0000,$fc

feetsp02:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$02

	spno	$e8,$01,$0000,$fc
	spno	$f8,$03,$0000,$fc

feetsp03:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$03

	spno	$d0,$03,$0000,$fc
	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc

feetsp04:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$04

	spno	$c0,$03,$0000,$fc
	spno	$e0,$03,$0000,$fc
	spno	$00,$03,$0000,$fc
	spno	$20,$03,$0000,$fc

feetsp05:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$07

	spno	$98,$00,$0004,$fc
	spno	$a0,$03,$0000,$fc
	spno	$c0,$03,$0000,$fc
	spno	$e0,$03,$0000,$fc
	spno	$00,$03,$0000,$fc
	spno	$20,$03,$0000,$fc
	spno	$40,$03,$0000,$fc

feetpat2:
	dc.w	feetsp10-feetpat2
	dc.w	feetsp11-feetpat2
	dc.w	feetsp12-feetpat2
	dc.w	feetsp13-feetpat2
	dc.w	feetsp14-feetpat2
feetsp10:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f0,$07,$0005,$e8
	spno	$f0,$07,$0005,$08

feetsp11:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$e0,$07,$0005,$e8
	spno	$e0,$07,$0005,$08
	spno	$00,$07,$0005,$e8
	spno	$00,$07,$0005,$08

feetsp12:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$03

	spno	$d0,$07,$0005,$f8
	spno	$f0,$07,$0005,$f8
	spno	$10,$07,$0005,$f8

feetsp13:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$c0,$07,$0005,$f8
	spno	$e0,$07,$0005,$f8
	spno	$00,$07,$0005,$f8
	spno	$20,$07,$0005,$f8

feetsp14:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$b0,$07,$0005,$f8
	spno	$d0,$07,$0005,$f8
	spno	$f0,$07,$0005,$f8
	spno	$10,$07,$0005,$f8
	spno	$30,$07,$0005,$f8

;------------------------------------------------------------------------------
rope04pat:
	dc.w	rope04sp00-rope04pat
	dc.w	rope04sp01-rope04pat
	dc.w	scrtipsp00-rope04pat
rope04sp00:
; ROPE01           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0004,$fc

rope04sp01:
; ROPE02           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0006,$fc

scrtipsp00:
; SCRTIP.DS        Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0000,$f0

;------------------------------------------------------------------------------
lavabubpat:
	dc.w	lavabubsp00-lavabubpat
	dc.w	lavabubsp01-lavabubpat
	dc.w	lavabubsp02-lavabubpat
	dc.w	lavabubsp03-lavabubpat
	dc.w	lavabubsp04-lavabubpat
	dc.w	lavabubsp05-lavabubpat
	dc.w	lavabubsp06-lavabubpat
lavabubsp00:
; LBUB?01          Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc+6,$04,$0000,$f8

lavabubsp01:
; LBUB?01          Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc+4,$04,$0000,$f8

lavabubsp02:
; LBUB?01          Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc+2,$04,$0000,$f8

lavabubsp03:
; LBUB?01          Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0000,$f8

lavabubsp04:
; LBUB?02          Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0002,$f4

lavabubsp05:
; LBUB?03          Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0005,$f0

lavabubsp06:
	dc.b	$00,$00
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
