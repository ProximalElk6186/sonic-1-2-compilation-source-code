;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bossba,billbomb
	xref	patchg,actionsub
	xref	actwkchk2,dualmodesub,dualmodesub2
	xref	vacumeguy,bossvac,frameout
	xref	drillerguy,bossdriller,soundset
	
********************************************************************************
*	bossba stands for boss basic!!!
*

bflag2		equ	$2e		;1: flag where bits mean dif. things
xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
actwkadr	equ	$34		;4:
boss1_time	equ	$3c		;2:
boss1_flag	equ	$3e		;1:
boss_direc	equ	$3f		;1:

DEATHFLYBIT	equ	$6		; 1 = flying away hurt : 0 = normal

bossba:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bossba_move_tbl(pc,d0.w),d1
	jmp	bossba_move_tbl(pc,d1.w)

bossba_move_tbl:	;r_no0
	dc.w	bossbainit-bossba_move_tbl	;bossbainit	
	dc.w	bossbamove-bossba_move_tbl	;bossbamove	
	dc.w	bossbatop-bossba_move_tbl	;bossbatop
	dc.w	bossafb-bossba_move_tbl		;boss after burner
	dc.w	bosssm-bossba_move_tbl		;boss smog after hit


bossbainit:

    ; The Base of the ship
	move.l	#bossbapat,patbase(a0)	
	move.w	#$23a0,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#$40/2,sprhsize(a0)	
	move.b	#3,sprpri(a0)		
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt(a0)
	addq.b	#word,r_no0(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
;;	move.b	userflag(a0),d0
;;	cmp.b	#$81,d0
;;	bne.s	.cnt
;;	add.w	#$60,sproffset(a0)
.cnt
	bsr.w	dualmodesub
	jsr	actwkchk2
	bne.w	.worknai
	
    ; The Top of the ship (Robotnic's head)
	move.b	#bossba_act,actno(a1)
	move.l	a0,actwkadr(a1)
	move.l	a1,actwkadr(a0)
	move.l	#bossbapat,patbase(a1)
	move.w	#$03a0,sproffset(a1)
	move.b	#af_scra,actflg(a1)	
	move.b	#$40/2,sprhsize(a1)	
	move.b	#3,sprpri(a1)		
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	addq.b	#word*2,r_no0(a1)
	move.b	#1,mstno(a1)
	move.b	actflg(a0),actflg(a1)
;;	move.b	userflag(a0),d0
;;	cmp.b	#$81,d0
;;	bne.s	.cnt2
;;	add.w	#$60,sproffset(a1)
.cnt2
	bsr.w	dualmodesub2

	tst.b	userflag(a0)
	bmi.s	.worknai

    ; The After Burner
	jsr	actwkchk2
	bne.s	.worknai
	move.b	#bossba_act,actno(a1)
	move.l	a0,actwkadr(a1)
	move.l	#bossafbpat,patbase(a1)
	move.w	#$04d0,sproffset(a1)
	bsr.w	dualmodesub2
	move.b	#2-1,pattim(a0)
	move.b	#af_scra,actflg(a1)	
	move.b	#$40/2,sprhsize(a1)	****?????
	move.b	#3,sprpri(a1)		
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	addq.b	#word*3,r_no0(a1)	
	move.b	actflg(a0),actflg(a1)

.worknai
    ; The appendages
	move.b	userflag(a0),d0
	and.w	#$007f,d0	
	add.w	d0,d0
	add.w	d0,d0
	move.l	bossbaappendage(pc,d0.w),a1
	jmp	(a1)



bossbaappendage:
	dc.l	vacumeguy
	dc.l	drillerguy

bossbamove:
	move.b	userflag(a0),d0
	and.w	#$007f,d0
	add.w	d0,d0
	add.w	d0,d0
	move.l	bossbamove_tbl(pc,d0.w),a1
	jsr	(a1)

	lea	bossbachg,a1
	jsr	patchg
	move.b	cddat(a0),d0	
	andi.b	#3,d0		
	andi.b	#$fc,actflg(a0)	
	or.b	d0,actflg(a0)	
	jmp	actionsub	

bossbamove_tbl:
	dc.l	bossvac
	dc.l	bossdriller


bossbatop:
	move.l	actwkadr(a0),a1
	move.l	xposi(a1),xposi(a0)
	move.l	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	
	move.l	#bossbachg,a1
	jsr	patchg
	jmp	actionsub

register	equ	$2a
afbtbl:
	dc.b	0,-1,1
	even
bossafb:
	btst	#cd_die,cddat(a0)
	bne.s	.hurt
	move.l	actwkadr(a0),a1
	move.l	xposi(a1),xposi(a0)
	move.l	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)

	subq.b	#1,pattim(a0)
	bpl.s	.jump
	move.b	#2-1,pattim(a0)
	move.b	register(a0),d0
	addq.b	#1,d0
	cmp.b	#2,d0
	ble.s	.cnt
	moveq.b	#0,d0
