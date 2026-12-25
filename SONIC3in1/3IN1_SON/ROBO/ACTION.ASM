;=========================
;	‚`‚b‚s§Œä
;=========================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	
	public	act_init
	public	action,		make_act,	make_sact
	public	kill_act,	kill_act0,	kill_act1
	public	act_for,	act_next,	act_next_cancel
	public	chrmove,	pat_set
	
;----------------------------------
;	‚`‚b‚sƒ[ƒN‰Šú‰»
;	input)	none
;----------------------------------
act_init:
	move.w	#chr_size*chr_number/4-1,d1
	
nt_act_init:
	lea	actwk,a0		; ffe000-fff000
	moveq	#0,d0
?lp:
	move.l	d0,(a0)+
	dbra	d1,?lp
	
;------------------------------------------------ ;
	lea	fadebuf,a2		; fade ‚Ì buf
	move.w	#4-1,d0
?lp0:
	clr.w	(a2)
	adda.l	#fbuf_size,a2
	dbra	d0,?lp0
	rts
	
;-------------------------------
;	‚`‚b‚sˆ—Às
;	input)	none
;-------------------------------
action:
	move.b	pauseflg0,d0
	rol.b	#1,d0
	andi.b	#00000001b,d0
	eori.b	#00000001b,d0
	
	move.b	pauseflg1,d1
	rol.b	#2,d1
	andi.b	#00000010b,d1
	eori.b	#00000010b,d1
	or.b	d0,d1
	ori.b	#00001100b,d1
	
	lea	actwk,a0
	move.w	#chr_number-1,d0
?lp:
	move.b	actid(a0),d2
	and.b	d1,d2
	beq	?nt
	
	push	d0-d1
	movea.l	actadr(a0),a1
	jsr	(a1)
	pop	d0-d1
?nt:
	adda.l	#chr_size,a0
	dbra	d0,?lp
	rts
	
;-------------------------------------------------
;	“ÁŒ ‚`‚b‚sì¬
;	input)	a1 <- act program address
;	output)	cy <- 1 : no work
;		a1 <- act work address (cy=0)
;	modifies)	only a1
;-------------------------------------------------
make_sact:
	bsr	make_act
	bcc	nt_make_sact
	
	movem.l	d0/a0,-(sp)
	lea	actwk,a0
	move.w	#chr_number-1,d0
?lp:
	btst	#7,actid+1(a0)	; 0 ‚È‚ç–¢g—p
	beq	?nt
	
	adda.l	#chr_size,a0
	dbra	d0,?lp
	movem.l	(sp)+,d0/a0
	stc			; set carry then no act
	rts
?nt:
	move.l	a1,actadr(a0)
	move.l	a0,a1
	
	adda.l	#6,a0
	move.w	#(chr_size-6)/2-1,d0
?lp0:
	move.w	#0,(a0)+	; Id ‚Æ actadr ˆÈŠO‚Ì buf ‚ğ clr
	dbra	d0,?lp0
	movem.l	(sp)+,d0/a0
	
nt_make_sact:
	ori.b	#10000000b,actid+1(a1) ;use this action
	clc			; carry clr
	rts
	
;-------------------------------------------------
;	‚`‚b‚sì¬
;	input)	a1 <- act program address
;	output)	cy <- 1 : no work
;		a1 <- act work address (cy=0)
;	modifies)	only a1
;-------------------------------------------------
make_act:
	movem.l	d0/a0,-(sp)
	lea	actwk,a0
	move.w	#chr_number-1,d0
?lp:
	tst.w	actid(a0)
	beq	?nt
	
	adda.l	#chr_size,a0
	dbra	d0,?lp
	movem.l	(sp)+,d0/a0
	stc
	rts
	
?nt:
	ori.w	#$ff00,d0
	move.w	d0,actid(a0)
	move.l	a1,actadr(a0)
	move.l	a0,a1
	movem.l	(sp)+,d0/a0
	clc
	rts
	
;-------------------------------------------------
;	‚`‚b‚s–•Á
;	input)	a0 or a1 <- act work address
;	modifies)	none
;-------------------------------------------------
kill_act:
kill_act0:
	movem.l	a2,-(sp)
	movea.l	a0,a2
	bra	nt_kill_act
	
