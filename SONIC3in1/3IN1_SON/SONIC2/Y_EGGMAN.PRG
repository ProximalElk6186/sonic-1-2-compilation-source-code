
	xdef	y_eggman
	xdef	eggman_pt


*********************************************************
*							*
*	eggman						*
*							*
*********************************************************
init		set	0

eggman		set	2
	init:		set	0
	wait:		set	2

door0e		set	4
	wait:		set	0

ase		set	6
	move:		set	0

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:
ase_wk		set	$3c	;2:
door0e_wk	set	$3e	;2:

cd_run		set	2
cd_eggjump	set	3
y_eggman:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_eggman_init-?act_tbl
		dc.w	y_eggrun-?act_tbl
		dc.w	y_door0e-?act_tbl
		dc.w	y_eggase-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_eggman_init:
		bsr	y_emy_init
		move.b	userflag(a0),d0
		subi.b	#eggman_ia-2,d0
		move.b	d0,r_no0(a0)
		rts

*********************************************************
*							*
*	EGGMAN						*
*							*
*********************************************************
y_eggrun:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_eggrun_init-?act_tbl
		dc.w	y_eggrun_wait-?act_tbl
		dc.w	y_eggrun_supr-?act_tbl
		dc.w	y_eggrun_run-?act_tbl
		dc.w	y_eggrun_jump-?act_tbl

	y_eggrun_init:
		addq.b	#word,r_no1(a0)
		lea	door0e_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3f8,xposi(a1)
		move.w	#$160,yposi(a1)
		move.w	a0,eggman_adr
		jmp	actionsub	;@@@		bra	actionsub

	y_eggrun_wait:
		bsr	chk_pl_dir
		addi.w	#$5c,d2
		cmp.w	#$5c*2,d2
		bcs.b	?to_supr
		jmp	actionsub	;@@@		bra	actionsub
	?to_supr:
		addq.b	#word,r_no1(a0)
		move.w	#$18,timer_wk(a0)
		move.b	#$01,patno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_eggrun_supr:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_run
		jmp	actionsub	;@@@		bra	actionsub
	?to_run:
		addq.b	#word,r_no1(a0)
		bset	#cd_run,cddat(a0)
		move.w	#$0200,xspeed(a0)
		move.w	#$10,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_eggrun_run:
		cmpi.w	#$810,xposi(a0)
		bcc.b	?to_jump
		bsr	chk_pl_dir
		addi.w	#$50,d2
		cmpi.w	#$50*2,d2
		bcc.b	?100
		move.w	xposi(a1),d0
		addi.w	#$50,d0
		move.w	d0,xposi(a0)
	?100:
		subq.w	#$01,timer_wk(a0)
		bpl.b	?200
		move.w	#$20,timer_wk(a0)
		bsr	set_ase
	?200:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	eggman_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
	?to_jump:
		move.b	#$02,patno(a0)
		clr.w	xspeed(a0)
		tst.b	actflg(a0)
		bpl.b	?ret
		addq.b	#word,r_no1(a0)
		move.w	#$0080,xspeed(a0)
		move.w	#-$0200,yspeed(a0)
		move.b	#$02,patno(a0)
		move.w	#$50,timer_wk(a0)
		bset	#cd_eggjump,cddat(a0)
	?ret:
		jmp	actionsub	;@@@		bra	actionsub

	y_eggrun_jump:
		subq.w	#$01,timer_wk(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		addi.w	#$0010,yspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub


set_ase:
		lea	ase_set_tbl,a2
		bsr	set_actwk2
		move.b	#ase_ia,userflag(a1)
		move.b	#$05,patno(a1)
		move.w	#-$0100,xspeed(a1)
		subi.w	#$18,yposi(a1)
		move.w	#$08,timer_wk(a1)
		rts

*********************************************************
*							*
*	DOOR0E						*
*							*
*********************************************************
y_door0e:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_door0e_wait-?act_tbl
		dc.w	y_door0e_pchg-?act_tbl
		dc.w	y_door0e_fout-?act_tbl

	y_door0e_wait:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_run,cddat(a1)
		bne.b	?to_pchg
		bsr	door0e_rchk
		jmp	actionsub	;@@@		bra	actionsub
	?to_pchg:
		addq.b	#word,r_no1(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_door0e_pchg:
		bsr	door0e_rchk
		lea	door0e_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	y_door0e_fout:
		lea	playerwk,a1
		bclr	#cd_push,cddat(a1)
		bra	frameout_	;@@@		bra	frameout


door0e_rchk:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		move.w	#($10+22)/2,d1		; H SIZE
		move.w	#$40/2,d2		; V SIZE
		move.w	#$20,d3			; HIGH
		move.w	(sp)+,d4
		jmp	atariridesub	;@@@		bra	atariridesub

