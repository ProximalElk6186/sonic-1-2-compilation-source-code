	list off
	include	equ.lib
	include macro.lib
	list on
;
;
;	ƒGƒ“ƒfƒBƒ“ƒO‚É‚¢‚­‚Ì‚Í‚±‚±‚ðƒT[ƒ`‚µ‚Ä‰º‚³‚¢(E‚ª‚U‚±)
;	EEEEEE
;
	.extern	frameout,patchg,sinset,random,actionsub2,speedset2
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup

	.PUBLIC	boss7,b7oyaji

	.XREF	boss7pat,boss7chg,pistonpat
	.XREF	boss1pat,boss1chg,bossbomb

b7flag0		equ	$30		;2:”Ä—pƒtƒ‰ƒO‚P(Žå‚ÉOUT)
b7flag1		equ	$32		;2:”Ä—pƒtƒ‰ƒO‚Q(Žå‚É IN)
subr		equ	$34		;1:r_no1‚Ì‘ã‚í‚èB
bywork		equ	$35		;1:”Ä—pƒ[ƒN
lampadr		equ	$36		;2:ƒ‰ƒ“ƒv‚ÌƒAƒhƒŒƒXB‰ºˆÊ
pisadr0		equ	$38		;2:ƒsƒXƒgƒ“‚ÌƒAƒhƒŒƒXB‰ºˆÊ
pisadr1		equ	$3a		;2:
pisadr2		equ	$3c		;2:
pisadr3		equ	$3e		;2:

actwkadr	equ	$34		;4:–{‘Ì‚Ìƒ[ƒN‚ÌƒAƒhƒŒƒXB

wait_x		equ	$26e0
wait_y		equ	$0596

;ƒsƒXƒgƒ“ê—pB
boss_ride	equ	$30		;2:ƒ{ƒX‚ªæ‚Á‚Ä‚¢‚é‚©‚Ç‚¤‚©B
;	00 == no ride		ff == ride

;	‚b‚f‚Ìƒ[ƒhó‹µB
;
;	dco	pistoncg ,$300*$20	;$9c
;	dco	boss1cg  ,$400*$20	;$6c
;	dco	boss7cg  ,$470*$20	;$90
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;	†®†¢†¢†¢†¢†²
;	†¤‚d‚w‚h‚s†¤
;	†¶†¢†¢†¢†¢†º
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	ÅŒã‚Ì‘åƒ{ƒX‚¾[‚ÁII
;
;	.GLOBALS	ON

boss7:
		moveq	#00,d0
		move.b	r_no0(a0),d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:	
		dc.w	b7init-?jt	;0:—lX‚ÈƒXƒe[ƒ^ƒX‚ðŠm•ÛB

		dc.w	b7body-?jt	;1:ƒGƒbƒOƒ}ƒ“–{‘ÌB
		dc.w	b7console-?jt	;2:ƒRƒ“ƒ\[ƒ‹ƒpƒlƒ‹B
		dc.w	b7leg-?jt	;3:‘Ò‹@‚µ‚Ä‚¢‚é”òs‹@‚Ì‹rB
		dc.w	b7oyaji-?jt	;4:”òs‹@‚Éæ‚Á‚Ä‚©‚çB
		dc.w	b7ufo-?jt	;5:‘Ò‹@‚µ‚Ä‚¢‚é”òs‹@B
		dc.w	b7fire-?jt	;6:”òs‹@‚Éæ‚Á‚Ä‚©‚çB

	b7init_word:	;xposi yposi sprof batbase
		dc.w	$0100,$0100,$0470	;0:b7body		ok
		dc.l	boss7pat

		dc.w	$25b0,$0590,$0300	;1:b7console	OK
		dc.l	pistonpat

		dc.w	wait_x,wait_y,$03a0	;2:b7leg		OK
		dc.l	b7legpat

		dc.w	wait_x,wait_y,$0470	;3:b7oyaji
		dc.l	boss7pat

		dc.w	wait_x,wait_y,$0400	;4:b7ufo		OK
		dc.l	boss1pat

		dc.w	wait_x,wait_y,$0400	;5:b7fire		OK
		dc.l	boss1pat

	b7init_byte:	;r_no0 mstno sprpri sprhsize sprvsize
		dc.b	word*1,00,04,$40/2,50/2		;b7body		0
		dc.b	word*2,00,01,$24/2,$10/2	;b7console	1
		dc.b	word*3,00,03,00,00		;b7leg		2
		dc.b	word*4,00,03,00,00		;b7oyaji	3
		dc.b	word*5,00,03,$40/2,$40/2	;b7ufo		4
		dc.b	word*6,00,03,00,00		;b7fire		5
	b7init:
;		move.w	#$25a0,scralim_right	;ƒXƒNƒ[ƒ‹‚ðŽ~‚ß‚é
		lea	b7init_word(pc),a2
		lea	b7init_byte(pc),a3
		movea.l	a0,a1
		moveq	#06-1,d1	;‚U‚Â‚Ìƒp[ƒg‚É•ª‚©‚ê‚éB
		bra.s	?pass0
	?lp:
		jsr	actwkchk2
		bne.s	?no_work_left	;”ò‚ñ‚¾‚çD‚Ü‚µ‚­‚È‚¢B
	?pass0:
		move.b	#boss7_act,(a1)	;actno
		move.w	(a2)+,xposi(a1)
		move.w	(a2)+,yposi(a1)
		move.w	(a2)+,sproffset(a1)
		move.l	(a2)+,patbase(a1)
		move.b	(a3)+,r_no0(a1)
		move.b	(a3)+,mstno(a1)
		move.b	(a3)+,sprpri(a1)
		move.b	(a3)+,sprhsize(a1)
		move.b	(a3)+,sprvsize(a1)
		move.b	#af_scra,actflg(a1)
		bset.b	#af_screen,actflg(a0)
		move.l	a0,actwkadr(a1)
		dbra	d1,?lp
	?no_work_left:
;ƒsƒXƒgƒ“~‚S‚Æƒ‰ƒ“ƒv‚ðo‚·B
	make_lamp_and_pistons:
		lea	lampadr(a0),a2
		jsr	actwkchk
		bne.s	?no_work_left
		move.b	#lamp_act,(a1)
		move.w	a1,(a2)
		move.l	a0,actwkadr(a1)
		
		lea	pisadr0(a0),a2
		moveq	#00,d2		;‚h‚cƒiƒ“ƒo[B
		moveq	#04-1,d1	;ƒsƒXƒgƒ“‚S‘äB
	?lp:
		jsr	actwkchk2
		bne.s	?no_work_left
		move.w	a1,(a2)+	;ƒAƒhƒŒƒX‚ð‹L˜^B
		move.b	#piston_act,(a1)
		move.l	a0,actwkadr(a1)
		move.b	d2,userflag(a1)		;ƒsƒXƒgƒ“‚Ì”Ô†B
		addq.w	#word,d2
		dbra	d1,?lp
	?no_work_left:
		move.w	#00,subr(a0)
		move.b	#08,colicnt(a0)		;‚g‚o
*		move.b	#01,colicnt(a0)		;TEST
		
		move.w	#-1,b7flag0(a0)		;‰Šú‰»B

;------------------------------------------------------------------------------
	b7body:
		moveq	#00,d0
		move.b	subr(a0),d0
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)
		jmp	actionsub
	?jt:
		dc.w	b7m_wait-?jt	;0
		dc.w	b7m_piston-?jt	;1
		dc.w	b7m_lamp-?jt	;2
		dc.w	b7m_giveup-?jt	;3
		dc.w	b7m_run-?jt	;4
		dc.w	b7m_jump-?jt	;5
		dc.w	b7m_fly0-?jt	;6
		dc.w	b7m_fly1-?jt	;7

;---------------------------------------
;
;	ðŒ‚ª‘µ‚¤‚Ü‚Å“®‚©‚È‚¢B
;

	b7m_wait:
		tst.l	divdevwk+0
		bne.s	?exit
		cmpi.w	#$2450,scra_h_posit
		bcs.s	?exit
		addq.b	#word,subr(a0)	;ƒ‚[ƒh‚ði‚ß‚éB
	?exit:
		addq.l	#01,ranum
		rts
;---------------------------------------
;
;	ˆÚ“®‚ÍƒsƒXƒgƒ“‚É”C‚¹‚éB
;

	b7m_piston:	;ƒsƒXƒgƒ“‚ÅUŒ‚‚·‚éB
		tst.w	b7flag0(a0)
		bpl.s	?reguler
	;?init:
		clr.w	b7flag0(a0)
		jsr	random		;returned in d0.
		andi.w	#$0c,d0		;‘g‚Ý‡‚í‚¹”Ô†‚ð“¾‚éB0.4.8,c
		move.w	d0,d1	
		addq.w	#02,d1	
		tst.l	d0		;‚Ç‚Á‚¿‚Éæ‚é‚©B
		bpl.s	?pl
	;?mi:	
		exg	d1,d0
	?pl:
	;‚±‚ÌŽž“_‚ÅA‚„‚O‚Ì•û‚ÉƒGƒbƒOƒ}ƒ“‚Íæ‚éB
		lea	?piston_tbl(pc),a1
		move.w	(a1,d0.w),d0	;
		move.w	(a1,d1.w),d1	;

		move.w	d0,b7flag0(a0)	;ƒiƒ“ƒo[‚ð‹L˜^B
		moveq	#-1,d2
		move.w	pisadr0(a0,d0.w),d2
		movea.l	d2,a1		;ƒsƒXƒgƒ“‚ÌƒAƒhƒŒƒXB
		move.b	#-1,userflag+1(a1)	;‚¢‚­‚ºI
		move.w	#-1,boss_ride(a1)	;(æ‚Á‚Ä‚é)

		move.w	pisadr0(a0,d1.w),d2
		movea.l	d2,a1		;ƒsƒXƒgƒ“‚ÌƒAƒhƒŒƒXB
		move.b	#01,userflag+1(a1)	;‚¢‚­‚ºI
		move.w	#00,boss_ride(a1)	;(æ‚Á‚Ä‚È‚¢)
		move.w	#02-1,b7flag1(a0)	;ƒsƒXƒgƒ“ƒJƒEƒ“ƒ^B
		clr.b	bywork(a0)
		
		move.w	#$b7,d0			;
		jsr	soundset
		
	?reguler:	;ƒ_ƒ[ƒWƒ“ƒO‚Æs“®’†‚©‚¾‚¯‚ðŒ©‚éB
		tst.w	b7flag1(a0)	;
		bmi.w	?finish		;I—¹
	?damaging:	;ƒ_ƒ[ƒW’† ???
		bclr.b	#cd_right,cddat(a0)	;¶‚ðŒü‚­B
		move.w	xposi+actwk00,d0	;
		sub.w	xposi(a0),d0		;
		bcs.s	?left0			;
	;?rihgt:				;
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
	?left0:
		move.w	#($40+22)/2,d1	;ƒRƒŠƒWƒ‡ƒ“‚ð‚Æ‚éB
		move.w	#40/2,d2	;
		move.w	#40/2,d3	;
		move.w	xposi(a0),d4	;
		jsr	atariridesub	;

		tst.w	d4
		bgt.s	?collision
	?no_collision:
		tst.b	bywork(a0)	;ƒ_ƒ[ƒWƒ“ƒO‚ÌÅ’†‚©
		bne.s	?pass0		;
		bra.s	?go_on
	?collision:	;ƒRƒŠƒWƒ‡ƒ“”­¶B
		addq.w	#07,ranum	;“K“–B
		cmpi.b	#02,mstno+actwk00
		bne.s	?no_collision
		move.w	#$0300,d0		;‰EŒü‚«‚ÌƒXƒs[ƒhB
		btst.b	#cd_right,cddat(a0)	;‚Ç‚Á‚¿‚É‚¢‚é‚Ì‚©B
		bne.s	?right
	;?left:
		neg.w	d0			;¶Œü‚«‚ÌƒXƒs[ƒhB
	?right:
		move.w	d0,xspeed+actwk00	;ƒXƒs[ƒh‚ðƒZƒbƒg
		tst.b	bywork(a0)	;ƒ_ƒ[ƒWƒ“ƒO‚ÌÅ’†‚©
		bne.s	?pass0		;

		subq.b	#01,colicnt(a0)	;‚g‚oŒ¸ŽZB
		move.b	#100,bywork(a0)	;“{‚Á‚Ä‚éŽžŠÔB
		move.w	#$ac,d0			;”š”­‰¹B
		jsr	soundset
	?pass0:
		subq.b	#01,bywork(a0)
		beq.s	?go_on
		move.b	#03,mstno(a0)	;“{‚Á‚Ä‚é
		bra.s	?patchg
	?go_on:
		move.b	#01,mstno(a0)	;Î‚Á‚Ä‚éB
	?patchg:
		lea	boss7chg(pc),a1
		jmp	patchg
	?finish:
		tst.b	colicnt(a0)
		beq.s	?out
		
		addq.b	#word,subr(a0)	;‹S‰Î‚ÅUŒ‚‚¾II
		move.w	#-1,b7flag0(a0)	;
		clr.w	b7flag1(a0)	;
		rts
	?out:
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#word*03,subr(a0)	;‚â‚ç‚ê‚½B
		move.w	#$25c0,xposi(a0)	;‰ŠúˆÊ’uB
		move.w	#$053c,yposi(a0)	;
		move.b	#40/2,sprvsize(a0)	;cƒRƒŠƒWƒ‡ƒ“—pB
		rts

	?piston_tbl:	;o‚Ä‚­‚éƒsƒXƒgƒ“‚Ì‘g‚Ý‡‚í‚¹B
		dc.w	00*2,01*2	;‰º‚Q–{		‚O
		dc.w	01*2,02*2	;ŠO‚Q–{		‚S
		dc.w	02*2,03*2	;ã‚Q–{		‚W
		dc.w	03*2,00*2	;’†‚Q–{		‚P‚Q

;---------------------------------------
;
;	‹S‰Î‚ÅUŒ‚‚¾II
;

	b7m_lamp:	;‹S‰Î‚ÅUŒ‚‚·‚éB
		moveq	#-1,d0		;
		move.w	lampadr(a0),d0	;ƒAƒhƒŒƒX‚ðˆø‚«o‚·B
		movea.l	d0,a1		;
		tst.w	b7flag0(a0)
		bpl.s	?reguler
	;?init:	
		clr.w	b7flag0(a0)
		move.b	#-1,userflag+1(a1)	;‚¿‚å‚Á‚Æ•ÏXB
		bsr.s	?sound
	?reguler:
		moveq	#$0f,d0
		and.w	systemtimer+2,d0
		bne.s	?nosnd
		bsr.s	?sound
	?nosnd:
		tst.w	b7flag1(a0)		;I‚í‚Á‚½‚©H
		beq.s	?exit
		subq.b	#word,subr(a0)	;ƒ‚[ƒh‚ð–ß‚·B
		move.w	#-1,b7flag0(a0)	;
		clr.w	b7flag1(a0)	;
	?exit:
		rts
	?sound:
		move.w	#$b1,d0			;
		jmp	soundset
		
;---------------------------------------
;
;	‚n‚g@‚l‚x@‚f‚n‚cII		subr==word*3
;
	b7m_giveup:
		move.b	#$60/2,sprhsize(a0)
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		jsr	speedset2	;‰Á‘¬“x‚É‰e‹¿‚³‚ê‚È‚¢ˆÚ“®B
		move.b	#06,patno(a0)	;—¼Žè‚ðL‚°‚½ƒAƒNƒVƒ‡ƒ“B
		addi.w	#$0010,yspeed(a0)	;‰Á‘¬‚¾II
		cmpi.w	#$05b0-20,yposi(a0)
		bcs.s	?exit
		move.w	#$05b0-20,yposi(a0)
		addq.b	#word,subr(a0)	;ƒ‚[ƒhƒ`ƒFƒ“ƒWB
		move.b	#$40/2,sprhsize(a0)
		move.w	#$0100,xspeed(a0)
		move.w	#-$100,yspeed(a0)
		addq.b	#word,zone_flag		;5/1 wed
	?exit:
		bra.w	runaway_common2
;-----------------------------------
;
;	‘–‚Á‚Ä“¦‚°‚éB		subr==word*4
;
	b7m_run:
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		move.b	#04,mstno(a0)
		jsr	speedset2	;‰Á‘¬“x‚É‰e‹¿‚³‚ê‚È‚¢ˆÚ“®B
		addi.w	#$0010,yspeed(a0)	;‰Á‘¬‚¾II
		cmpi.w	#$05c0-29,yposi(a0)
		bcs.s	?pass
		move.w	#-$040,yspeed(a0)
	?pass:
		move.w	#$0400,xspeed(a0)
		move.w	xposi(a0),d0		
		sub.w	xposi+actwk00,d0	
		bpl.s	?left
		move.w	#$0500,xspeed(a0)
		bra	?00			;5/1 wed
	?left:
		subi.w	#14*8,d0		;14
		bcs.s	?00		;
		subi.w	#$0100,xspeed(a0)	;$0300
		
		subi.w	#8,d0			;15
		bcs.s	?00		;
		subi.w	#$0100,xspeed(a0)	;$0200

		subi.w	#8,d0			;16
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0180
		
		subi.w	#8,d0			;17
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0100
		
		subi.w	#8,d0			;18
		bcs.s	?00		;
		subi.w	#$0080,xspeed(a0)	;$0080

		subi.w	#8*7,d0			;19
		bcs.s	?00		;
		clr.w	xspeed(a0)
	?00:
		cmpi.w	#$26a0,xposi(a0)
		bcs.s	?exit
		move.w	#$26a0,xposi(a0)	;ƒWƒƒƒ“ƒv—p‚ÌƒXƒs[ƒhB
		move.w	#$0240,xspeed(a0)	;
		move.w	#-$4c0,yspeed(a0)
		addq.b	#word,subr(a0)	;ƒ‚[ƒhƒ`ƒFƒ“ƒWB
	?exit:
		bra.s	runaway_common
;-----------------------------------------------
;
;	”òs‹@‚É”ò‚Ñæ‚éB	subr==word*5
;
	b7m_jump:
		jsr	speedset2	;‰Á‘¬“x‚É‰e‹¿‚³‚ê‚È‚¢ˆÚ“®B
		cmpi.w	#$26e0,xposi(a0)	
		bcs.s	?pass0			
		clr.w	xspeed(a0)		
	?pass0:					
		addi.w	#$0034,yspeed(a0)	
		tst.w	yspeed(a0)		
		bmi.s	?pass1			
		cmpi.w	#wait_y-4,yposi(a0)	
		bcs.s	?pass1			
		move.w	#wait_y-4,yposi(a0)	
		clr.w	yspeed(a0)		
	?pass1:					
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	?exit
	?next_mode:
		addq.b	#word,subr(a0)		;ƒ‚[ƒhƒ`ƒFƒ“ƒW
		move.w	#-$180,yspeed(a0)	;ã¸‘¬“xB
		move.b	#01,colicnt(a0)		;‚È‚ñ‚Æí“¬‚Ü‚Å‚·‚é‚©I
	?exit:
	runaway_common:
		lea	boss7chg(pc),a1
		jsr	patchg
	runaway_common2:
		cmpi.w	#$2700,scralim_right
		bge.s	?already
		addq.w	#02,scralim_right
	?already:
						;5/1 wed
		cmpi.b	#word*6,subr(a0)	;
		bge.s	?no_coli		;
						;5/1 wed
		move.w	#($20+22)/2,d1	;ƒRƒŠƒWƒ‡ƒ“‚ð‚Æ‚éB
		move.w	#$e0/2,d2	;
		move.w	#$e0/2+1,d3	;
		move.w	xposi(a0),d4	;
		jmp	atariridesub	;
		
	?no_coli:				;5/1 wed
		rts				;5/1 wed
;---------------------------------------
;
;	’¹‚É‚È‚Á‚ÄEEE‡@	subr==word*6
;
	b7m_fly0:	;”ò‚ñ‚Å“¦‚°‚éB
		move.l	#boss1pat,patbase(a0)
		move.w	#$0400,sproffset(a0)
		move.b	#00,mstno(a0)
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		jsr	speedset2		;‰Á‘¬“x‚É‰e‹¿‚³‚ê‚È‚¢ˆÚ“®B
		cmpi.w	#$0544,yposi(a0)	
		bcc.s	?pass0			
		move.w	#$0180,xspeed(a0)	;‰¡ˆÚ“®‘¬“xB
		move.w	#-$018,yspeed(a0)	;
		move.b	#$0f,colino(a0)		;
		addq.b	#word,subr(a0)		;ƒ‚[ƒhƒ`ƒFƒ“ƒW
;		addq.b	#word,zone_flag		;5/1 wed
	?pass0:
		bra.w	runaway_common	;
;---------------------------------------
;
;	’¹‚É‚È‚Á‚ÄEEE‡A	subr==word*7
;
	b7m_fly1:	;”ò‚ñ‚Å“¦‚°‚éB
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		jsr	speedset2		;‰Á‘¬“x‚É‰e‹¿‚³‚ê‚È‚¢ˆÚ“®B
		tst.w	b7flag0(a0)		;ƒJƒEƒ“ƒ^[
		bne.s	?damaging
		tst.b	colino(a0)
		bne.s	?pass1
		move.w	#30,b7flag0(a0)

		move.w	#$ac,d0			;”š”­‰¹B
		jsr	soundset

	?damaging:
		subq.w	#01,b7flag0(a0)
		bne.s	?pass1
		tst.b	cddat(a0)	;Ž€‚ñ‚¾‚ç‚à‚¤‚±‚è‚¶‚å‚ñŽæ‚ç‚È‚¢B
		bpl.s	?again		;
		move.w	#$060,yspeed(a0)	;—Ž‚¿‚Ä‚¢‚­B
		bra.s	?pass1
	?again:		;
		move.b	#$0f,colino(a0)	;
	?pass1:
		cmpi.w	#$2790,xposi+actwk00
		blt.s	?pass2
		move.b	#01,plautoflag	;ƒ\ƒjƒbƒN‚ÌƒRƒ“ƒgƒ[ƒ‹B
		move.w	#00,swdata	;
		clr.w	mspeed+actwk00	;

		tst.w	yspeed(a0)		
		bpl.s	?pass3			
	*	move.b	#07,mstno+actwk00	;ã‚ðŒ©‚é
		move.w	#$0100,swdata		

	?pass2:
		cmpi.w	#$27e0,xposi+actwk00
		blt.s	?pass3
		move.w	#$27e0,xposi+actwk00
	?pass3:
		cmpi.w	#$2900,xposi(a0)
		bcs.s	?no_erase
		tst.b	actflg(a0)		;‚Í‚Ýo‚½‚çÁ‚·B
		bmi.s	?no_erase
;		EEEEEE
		move.b	#endingmd,gmmode	;ƒGƒ“ƒfƒBƒ“ƒO‚¾‚ºII

		bra.w	erase_status		;
	?no_erase:
		bra.w	runaway_common	;;

;---------------------------------------
;
;	ƒoƒbƒNƒtƒ@ƒCƒA
;
	b7fire:
		movea.l	actwkadr(a0),a1
		move.b	(a1),d0		
		cmp.b	(a0),d0		
		bne.w	erase_status	
		move.b	#7,mstno(a0)	;•’i‚Ío‚³‚È‚¢B
		cmpi.b	#word*6,subr(a1)	;“¦‚°‚Ä‹‚éÅ’†‚©H
		bge.s	?with_boss7
		bra.s	parts_sub2
	?with_boss7:
		tst.w	xspeed(a1)	;‰¡‚ÉˆÚ“®‚µ‚È‚¢‚Æ‚«‚ÍA
		beq.s	?jump		;o‚³‚È‚¢B
		move.b	#11,mstno(a0)
	?jump:
		lea	boss1chg(pc),a1
		jsr	patchg

;		bra.s	parts_sub
;-------------------------------
;
;	”òs‘D‚Æ‚l‚’DƒGƒbƒOƒ}ƒ“E‹r‚ð“¯’²‚³‚¹‚éB
;

parts_sub:
		movea.l	actwkadr(a0),a1		;–{‘Ì‚Ìƒ|ƒWƒVƒ‡ƒ“‚ð‚à‚ç‚¤B
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
parts_sub2:
		movea.l	actwkadr(a0),a1		;–{‘Ì‚Ìƒ|ƒWƒVƒ‡ƒ“‚ð‚à‚ç‚¤B
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;–{‘Ì‚ÌƒXƒe[ƒ^ƒX‚ð‚à‚ç‚¤B
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub

;---------------------------------------
;
;	‚¨‚â‚¶‚ÍAƒ}ƒXƒ^[ƒiƒ“ƒo[‚ÆˆÊ’u‚ð‘€ìB
;
	b7oyaji:
		movea.l	actwkadr(a0),a1	
		move.b	(a1),d0		
		cmp.b	(a0),d0		
		bne.w	erase_status	

		cmpi.l	#boss1pat,patbase(a1)	;‹ó‚È‚Ì‚©‚¨‚â‚¶ž‚Ý‚È‚Ì‚©B
		beq.s	?with_boss7		;
	;?empty:
		move.b	#10,patno(a0)	
		bra.s	parts_sub2	

	?with_boss7:
		move.b	#01,mstno(a0)	;ƒfƒtƒHƒ‹ƒg‚Ìƒ}ƒXƒ^[ƒiƒ“ƒo[
		tst.b	colicnt(a1)	;
		ble.s	?broken		;
	;?living:
		move.b	#06,mstno(a0)
		move.l	#boss1pat,patbase(a0)	;
		move.w	#$0400,sproffset(a0)	;
		lea	boss1chg(pc),a1
		jsr	patchg
		bra.w	parts_sub
	?broken:
		tst.b	actflg(a0)
		bpl.w	erase_status
		bsr	bossbomb
		move.b	#02,sprpri(a0)
		move.b	#00,mstno(a0)		;ƒ_ƒ[ƒW’†‚Ìmstno
		move.l	#broken_pat,patbase(a0)	;
		move.w	#$03a0,sproffset(a0)	;
		lea	brokenchg(pc),a1
		jsr	patchg
		bra.w	parts_sub

;---------------------------------------
;
;	ˆø‚«ž‚Ý‹r‚ÌƒAƒNƒVƒ‡ƒ“B
;
	b7leg:
		bset.b	#cd_right,cddat(a0)	;‰EŒü‚«‚¾I
		movea.l	actwkadr(a0),a1		;‹ó‚È‚Ì‚©‚¨‚â‚¶ž‚Ý‚È‚Ì‚©B
		cmpi.l	#boss1pat,patbase(a1)	;
		beq.s	?with_boss7
		bra	parts_sub2
	?with_boss7:
		move.w	xposi(a1),xposi(a0)	;ˆÊ’u‚ð‚à‚ç‚¤B
		move.w	yposi(a1),yposi(a0)	;
		
		tst.b	pattim(a0)	
		bne.s	?reguler	
		move.b	#20,pattim(a0)	
	?reguler:
		subq.b	#01,pattim(a0)	
		bgt.s	?pass0		
		addq.b	#01,patno(a0)	
		cmpi.b	#2,patno(a0)	
		bgt.w	erase_status	;ˆø‚«ž‚ÝI—¹B
	?pass0:
		bra.w	parts_sub
;-------------------------------
;
;	ƒRƒ“ƒgƒ[ƒ‹ƒpƒlƒ‹‚ÌƒAƒNƒVƒ‡ƒ“Bi‚¢‚é‚¾‚¯j

	b7console:
		move.b	#11,patno(a0)
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		bcs.s	?exit
		tst.b	actflg(a0)
		bpl.w	erase_status
	?exit:
		jmp	actionsub

;-------------------------------
;
;	‚¦‚Á‚®‚Ü‚ñ‚ð‘Ò‚Â”òs‹@iæ‚é‚Ü‚Åj
;

	b7ufo:
		move.b	#00,patno(a0)
		bset.b	#cd_right,cddat(a0)	;‰EŒü‚«‚¾I
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*6,subr(a1)
		bne.s	?exit
		cmpi.l	#boss1pat,patbase(a1)
		beq.w	erase_status
	?exit:
		bra	parts_sub2
;------------------------------------------------------------------------------
;	ƒ}ƒbƒv@ƒe[ƒuƒ‹
;	V‚µ‚¢•‚±‚°B

brokenchg:
	dc.w	?attack-brokenchg
?attack:
	dc.b	04-1
	dc.b	00,01,-1

broken_pat:
	dc.w	bo_demo_smp0-broken_pat	;00
	dc.w	bo_demo_smp1-broken_pat	;01

bo_demo_smp0	equ	$	;•‚±‚°‚¨‚â‚¶i‘åj
; E01              ‚gƒTƒCƒY 056 ‚uƒTƒCƒY 024
	dc.b	$06
	dc.b	-$1c,$08,$00,$20,-$0c	
	dc.b	-$14,$0d,$00,$23,-$1c	
	dc.b	-$14,$09,$00,$2b,$04	
	dc.b	-$4,$05,$20,$3a,-$1c	;‚Ô‚¿‰ó‚êƒ‰ƒCƒg
	dc.b	-$4,$0e,$20,$3e,$04	;‚Ú‚ë‚Ú‚ëƒGƒ“ƒWƒ“
	dc.b	$14,$04,$20,$4a,$04	;ƒGƒ“ƒWƒ“‚ÌƒPƒc

bo_demo_smp1	equ	$	;•‚±‚°‚¨‚â‚¶i¬j
; E02              ‚gƒTƒCƒY 024 ‚uƒTƒCƒY 024
	dc.b	$06
	dc.b	-$1c,$0a,$00,$31,-$0c
	dc.b	-$14,$05,$00,$23,-$1c	
	dc.b	-$14,$09,$00,$2b,$04	
	dc.b	-$4,$05,$20,$3a,-$1c	;‚Ô‚¿‰ó‚êƒ‰ƒCƒg
	dc.b	-$4,$0e,$20,$3e,$04	;‚Ú‚ë‚Ú‚ëƒGƒ“ƒWƒ“
	dc.b	$14,$04,$20,$4a,$04	;ƒGƒ“ƒWƒ“‚ÌƒPƒc
;bo_demo_smp2	equ	$
; E03              ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
;	dc.b	$01
;bo_demo_smp3	equ	$
; E04              ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
;	dc.b	$02



;---------------------------------------
;	ƒ}ƒbƒv@ƒe[ƒuƒ‹	‹r	
;
b7legpat:
	dc.w	b7leg_smp00-b7legpat	;0
	dc.w	b7leg_smp01-b7legpat	;1
	dc.w	b7leg_smp02-b7legpat	;2
b7leg_smp00	equ	$
; MM01             ‚gƒTƒCƒY 056 ‚uƒTƒCƒY 032
	dc.b	$02
	dc.b	$14,$0e,$28,$00,-$0c
	dc.b	$24,$00,$28,$0c,-$14

b7leg_smp01	equ	$
; MM02             ‚gƒTƒCƒY 056 ‚uƒTƒCƒY 024
	dc.b	$03
	dc.b	$0c,$05,$28,$0d,$0c
	dc.b	$1c,$00,$28,$11,$0c
	dc.b	$14,$0d,$28,$12,-$14

b7leg_smp02	equ	$
; MM03             ‚gƒTƒCƒY 056 ‚uƒTƒCƒY 016
	dc.b	$02
	dc.b	$0c,$01,$28,$1a,$0c
	dc.b	$14,$0c,$28,$1c,-$14