kill_act1:
	movem.l	a2,-(sp)
	movea.l	a1,a2
	;bra	nt_kill_act
	
;------------------------------------------------ main loop ;
nt_kill_act:
	movem.l	d0-d1,-(sp)
	moveq	#0,d0
	move.w	#chr_size/4-1,d1
?lp:
	move.l	d0,(a2)+
	dbra	d1,?lp
	movem.l	(sp)+,d0-d1
	
	movem.l	(sp)+,a2
	rts
	
;-------------------------------------
;	‚`‚b‚s‚Ì‚e‚n‚q
;	input)	d0.w <- count_act
;-------------------------------------
act_for:
	move.w	d0,count_act(a0)
	move.l	(sp)+,actadr(a0)
	rts
	
;-------------------------------
;	‚`‚b‚s‚Ì‚m‚d‚w‚s
;-------------------------------
act_next:
	tst.w	count_act(a0)
	beq	?nt
	subq.w	#1,count_act(a0)
	beq	?nt
	
	move.l	(sp)+,d0
	rts
?nt:
	move.l	(sp)+,actadr(a0)
	rts
	
;---------------------------------------
;	‚`‚b‚s‚Ì‚m‚d‚w‚s(cancel‰Â)
;---------------------------------------
act_next_cancel:
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	bne	?nt
	
	tst.w	count_act(a0)
	beq	?nt
	subq.w	#1,count_act(a0)
	beq	?nt
	
	move.l	(sp)+,d0
	rts
?nt:
	clr.w	count_act(a0)
	move.l	(sp)+,actadr(a0)
	rts
	
;--------------------------------------------
;	ƒpƒ^[ƒ“ƒ`ƒFƒ“ƒW
;	input)	a0 <- act work address
;	output)	cy <- 1 : loop
;--------------------------------------------
pat_set:
	tst.b	change_timer(a0)
	beq	nt_pat_set
	
	subq.b	#1,change_timer(a0)
	rts
	
;------------------------------------------------ ;
nt_pat_set:
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	bcs	pat_set0
	bne	?nt
	stc
	rts				; loop ($fe)
	
?nt:
	movea.l	2(a2),a3
	movea.l	a3,a2
	bsr	pat_set0
	stc
	rts				; loop ($ff)
	
pat_set0:
	move.b	(a2)+,d0
	cmpi.b	#$f0,d0
	bcs	?nt
	bsr	?sub
?nt:
	move.b	d0,change_timer(a0)
	move.b	(a2)+,d0
	move.b	d0,typenum(a0)
	move.l	a2,table_pc(a0)
	clc
	rts
	
?sub:
	clr.w	d1
	move.b	d0,d1
	lsl.b	#3,d1
	andi.b	#00111000b,d1
	bsr	rnd
	andi.b	#00000111b,d0
	clr.w	d2
	move.b	d0,d2
	add.w	d1,d2
	move.b	tbl_pat_set(pc,d2.w),d0
	stc
	rts
	
tbl_pat_set:
	dc.b	48,96,2,108,64,70,80,92		; “µpati‚Ìwait
	dc.b	48,96,32,108,64,70,80,92	; Œûpaku‚Ìwait
	dc.b	00,00,00,00,00,70,80,92		; è‘«batabata(nasuguriv)wait
	dc.b	128,160,96,120,189,170,180,192	; “§–¾‚Õ‚æanime wait
	dc.b	0,0,0,0,32,16,12,48		; panoti
	dc.b	48,96,0,108,64,70,80,92
	dc.b	48,96,0,108,64,70,80,92
	dc.b	48,96,0,108,64,70,80,92
	