*********************************************************
*							*
*	ASE						*
*							*
*********************************************************
y_eggase:
		subq.w	#$01,timer_wk(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		addi.w	#$0010,yspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchk	;@@@		bra	frameoutchk


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_eggman_init_tbl:
	dc.l	eggman_pt	; PATTERN DATA ADDRESS
	dc.w	$0000		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_door0e_init_tbl:
	dc.l	door0e_pt	; PATTERN DATA ADDRESS
	dc.w	$2328		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	1		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_ase_init_tbl:
	dc.l	eggman_pt	; PATTERN DATA ADDRESS
	dc.w	$0000		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
door0e_set_tbl:
		dc.w	door0e_wk
		dc.b	y_eggman_act,door0e_ia
ase_set_tbl:
		dc.w	ase_wk
		dc.b	y_eggman_act,ase_ia

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
eggman_pg:
	dc.w	eggman_pg00-eggman_pg
	dc.w	eggman_pg01-eggman_pg	; use for boss 10
eggman_pg00:
	dc.b	6-1	;timer
	dc.b	02,03,04,-1
;;;	even
eggman_pg01:
	dc.b	6-1	;timer
	dc.b	06,07,-1
;;;	even

door0e_pg:
	dc.w	door0e_pg00-door0e_pg
door0e_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,-6
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
eggman_pt:
	dc.w	eggman_pt00-eggman_pt
	dc.w	eggman_pt01-eggman_pt
	dc.w	eggman_pt02-eggman_pt
	dc.w	eggman_pt03-eggman_pt
	dc.w	eggman_pt04-eggman_pt
	dc.w	eggman_pt05-eggman_pt
	dc.w	eggman_pt06-eggman_pt
	dc.w	eggman_pt07-eggman_pt

eggman_pt00:
	dc.b	$00,$03

_	set	egghead_vram
	spno	$e6,$0d,$0000+_,$f0	; HEAD 1
_	set	eggstnd_vram
	spno	$f6,$0e,$0000+_,$f0	; STAND 1
	spno	$0e,$0d,$000c+_,$f0	; STAND 1

eggman_pt01:
	dc.b	$00,$03

_	set	egghead_vram
	spno	$e6,$0d,$0010+_,$f0	; HEAD 3
_	set	eggstnd_vram
	spno	$f6,$0e,$0000+_,$f0	; STAND 1
	spno	$0e,$0d,$000c+_,$f0	; STAND 1

_	set	eggrun_vram
eggman_pt02:
; RUN1             Hsize 064 Vsize 056
	dc.b	$00,$05

	spno	$ec,$04,$0000+_,$e0
	spno	$e4,$0d,$0002+_,$f0
	spno	$f4,$0e,$000a+_,$f0
	spno	$04,$01,$0016+_,$e8
	spno	$04,$05,$0018+_,$10

eggman_pt03:
; RUN2             Hsize 064 Vsize 056
	dc.b	$00,$04

	spno	$ec,$04,$0000+_,$e0
	spno	$e4,$0d,$0002+_,$f0
	spno	$f4,$0e,$001c+_,$f0
	spno	$0c,$05,$0028+_,$f8

eggman_pt04:
; RUN3             Hsize 064 Vsize 056
	dc.b	$00,$04

	spno	$ec,$04,$0000+_,$e0
	spno	$e4,$0e,$002c+_,$f0
	spno	$fc,$0f,$0038+_,$f0
	spno	$0c,$01,$0048+_,$10

eggman_pt05:
; ASE              Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$004a+_,$f8

eggman_pt06:
	dc.b	$00,$03

_	set	egghead_vram
	spno	$e6,$0d,$0008+_,$f0	; HEAD 2
_	set	eggstnd_vram
	spno	$f6,$0e,$0000+_,$f0	; STAND 1
	spno	$0e,$0d,$000c+_,$f0	; STAND 1

eggman_pt07:
	dc.b	$00,$03

_	set	egghead_vram
	spno	$e7,$0d,$0008+_,$f0	; HEAD 2
_	set	eggstnd_vram
	spno	$f7,$0e,$0000+_,$f0	; STAND 2
	spno	$0f,$0d,$0014+_,$f0	; STAND 2



door0e_pt:
	dc.w	door0e_pt00-door0e_pt
	dc.w	door0e_pt01-door0e_pt
	dc.w	door0e_pt02-door0e_pt
	dc.w	door0e_pt03-door0e_pt

door0e_pt00:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$04

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$10,$05,$0000,$f8

door0e_pt01:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$03

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8

door0e_pt02:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$02

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8

door0e_pt03:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$01

	spno	$e0,$05,$0000,$f8