.cnt
	move.b	afbtbl(pc,d0.w),patno(a0)
	move.b	d0,register(a0)
.jump:
	cmp.b	#-1,patno(a0)
	bne	actionsub
	rts

.hurt
	move.l	actwkadr(a0),a1
	btst	#DEATHFLYBIT,bflag2(a1)
	bne.s	.here
	rts
.here
	addq.b	#word,r_no0(a0)
	move.l	#bosssmpat,patbase(a0)
	move.w	#$04d8,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#0,patno(a0)
	move.b	#6-1,pattim(a0)
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#4,yposi(a0)
	sub.w	#40,xposi(a0)
	
	rts

bosssm:
	subq.b	#1,pattim(a0)
	bpl.s	.jump
	move.b	#6-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#4,patno(a0)
	bne.w	.jump
	move.b	#0,patno(a0)
	move.l	actwkadr(a0),a1
	move.b	(a1),d0
	beq.w	frameout	
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#4,yposi(a0)
	sub.w	#40,xposi(a0)

.jump:
	bra.w	actionsub

billbomb
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	billbomb_tbl(pc,d0.w),d1
	jmp	billbomb_tbl(pc,d1.w)
billbomb_tbl:
	dc.w	billbombinit-billbomb_tbl
	dc.w	billbombmove-billbomb_tbl
billbombinit:
	addq.b	#word,r_no0(a0)
	move.l	#billbombpat,patbase(a0)
	move.w	#$0580,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#8-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$c4,d0
	jmp	soundset
	rts

billbombmove:
	subq.b	#1,pattim(a0)
	bpl.s	.jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#7,patno(a0)
	beq.w	frameout
.jump:
	bra.w	actionsub


********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************
bossafbpat:
	dc.w	afbsp00-bossafbpat
	dc.w	afbsp01-bossafbpat	

afbsp00:
; AF_B1            Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$00,$05,$0000,$1c
afbsp01:
; AF_B2            Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$00,$05,$0004,$1c


bosssmpat:
	dc.w	smbsp00-bosssmpat
	dc.w	smbsp01-bosssmpat
	dc.w	smbsp02-bosssmpat
	dc.w	smbsp03-bosssmpat
smbsp00:
; S_1              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$0000,$f8
smbsp01:
; S_2              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$0004,$f8
smbsp02:
; S_3              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$0008,$f8
smbsp03:
; S_4              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$000c,$f8


billbombpat:
	dc.w	bossbmsp00-billbombpat
	dc.w	bossbmsp01-billbombpat
	dc.w	bossbmsp02-billbombpat
	dc.w	bossbmsp03-billbombpat
	dc.w	bossbmsp04-billbombpat
	dc.w	bossbmsp05-billbombpat
	dc.w	bossbmsp06-billbombpat
;
;	Map table
;
bossbmsp00:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bossbmsp01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0004,$f0

bossbmsp02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0014,$f0

bossbmsp03:
; 4                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0024,$f0

bossbmsp04:
; 5                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0034,$f0

bossbmsp05:
; 6                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0044,$f0

bossbmsp06:
; 7                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0054,$f0


********************************************************************************
********************************************************************************

bossbachg:
	dc.w	bossbachg1-bossbachg,bossbachg2-bossbachg

bossbachg1:
	dc.b	16-1
	dc.b	00,-1

bossbachg2:
	dc.b	8-1
	dc.b	01,02,-1
	even

********************************************************************************

bossbapat:
	dc.w	bossbasp00-bossbapat
	dc.w	bossbasp01-bossbapat
	dc.w	bossbasp02-bossbapat

bossbasp00:					; base
	dc.b	$00,$04				
	spno	$f8,$05,$0000,$e0		; front high
	spno	$08,$05,$0004,$e0		; front low
	spno	$f8,$0f,$0008,$f0		; middle
	spno	$f8,$07,$0018,$10		; back

bossbasp01:					; top A
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0030,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp02:					; top B
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0038,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top


	IFNE 0
;
;	Map table
;
bossbasp00:
; B_BM1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bossbasp01:
; B_BM2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

bossbasp02:
; B_BM3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0008,$f0

bossbasp03:
; B_BM4            Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0018,$f8

bossbasp04:
; B_BM5            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0020,$f8

bossbasp05:
; B_BM6            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0024,$f8

bossbasp06:
; B_BHA1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0028,$f8

bossbasp07:
; B_BHA2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$002c,$f8

bossbasp08:
; B_BHB1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0030,$f0

bossbasp09:
; B_BHB2           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0038,$f0

bossbasp10:
; B_BHB3           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0040,$f0

bossbasp11:
; B_BHB4           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0048,$f0

bossbasp12:
; B_BHB5           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0050,$f0

bossbasp13:
; B_BHB6           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0058,$f0


	ENDC


	align