;----------------------------------------------------------
;	ƒLƒƒƒ‰ƒNƒ^À•W‚ÌŒvZ
;	input)	a0 <- act work address
;	output)	cy <- 1 : flame out
;		d0.bit7 <- flame out flag (0:x,1:y)
;	modifies)	d0,d1,d2
;----------------------------------------------------------
l_limit	equ	128
r_limit	equ	128+320
u_limit	equ	128
d_limit	equ	128+224
	
chrmove:
	move.b	chrstatus(a0),d0
	bsr	move_x
	bsr	move_y
	bsr	speedup_x
	bsr	speedup_y
	clc
	rts
	
;----------------------------------------
;	‚˜•ûŒü‚ÌˆÚ“®
;	input)	d0.b <- chrstatus
;----------------------------------------
move_x:
	btst	#1,d0
	bne	?nt
	rts
	
;------------------------------------------------ ;
?nt:
	move.l	px_h(a0),d1
	move.l	dx_h(a0),d2
	add.l	d2,d1		; d1.l <- new px
	
	btst	#5,d0
	bne	?nt1
	
	swap	d1		; d1.w <- px_h
	cmpi.w	#l_limit,d1
	bcs	?nt0
	
	cmpi.w	#r_limit,d1
	bcc	?nt0
	swap	d1
?nt1:
	move.l	d1,px_h(a0)
	rts
?nt0:
	movem.l	(sp)+,d0
	move.b	#$00,d0
	stc
	rts			; flame out
	
;----------------------------------------
;	‚™•ûŒü‚ÌˆÚ“®
;	input)	d0.b <- chrstatus
;----------------------------------------
move_y:
	btst	#0,d0
	bne	?nt
	rts
	
;------------------------------------------------ ;
?nt:
	move.l	py_h(a0),d1
	move.l	dy_h(a0),d2
	add.l	d2,d1		; d1.l <- new px
	
	btst	#4,d0
	bne	?nt1
	
	swap	d1		; d1.w <- px_h
	cmpi.w	#u_limit,d1
	bcs	?nt0
	
	cmpi.w	#d_limit,d1
	bcc	?nt0
	swap	d1
?nt1:
	move.l	d1,py_h(a0)
	rts
?nt0:
	movem.l	(sp)+,d0
	move.b	#$ff,d0
	stc
	rts			; flame out
	
;------------------------------------------
;	‚˜•ûŒü‚Ì‰Á‘¬
;	input)	d0.b <- chrstatus
;------------------------------------------
speedup_x:
	btst	#3,d0
	bne	?nt
	rts
	
;------------------------------------------------ ;
?nt:
	move.w	px_h(a0),d1
	cmp.w	scx(a0),d1
	bcs	?up			; px < scx
	bne	?down			; px > scx
	rts
?up:
	clr.l	d1
	move.w	sdx(a0),d1
	add.l	d1,dx_h(a0)
	rts
	
?down:
	clr.l	d1
	move.w	sdx(a0),d1
	sub.l	d1,dx_h(a0)
	rts
	
;-----------------------------------------
;	‚™•ûŒü‚Ì‰Á‘¬
;	input)	d0.b <- chrstatus
;-----------------------------------------
speedup_y:
	btst	#2,d0
	bne	?nt
	rts
	
;------------------------------------------------ ;
?nt:
	move.w	py_h(a0),d1
	cmp.w	scy(a0),d1
	bcs	?up			; py < scy
	bne	?down			; py > scy
	rts
?up:
	clr.l	d1
	move.w	sdy(a0),d1
	add.l	d1,dy_h(a0)
	rts
	
?down:
	clr.l	d1
	move.w	sdy(a0),d1
	sub.l	d1,dy_h(a0)
	rts
	
;-------------------------------------------------------------------- ;
