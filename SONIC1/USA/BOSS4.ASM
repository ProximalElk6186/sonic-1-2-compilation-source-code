	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss4,b4sball,b4sb_mini,boss4fire
	.XREF	boss1,boss1pat,bossbomb,sballpat,brobopat
	.XREF	speedset_m,speedset2,speedset,scoreup
	.XREF	boss1chg,boss2pat
	.XREF	firepat,emycol_d,ballset

	.extern	frameout,patchg,sinset,random,bgmset
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk
	.extern	burankoposiset,burankoposiset2,burankopat,ballpat

;ƒ[ƒNƒAƒTƒCƒ“
;‚PDƒ{ƒXê—p
;userflag+1	equ	$29	;1:—Ç‚­Žg‚¤ƒ[ƒN‚¾‚ËB
b4siso0		equ	$2a	;2:ƒV[ƒ\[‚Ìƒ[ƒNƒAƒhƒŒƒX‚Ì‰ºˆÊ‡@
b4siso1		equ	$2c	;2:		V		 ‡A
b4siso2		equ	$2e	;2:		V		 ‡B

;‚QDƒ{ƒX‚Æƒp[ƒc‹¤—pB
xposi_m		equ	$30	;4:ˆÚ“®‚ÌŠî–{‚É‚È‚é‰¡ˆÊ’uB
yposi_m		equ	$38	;4:ˆÚ“®‚ÌŠî–{‚É‚È‚écˆÊ’uB
boss_time	equ	$3c	;1:”Ä—p‚Ìƒ^ƒCƒ}[
boss_flag	equ	$3e	;1:”Ä—p‚Ìƒtƒ‰ƒO
boss_angle	equ	$3f	;1:ŽOŠpŠÖ”—pƒ[ƒNB

;‚RD‚¨‚â‚¶EƒoƒbƒNƒtƒ@ƒCƒAEƒmƒYƒ‹—p
actwkadr	equ	$34	;4:–{‘Ì‚Ìƒ[ƒN‚ÌƒAƒhƒŒƒXB

;‚SDƒ\ƒjƒbƒN—pB
jumpflag	equ	$3c	;1: jumpflag

;‚TDƒV[ƒ\[‚Ì”š’e—pB
sxp_m		equ	$30	;4:xposi_m  ‘Š“–
syp_m		equ	$34	;4:yposi_m  ‘Š“–
sysp_m		equ	$38	;4:yspeed_m ‘Š“–
sisoo_flag	equ	$3a	;1:¶‰º‚OC…•½‚PC‰E‰º‚Q
				;@ƒpƒ^[ƒ“ƒiƒ“ƒo[‚ÆƒCƒR[ƒ‹‚É‚È‚éB
s_actwkadr	equ	$3c	;4:




;ƒiƒ“ƒo[ƒAƒTƒCƒ“B
screen_l	equ	$2000		;¶‘¤ƒXƒNƒ[ƒ‹‚ÌŒÀŠEB
xstop_l		equ	screen_l+08	;ˆÚ“®Žž‚Ì¶’[‚Æ
xstop_r		equ	xstop_l+8*(40-1-1)	;‰E’[‚Ìƒ|ƒWƒVƒ‡ƒ“B
y_upper		equ	$02c0-19*8	;Šî€‚É‚È‚écˆÊ’uB
end_scr_limit	equ	$2160	;1fc8

horizon_V	equ	$0200	;’Êí‚Ì‰¡ƒXƒs[ƒhB¡‰ñ‚Íâ‘Î‚PˆÈ‰ºIII
rise_V		equ	$02c0	;ã¸‚·‚éƒXƒs[ƒhB
fall_V		equ	$0280	;~‰º‚·‚éƒXƒs[ƒhB
fire_wait	equ	40	;UŒ‚’†‚Ì’âŽ~ŽžŠÔB
swidth	equ	$28		;
xs0	equ	screen_l+$10	;
xs1	equ	xs0+swidth*2	;
xs2	equ	xs1+12		;
xs3	equ	xs2+swidth*2	;
xs4	equ	xs3+12		;
xs5	equ	xs4+swidth*2	;


;------------------------------------------------------------------------------
;	†®†¢†¢†¢†¢†²
;	†¤‚d‚w‚h‚s†¤
;	†¶†¢†¢†¢†¢†º
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	‚y‚n‚m‚d‚Si‚r‚s‚`‚q ‚k‚h‚f‚g‚s ‚y‚n‚m‚dj‚Ìƒ{ƒXB
;
;
boss4
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss4init-?jt	;boss4init   ‰Šú‰»	    00
		dc.w	boss4move-?jt	;boss4move   ”òs‘D	    02
		dc.w	boss4oyaji-?jt	;boss4oyaji  ƒGƒbƒOƒ}ƒ“	    04
		dc.w	boss4fire-?jt	;boss4fire   ƒoƒbƒNƒtƒ@ƒCƒA 06
		dc.w	boss4nozzle-?jt	;boss4nozzle ƒmƒYƒ‹	    08
;---------------------------------------
	boss4_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,4	;”òs‘D
		dc.b	word*2,1,4	;ƒGƒbƒOƒ}ƒ“
		dc.b	word*3,7,4	;ƒoƒbƒNƒtƒ@ƒCƒA
		dc.b	word*4,0,3	;ƒmƒYƒ‹	mstno ‚Íƒ_ƒ~[B
;---------------------------------------
;
;	ƒ{ƒX‚S‰Šú‰»B
;
boss4init:
		move.w	#xstop_r+$50,xposi(a0)
		move.w	#y_upper,yposi(a0)
		
		move.w	xposi(a0),xposi_m(a0)	;Šî–{ƒ|ƒWƒVƒ‡ƒ“‚ð
		move.w	yposi(a0),yposi_m(a0)	;ƒZƒbƒgB
		move.b	#$0f,colino(a0)		;ƒRƒŠƒWƒ‡ƒ“‚Ì‘å‚«‚³B
		move.b	#8,colicnt(a0)		;‚g‚o

		lea	boss4_tbl(pc),a2	;‰Šú‰»ƒf[ƒ^ƒe[ƒuƒ‹B
		movea.l	a0,a1		;
		moveq	#4-1,d1		;‚S‚Â‚Ìƒp[ƒc‚É•ª‚©‚ê‚éB
		bra.s	?pass0		;
	?lp:
		jsr	actwkchk2		;ˆÈ‰º?pass0‚Ü‚ÅA–{‘ÌˆÈŠO—pB
		bne.s	?no_work_left		;‚±‚±‚Å”ò‚ñ‚¾‚ç­‚µ¢‚éB
		move.b	#boss4_act,actno(a1)	
		move.w	xposi(a0),xposi(a1)	;–{‘Ìƒ|ƒWƒVƒ‡ƒ“‚ðƒRƒs[B
		move.w	yposi(a0),yposi(a1)	;
	?pass0:
		bclr.b	#cd_right,cddat(a0)	;¶‚ðŒü‚­B
		clr.b	r_no1(a1)		;ƒXƒe[ƒ^ƒX‚ðƒZƒbƒgB
		move.b	(a2)+,r_no0(a1)		
		move.b	(a2)+,mstno(a1)		
		move.b	(a2)+,sprpri(a1)	
		move.l	#boss1pat,patbase(a1)	
		move.w	#$0400,sproffset(a1)	
		move.b	#af_scra,actflg(a1)	
		move.b	#$40/2,sprhsize(a1)	
		move.l	a0,actwkadr(a1)		;–{‘Ì‚Ìƒ[ƒN‚ÌƒAƒhƒŒƒXB
		dbra	d1,?lp
	?no_work_left:				;ƒCƒjƒVƒAƒ‹‚ÌI—¹B
;ƒV[ƒ\[‚ð‘{‚¹II	‚R‘ä‚ ‚é‚Í‚¸‚¾I
		lea	actwk01,a1	;ƒ[ƒN‚Ìæ“ªB
		lea	b4siso0(a0),a2	;‚Î‚Á‚Ó‚ŸB
		moveq	#sisoo_act,d0
		moveq	#63-1,d1
	?lp1:
		cmp.b	(a1),d0		;‚±‚¢‚Â‚ÍƒV[ƒ\[‚©H
		bne.s	?next
		tst.b	userflag(a1)	;‚µ‚©‚àƒ{ƒX—p‚©H
		beq.s	?next
		move.w	a1,(a2)+	;‰ºˆÊƒAƒhƒŒƒX‚¾‚¯•Û‘¶B
	?next:
		adda.w	#$40,a1		;ƒAƒhƒŒƒX‚ði‚ß‚éB
		dbra	d1,?lp1

;---------------------------------------
;
;	ƒ{ƒX‚S‚ÌƒAƒNƒVƒ‡ƒ“B
;

boss4move:
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)

		lea	boss1chg,a1	;ƒpƒ^[ƒ“ƒ`ƒFƒ“ƒWB
		jsr	patchg		;

		moveq	#03,d0		;cddat ‚Ì‚¤‚¿‚Ì¶‰E‚Ìƒrƒbƒg‚Æ
		and.b	cddat(a0),d0	;iƒWƒƒƒ“ƒv^•à‚«j‚Ìƒrƒbƒg‚ð•ÛŽB
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	?jt:				;		     r_no1
		dc.w	b4_cutin-?jt	;‰E’[‚©‚ço‚Ä‚­‚éB	00
		dc.w	b4_swing-?jt	;¶‰E‚ÉU‚éB		01
		dc.w	b4_attack-?jt	;UŒ‚‚·‚éB		02
		dc.w	b4_bomb-?jt	;”š”­‚·‚éB		03
		dc.w	b4_fall-?jt	;—Ž‚¿‚éB		04
		dc.w	b4_runaway-?jt	;“¦‚°‚éB		05

;-------------------------------
;
;	ƒ{ƒX‚S“oêB
;	r_no1 == word*0

	b4_cutin:
		move.w	#-$100,xspeed(a0)		;‰¡ƒXƒs[ƒh‚ðÝ’èB
		cmpi.w	#xstop_r-$18,xposi_m(a0)	;Š’è‚ÌˆÊ’u‚Ü‚Å
		bcc.s	?pass0				;ˆÚ“®‚µ‚½‚©H
		addq.b	#word,r_no1(a0)			;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
	?pass0:
;		bra.s	b4move_common

;-------------------------------
;
;	ƒ{ƒX‚S‚Ì‹¤’Ê•”•ªB
;

	b4move_common:
		bsr	speedset_m		;ƒ}ƒXƒ^ƒ|ƒWƒVƒ‡ƒ“‚ÅˆÚ“®B
		move.b	boss_angle(a0),d0	;ã‰º‚É¬‚³‚­ƒtƒƒtƒ‚·‚éB
		addq.b	#2,boss_angle(a0)	;
		jsr	sinset			;
		asr.w	#6,d0			;
		add.w	yposi_m(a0),d0		;
		move.w	d0,yposi(a0)		;
		move.w	xposi_m(a0),xposi(a0)	;
		bra.s	b4move_common3
	b4move_common2:
		bsr	speedset_m		;ƒ}ƒXƒ^ƒ|ƒWƒVƒ‡ƒ“‚ÅˆÚ“®B
		move.w	yposi_m(a0),yposi(a0)	;•\Ž¦—p‚Ìˆ’uB
		move.w	xposi_m(a0),xposi(a0)	;@@ V
	b4move_common3:

		cmpi.b	#word*3,r_no1(a0)	;”š”­’†‚©H
		bcc.s	?jump2
		tst.b	cddat(a0)		;ƒ_ƒ[ƒW‚ðŽó‚¯‚«‚Á‚½‚©H
		bmi.s	?die
		tst.b	colino(a0)		;ƒ_ƒ[ƒW‚ðŽó‚¯‚½‚©H
		bne.s	?jump2
		tst.b	boss_flag(a0)		;ƒ_ƒ[ƒWƒ“ƒO’†‚©H
		bne.s	?jump
		move.b	#32,boss_flag(a0)	;“_–ÅŽžŠÔ‚ÌÝ’èB
		move.w	#$ac,d0			;”š”­‰¹B
		jsr	soundset
	?jump:					;ƒ_ƒ[ƒW’†‚Ì“_–ÅB
		lea	colorwk+$11*2,a1	
		moveq	#0,d0			;•B
		tst.w	(a1)
		bne.s	?jump1
		move.w	#$eee,d0		;”’B
	?jump1:
		move.w	d0,(a1)			;ƒJƒ‰[Ý’èB
		subq.b	#1,boss_flag(a0)
		bne.b	?jump2
		move.b	#$0f,colino(a0)		;ƒRƒŠƒWƒ‡ƒ“ÄŠJB
	?jump2:
		rts
	?die:		;‚â‚ç‚ê‚¿‚á‚Á‚½B
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#word*3,r_no1(a0)	;”š”­‚Ìƒ‚[ƒh‚ÖB
		move.b	#60*2,boss_time(a0)	;”š”­ŽžŠÔ‚ÌÝ’è
		clr.w	xspeed(a0)
		rts

;-------------------------------
;
;	ƒ{ƒX‚S¶‰E‚ÉˆÚ“®B
;	r_no1 == word*1

	b4_swing:
		move.w	xposi_m(a0),d0		;‰¡ˆÊ’u‚ð“¾‚éB
		move.w	#horizon_V,xspeed(a0)	;¶‚©‚ç‰E‚ÖB
		btst.b	#cd_right,cddat(a0)	;‚Ç‚¿‚ç‚ðŒü‚¢‚Ä‚¢‚é‚©H
		bne.s	?right
	;?left:
		neg.w	xspeed(a0)	;‰E‚©‚ç¶‚ÖB
		cmpi.w	#xstop_l,d0	;¶’[‚É—ˆ‚½‚©‚ÈH
		bgt.s	?common		;‚Ü‚¾B
		bra.s	?dir_change	;•ûŒü“]Š·B
	?right:
		cmpi.w	#xstop_r,d0	;‰E’[‚Ö’…‚¢‚½‚©H
		blt.s	?common		;‚Ü‚¾B
	?dir_change:
		bchg.b	#cd_right,cddat(a0)	;•ûŒü‚ð“]Š·B
	?common:
		;ˆÊ’u‚ð‚Ý‚ÄA‚±‚±‚ÅUŒ‚‚·‚é‚©‚ð”»’fB
		move.w	xposi(a0),d0	;ƒ{ƒX‰¡ˆÊ’uB
		moveq	#-1,d1		;•„†Šg’£—pB
		moveq	#03-1,d2	;ƒV[ƒ\[‚R‘äB
		lea	b4siso0(a0),a2	;Ši”[Œ³B
		moveq	#swidth,d4	;’†S‚©‚ç‚ÌƒIƒtƒZƒbƒgB
		tst.w	xspeed(a0)
		bpl.s	?going_right
	;?going_left:
		neg.w	d4
	?going_right:
	?lp:
		move.w	(a2)+,d1	;
		movea.l	d1,a3		;ƒV[ƒ\[‚ÌƒAƒhƒŒƒX‚ðŽæ‚èo‚·B

		btst.b	#cd_rideon,cddat(a3)	;ƒ\ƒjƒbƒN‚ªæ‚Á‚Ä‚¢‚½‚ç
		bne.s	?next			;—Ž‚Æ‚³‚È‚¢B

		move.w	xposi(a3),d3	;ƒV[ƒ\[‚Ì’†SˆÊ’uB
		add.w	d4,d3		;ƒV[ƒ\[‚Ì’[B
		sub.w	d0,d3		;
		beq.s	?go_fight	;
	?next:
		dbra	d2,?lp
	?exit:
		move.b	d2,userflag(a0)	;‚±‚±‚É‚«‚½‚çUŒ‚‚Í–³‚µ‚æB
		bra.w	b4move_common
	?go_fight:
		move.b	d2,userflag(a0)	;‚Ç‚ÌƒV[ƒ\[‚Ìã‚©‹L˜^B
		addq.b	#word,r_no1(a0)	;ƒ‚[ƒh‚ðUŒ‚‚ÖB
		move.b	#fire_wait,boss_time(a0)	;UŒ‚’†‚ÍŽ~‚Ü‚éB
		bra.w	b4move_common

;-------------------------------
;
;	ƒ{ƒX‚SUŒ‚B
;	r_no1 == word*2

	b4_attack:
		cmpi.b	#fire_wait,boss_time(a0)
		bne.s	?reguler
	;?siso_address:
		moveq	#-1,d0		;•„†Šg’£—pB
		move.b	userflag(a0),d0
		ext.w	d0
		bmi.s	?no_attack	;‚±‚±‚ÅƒWƒƒƒ“ƒv‚Í”ñí‚É¢‚éB
		subq.w	#02,d0	
		neg.w	d0	
		add.w	d0,d0	
		lea	b4siso0(a0),a1
		move.w	(a1,d0.w),d0
		movea.l	d0,a2		;ƒV[ƒ\[‚ÌƒAƒhƒŒƒXB
	;?Does_this_siso_have_a_ball???:
		lea	actwk01,a1
		moveq	#63-1,d1
	?lp:
		cmp.l	s_actwkadr(a1),d0	;
		beq.s	?no_attack		;
		adda.w	#$40,a1			;
		dbra	d1,?lp
	;?There_are_no_balls_Then_go_ATTACK!!	“S‹…‚ðì‚éB

		move.l	a0,-(sp)		;ƒ{ƒXƒAƒhƒŒƒX‚ðƒvƒbƒVƒ…B
		lea	(a2),a0			;ƒV[ƒ\[ƒAƒhƒŒƒX‚ðƒZƒbƒgB
		jsr	actwkchk2
		movea.l	(sp)+,a0	;movea ‚Í ccr ‚ª•Ï‰»‚µ‚È‚¢B
		bne.s	?no_attack	;ƒ[ƒN‚ª‚È‚¯‚è‚á‚µ‚©‚½‚È‚¢B
		move.b	#b4sball_act,(a1)	;actno
		move.w	xposi(a0),xposi(a1)	;
		move.w	yposi(a0),yposi(a1)	;
		addi.w	#$20,yposi(a1)		;ƒ{ƒX‚Ìyposi‚ð‹L˜^B
		move.b	cddat(a2),cddat(a1)	;
		move.l	a2,s_actwkadr(a1)	;ƒV[ƒ\[‚ÌƒAƒhƒŒƒX‚ð‹L˜^B
	?reguler:
		subq.b	#01,boss_time(a0)
		beq.s	?no_attack
	?exit:
		bra.w	b4move_common3
	?no_attack:
		subq.b	#word,r_no1(a0)
		bra.w	b4move_common

;-------------------------------
;
;	ƒ{ƒX‚S”š”­
;	r_no1 == word*3

	b4_bomb:
		subq.b	#1,boss_time(a0)	;?die ‚ÅÝ’è‚µ‚Ä‚ ‚éB
		bmi.s	?jump
		bra.w	bossbomb		;in  boss1.asm
	?jump:
		addq.b	#word,r_no1(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		clr.w	yspeed(a0)		;—Ž‰º‚Ì‚½‚ßB
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		bclr.b	#cd_die,cddat(a0)
		clr.w	xspeed(a0)		;‰¡ˆÚ“®’âŽ~B
		move.b	#-24,boss_time(a0)	;—Ž‚¿‚éƒ^ƒCƒ}[B
		tst.b	bossflag
		bne.s	?exit
		move.b	#1,bossflag		;‚È‚É‚©‚ð“`‚¦‚éB
	?exit:
		bra.w	b4move_common3
		
;-------------------------------
;
;	ƒ{ƒX‚S—Ž‰º
;	r_no1 == word*4

	b4_fall:
		addq.b	#01,boss_time(a0)
		beq.s	?turn		
		bpl.s	?rise_up	
	?falling:
		addi.w	#$18,yspeed(a0)		;‰Á‘¬‚µ‚È‚ª‚ç—Ž‚¿‚éB
		bra.s	?exit
	?turn:
		clr.w	yspeed(a0)	
		bra.s	?exit
	?rise_up:
		cmpi.b	#32,boss_time(a0)	;ã¸I‚í‚è‚©H
		bcs.s	?go_up			;ã¸’†
		beq.s	?fire			;ƒAƒtƒ^ƒo[ƒi[“_‰Î
		cmpi.b	#42,boss_time(a0)
		bcs.s	?exit
		addq.b	#word,r_no1(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		bra.s	?exit
	?go_up:
		subi.w	#$08,yspeed(a0)		;‰Á‘¬‚µ‚È‚ª‚çã‚ª‚éB
		bra.s	?exit
	?fire:
		clr.w	yspeed(a0)		;ã¸I—¹B
;		jsr	actwkchk		;ƒAƒtƒ^[ƒo[ƒi[
;		bne.s	?exit			;ƒ[ƒN‚Ì‹ó‚«‚ª–³‚©‚Á‚½B
;		move.b	#yarare2_act,(a1)	;actno
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$84,d0
		jsr	bgmset
	?exit:
		bra.w	b4move_common2
;-------------------------------
;
;	ƒ{ƒX‚S“¦”ðs
;	r_no1 == word*5

	b4_runaway:
		move.w	#$400,xspeed(a0)	;“¦‚°‚ÌƒXƒs[ƒhB
		move.w	#-$040,yspeed(a0)	;@@@V
		cmpi.w	#end_scr_limit,scralim_right	;ƒŠƒ~ƒbƒ^[Ý’èB
		bcc.s	?jump
		addq.w	#2,scralim_right	;ƒŠƒ~ƒbƒ^[‚ðæ‚Éi‚ß‚éB
		bra.s	?jump2
	?jump:
		tst.b	actflg(a0)		;‰æ–Ê“à‚É‹‚é‚©H
		bpl.w	erase_status		;o‚½‚©‚çÁ‚µ‚¿‚á‚¦I
	?jump2:
		bsr.w	speedset_m		;ˆÚ“®
		bra.w	b4move_common
;------------------------------------------------------------------------------
;
;	”òs‘D‚Éæ‚Á‚Ä‚¢‚é‚l‚’DƒGƒbƒOƒ}ƒ“‚ÌƒAƒNƒVƒ‡ƒ“B
;

boss4oyaji:
		moveq	#00,d0
		moveq	#01,d1		;ƒ}ƒXƒ^ƒiƒ“ƒo[B
		movea.l	actwkadr(a0),a1	;–{‘Ì‚Ìƒ[ƒN‚ð’T‚µo‚·B
		move.b	r_no1(a1),d0	;–{‘Ì‚Ìó‘ÔB

		cmpi.b	#word*3,d0	;”š”­’†‚©H
		bmi.s	?pass1
		moveq	#10,d1		;•‚±‚°ƒGƒbƒOƒ}ƒ“B
		bra.s	?jump
	?pass1:
		tst.b	colino(a1)	;ƒ_ƒ[ƒWƒ“ƒO‚ÌÅ’†‚©HH
		bne.s	?pass2
		moveq	#05,d1		;‚Ñ‚Á‚­‚èƒGƒbƒOƒ}ƒ“B
		bra.s	?jump
	?pass2:
		cmpi.b	#word*2,actwk+r_no0	;ƒ\ƒjƒbƒN‚Íƒ_ƒ[ƒW’†‚©H
		bcs.s	?jump
		moveq	#04,d1			;Î‚¤ƒGƒbƒOƒ}ƒ“B
	?jump:
		move.b	d1,mstno(a0)	;ƒ}ƒXƒ^ƒiƒ“ƒo[‚ðƒZƒbƒgB

		cmpi.b	#word*5,d0	;“¦‚°‚Ä‚¢‚éÅ’†‚©H
		bne.b	?jump0
		move.b	#06,mstno(a0)	;ƒ}ƒXƒ^ƒiƒ“ƒo[‚ðƒZƒbƒgB
		tst.b	actflg(a0)	;‰æ–ÊŠO‚Ü‚Å“¦‚°Ø‚Á‚½‚Ì‚©H
		bpl.w	erase_status
	?jump0:
		bra.s	boss4sub

;------------------------------------------------------------------------------
;
;	”òs‘D‚ÌƒoƒbƒNƒtƒ@ƒCƒAB
;

boss4fire:
		move.b	#08,mstno(a0)
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*5,r_no1(a1)	;“¦‚°‚Ä‹‚éÅ’†‚©H
		bne.b	?jump0
		tst.b	actflg(a0)	;“¦‚°‚Ìˆ—B
		bpl.w	erase_status	;@@V
		move.b	#11,mstno(a0)
		bra.s	?jump
	?jump0:
;		tst.w	xspeed(a1)	;‰¡‚ÉˆÚ“®‚µ‚È‚¢‚Æ‚«‚ÍA
;		beq.b	?jump		;o‚³‚È‚¢B
		cmpi.b	#word*4,r_no1(a1)	;”š”­’†HH
		bgt.s	?jump
		cmpi.b	#word*2,r_no1(a1)	;UŒ‚’†HH
		blt.s	?jump
		move.b	#7,mstno(a0)
	?jump:
;		bra.s	boss4sub
;-------------------------------
;
;	”òs‘D‚Æ‚l‚’DƒGƒbƒOƒ}ƒ“EƒmƒYƒ‹‚ð“¯’²‚³‚¹‚éB
;

boss4sub:
		lea	boss1chg,a1	;‚l‚’DƒGƒbƒOƒ}ƒ“‚ÆƒoƒbƒNƒtƒ@ƒCƒA‚Í
		jsr	patchg		;ƒpƒ^[ƒ“ƒ`ƒFƒ“ƒW‚ð‚·‚éB
boss4sub2:
		movea.l	actwkadr(a0),a1		;–{‘Ì‚Ìƒ|ƒWƒVƒ‡ƒ“‚ð‚à‚ç‚¤B
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;–{‘Ì‚ÌƒXƒe[ƒ^ƒX‚ð‚à‚ç‚¤B
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub
;-------------------------------
;
;	”òs‘D‚ÌƒmƒYƒ‹B
;

boss4nozzle:
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*5,r_no1(a1)	;“¦‚°‚Ä‹‚éÅ’†‚©H
		bne.b	?jump0
		tst.b	actflg(a0)	;“¦‚°‚Ìˆ—B
		bpl.w	erase_status
	?jump0:
		move.l	#boss2pat,patbase(a0)	;ƒXƒvƒ‰ƒCƒg•\Ž¦—pB
		move.w	#$246c,sproffset(a0)	;
		move.b	#03,patno(a0)		;
		bra.s	boss4sub2


;------------------------------------------------------------------------------
;
;	ƒ{ƒX‚ªƒV[ƒ\[‚É—Ž‚Æ‚·“S‹…‚ÌƒAƒNƒVƒ‡ƒ“B


b4sball:
		moveq	#00,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jsr	?jt(pc,d0.w)	

		move.w	sxp_m(a0),d0	;
		andi.w	#$ff80,d0	;‰¡ˆÊ’u‚©‚çƒtƒŒ[ƒ€ƒAƒEƒg‚ð”»’fB
		move.w	scra_h_posit,d1	;
		subi.w	#$0080,d1	;
		andi.w	#$ff80,d1	;
		sub.w	d1,d0		;
		bmi.w	erase_status	;
		cmpi.w	#$280,d0	;
		bhi.w	erase_status	;
		jmp	actionsub	;
	?jt:
		dc.w	b4sb_init-?jt	;0
		dc.w	b4sb_fall-?jt	;1
		dc.w	b4sb_wait-?jt	;2
		dc.w	b4sb_jump-?jt	;3
		dc.w	b4sb_bomb-?jt	;4
		dc.w	b4sb_mini-?jt	;5

;---------------------------------------
;
;	ƒCƒjƒVƒAƒ‹B	r_no0 == word * 0
;

	b4sb_init:
		move.l	#sballpat,patbase(a0)	;ƒ}ƒbƒvƒAƒhƒŒƒXB
		move.w	#$0518,sproffset(a0)	;ƒIƒtƒZƒbƒgƒf[ƒ^B
		move.b	#01,patno(a0)		;ƒpƒ^[ƒ“ƒiƒ“ƒo[‚ðƒZƒbƒg
		ori.b	#af_scra,actflg(a0)	;ƒXƒNƒ[ƒ‹‚Éæ‚éB
		move.b	#4,sprpri(a0)		;“à•”“I‚Èƒvƒ‰ƒCƒIƒŠƒeƒBB
		move.b	#$8b,colino(a0)		;ƒRƒŠƒWƒ‡ƒ“‚Ìƒf[ƒ^B	
		move.b	#$18/2,sprhsize(a0)	;‰¡‚Ì‘å‚«‚³B
		movea.l	s_actwkadr(a0),a1	;–{‘Ì‚É‚È‚éƒV[ƒ\[‚ÌƒAƒhƒŒƒXB
		move.w	xposi(a1),sxp_m(a0)	;
		move.w	yposi(a1),syp_m(a0)	;
		bset.b	#cd_right,cddat(a0)	;‰E‚ðŒü‚­B
		move.w	xposi(a0),d0		;Ž©•ª‚ÌˆÊ’uB
		cmp.w	xposi(a1),d0		;ƒV[ƒ\[‚Ì‚Ç‚¿‚ç‘¤‚É‚ ‚é‚Ì‚©H
		bgt.s	?pass0
		bclr.b	#cd_right,cddat(a0)	;¶‚ðŒü‚­B
		move.b	#2,sisoo_flag(a0)	;
	?pass0:
		addq.b	#word,r_no0(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
;-------------------------------
;
;	‘Â‚¿‚Ä‚¢‚­EEE	r_no0 == word * 1
;
	b4sb_fall:
		jsr	speedset	;—Ž‰ºB
		move.l	s_actwkadr(a0),a1	;ƒV[ƒ\[‚ÌƒAƒhƒŒƒXB
		lea	sballtbl,a2	;
		moveq	#0,d0		;
		move.b	patno(a1),d0	;0,1,2
		move.w	xposi(a0),d1	;
		sub.w	sxp_m(a0),d1	;
		bcc.s	?jump0		
		addq.w	#2,d0		;d0 == 2 or 3
	?jump0:
		add.w	d0,d0		
		move.w	syp_m(a0),d1	
		add.w	(a2,d0.w),d1	;Šî–{cˆÊ’u‚ÉƒIƒtƒZƒbƒg‚ð‰Á‚¦‚éB
		cmp.w	yposi(a0),d1	
		bgt.s	?jump2		;‚Ü‚¾ƒV[ƒ\[‚É‚Æ‚Ç‚©‚È‚¢B

;ƒV[ƒ\[‚É‚Â‚¢‚½B
		move.l	s_actwkadr(a0),a1
		moveq	#2,d1			;
		btst.b	#cd_right,cddat(a0)	;‚Ç‚¿‚ç‚ðŒü‚¢‚Ä‚¢‚é‚Ì‚©B
		beq.s	?jump			;¶
		moveq	#0,d1			;‰E
	?jump:					;
		move.w	#30*08,userflag(a0)	;ŽžŒÀ”š’eB
		move.b	#10,pattimm(a0)
		move.b	pattimm(a0),pattim(a0)
		bra.w	fall_down_common
	?jump2:
		rts

;-------------------------------
;
;	ƒV[ƒ\[‚Éæ‚Á‚Ä‚¢‚éBr_no0 == word * 2
;

	b4sb_wait:
		move.l	s_actwkadr(a0),a1		;–{‘Ì‚Ìƒ[ƒNƒAƒhƒŒƒXB
		moveq	#0,d0			;
		move.b	sisoo_flag(a0),d0	;–{‘Ì‚ÆƒV[ƒ\[ƒtƒ‰ƒO‚ð”äŠr
		sub.b	sisoo_flag(a1),d0	;‡@…•½¨ŒX‚«
		beq.b	?jump4			;‡AŒX‚«¨”½“]
		bcc.b	?jump			;‡B•Ï‰»‚¹‚¸	?jump4
		neg.b	d0			;‚ð‹‚ß‚éB
	?jump:
		move.w	#-$818,d1		;‡@…•½¨ŒX‚«‚Ìê‡‚Ìyspeed
		move.w	#-$114,d2		;@@@@V@@      xspeed
		cmpi.b	#1,d0			
		beq.b	?jump3			

		move.w	#-$0960,d1		;a10	ˆÈ‰º‡AŒX‚«¨”½“]‚Ìê‡
		move.w	#-$00f4,d2		;0de
		cmpi.w	#$09c0,sysp_m(a1)	;ƒ\ƒjƒbƒN‚ÌyspeedB
		blt.b	?jump3			;
		move.w	#-$a20,d1		;-$e00
		move.w	#-$080,d2		;-$096
	?jump3:
		move.w	d1,yspeed(a0)		;‡@‡A‚Ì‹¤’Ê•”•ªB
		move.w	d2,xspeed(a0)		
		move.w	xposi(a0),d0		;
		sub.w	sxp_m(a0),d0		;
		bcc.b	?jump2			;‰¡‚ÌˆÊ’u‚ð’†S‚Æ”ä‚×‚ÄA
		neg.w	xspeed(a0)		;•K—v‚È‚ç‚Î‰¡Œü‚«‚ÌƒXƒs[ƒh‚ð
	?jump2:					;•„†”½“]‚·‚éB
		move.b	#01,patno(a0)		;gray

		move.w	#"SP",userflag(a0)

		addq.b	#word,r_no0(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
		bra	b4sb_jump		;ƒWƒƒƒ“ƒv‚ÉˆÚsB


	?jump4:	;–{‘Ì‚Æ sisoo_flag ‚ª“¯‚¶ê‡B
		lea	sballtbl,a2		
		moveq	#0,d0			;@@ ŒX‚«F ¶@•½@‰E
		move.b	patno(a1),d0		;–{‘Ì‚Ìpatno@0 , 1 & 2
		move.w	#$28,d2			;’†S‚©‚ç‚Ì‹——£‚Ì‘å‚«‚³B
		move.w	xposi(a0),d1		;
		sub.w	sxp_m(a0),d1		;’†S‚©‚ç‚Ç‚¿‚ç‘¤‚É‚¢‚é‚Ì‚©B
		bcc.b	?jump0			;
		neg.w	d2			;¶‘¤‚Ìê‡B
		addq.w	#2,d0			;d0 == 2 or 3
	?jump0:
		add.w	d0,d0			;d0=0/1/2/3
		move.w	syp_m(a0),d1		;’†SˆÊ’uB
		add.w	(a2,d0.w),d1		;cˆÊ’uƒIƒtƒZƒbƒgB
		move.w	d1,yposi(a0)		;VcˆÊ’uB
		add.w	sxp_m(a0),d2		;
		move.w	d2,xposi(a0)		;
		clr.w	yposi+2(a0)		;‚¸‚ê‚é‚Ì‚Í¢‚é‚Ì‚Å
		clr.w	xposi+2(a0)		;¬”“_ˆÈ‰º‚ðØ‚èŽÌ‚Ä‚éB
;	ŽžŒÀ”š’e‚Ìˆ—B
		subq.w	#01,userflag(a0)
		bne.s	blink_sball
	?bomb:
		move.w	#"SP",userflag(a0)
		move.b	#word*4,r_no0(a0)
		rts

	blink_sball:
		cmpi.w	#120,userflag(a0)
		bne.s	?pass2
		move.b	#05,pattimm(a0)
	?pass2:
		cmpi.w	#60,userflag(a0)
		bne.s	?pass1
		move.b	#02,pattimm(a0)
	?pass1:
		subq.b	#01,pattim(a0)
		bgt.s	?pass0
		bchg.b	#00,patno(a0)
		move.b	pattimm(a0),pattim(a0)
	?pass0:
		rts
;-------------------------------
;
;	”ò‚Ñã‚ª‚Á‚Ä‚¢‚éB	r_no0 == word * 3
;
	b4sb_jump:
;	ƒ{ƒX‚Æ‚ÌƒRƒŠƒWƒ‡ƒ“B
		lea	actwk01,a1	;ƒ{ƒX‚ð’T‚·B
		moveq	#boss4_act,d0
		moveq	#$40,d1
		moveq	#63-1,d2
	?lp:
		cmp.b	(a1),d0	;
		beq.s	?find	;
		adda.w	d1,a1	;
		dbra	d2,?lp	;
		bra.s	?reguler	;‚±‚±‚ÅƒWƒƒƒ“ƒv‚Í‚º‚Á‚Ä[‚Ü‚¶[B
	?find:
		move.w	xposi(a1),d0	;ƒ{ƒX
		move.w	yposi(a1),d1	;
		move.w	xposi(a0),d2	;”š’e
		move.w	yposi(a0),d3	;
		lea	special_colision0(pc),a2
		lea	special_colision1(pc),a3

		move.b	(a2)+,d4	;boss left edge
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d0,d2
		bcs.s	?reguler

		move.b	(a2)+,d4	;boss right edge
		ext.w	d4
		add.w	d4,d0
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d2
		cmp.w	d2,d0
		bcs.s	?reguler
		
		move.b	(a2)+,d4	;boss upper edge
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d1,d3
		bcs.s	?reguler
		
		move.b	(a2)+,d4	;boss lower edge
		ext.w	d4
		add.w	d4,d1
		move.b	(a3)+,d4
		ext.w	d4
		add.w	d4,d3
		cmp.w	d3,d1
		bcs.s	?reguler
		
		addq.b	#word,r_no0(a0)		;Ž©•ª‚à”š”­B
		clr.w	userflag(a0)
		clr.b	colino(a1)		;ƒ{ƒX‚ÆƒRƒŠƒWƒ‡ƒ“”­¶B
		subq.b	#1,colicnt(a1)		;
		bne.s	?reguler		;
		bset.b	#cd_die,cddat(a1)	;
		clr.w	xspeed(a0)		;ˆÚ“®‚à‚µ‚È‚¢B
		clr.w	yspeed(a0)		;
	?reguler:
		tst.w	yspeed(a0)	
		bpl.b	?down		
	?up:	;ã¸
		jsr	speedset	
		move.w	syp_m(a0),d0	
		subi.w	#$2f,d0		
		cmp.w	yposi(a0),d0	;‚à‚Æ‚ÌˆÊ’u‚©‚ç$30ˆÈã‚ ‚ª‚Á‚½‚©H
		bgt.b	?end		
		jsr	speedset	;‚Ü‚¾ã‚ª‚Á‚Ä‚È‚¢‚©‚ç‚à‚¤ˆê‰ñˆÚ“®B
	?end:
		bra	blink_sball
;		rts
	?down:	;~‰º
		jsr	speedset	;ˆÚ“®B
		move.l	s_actwkadr(a0),a1	;ƒV[ƒ\[‚ÌƒAƒhƒŒƒXB
		lea	sballtbl,a2	;
		moveq	#0,d0		
		move.b	patno(a1),d0	;0,1,2
		move.w	xposi(a0),d1	;
		sub.w	sxp_m(a0),d1	;
		bcc.b	?jump0		
		addq.w	#2,d0		;d0 == 2 or 3
	?jump0:
		add.w	d0,d0		
		move.w	syp_m(a0),d1	
		add.w	(a2,d0.w),d1	;Šî–{cˆÊ’u‚ÉƒIƒtƒZƒbƒg‚ð‰Á‚¦‚éB
		cmp.w	yposi(a0),d1	
		bgt.b	?end
		move.l	s_actwkadr(a0),a1		;ƒV[ƒ\[‚É‚Â‚¢‚½B
		moveq	#2,d1			;
		tst.w	xspeed(a0)		;‚Ç‚¿‚ç‚ðŒü‚¢‚Ä‚¢‚é‚Ì‚©B
		bmi.b	?jump			;¶
		moveq	#0,d1			;‰E
	?jump:					;
		move.w	#$0000,userflag(a0)	;•ª—ô‚µ‚È‚¢B

	fall_down_common:
		move.b	d1,sisoo_flag(a1)	;sisoo_fjag‚ð“ˆê‚·‚éB
		move.b	d1,sisoo_flag(a0)	;
		cmp.b	patno(a1),d1		;ƒpƒ^[ƒ“ƒiƒ“ƒo[‚Æ”äŠrB
		beq.b	?jump1			;“¯‚¶‚È‚ç‚Î–â‘è‚Í‚È‚¢B

		bclr.b	#cd_rideon,cddat(a1)	;ƒ\ƒjƒbƒN‚Íæ‚Á‚Ä‚¢‚½‚Ì‚©HH
		beq.b	?jump1			;‚¢‚È‚©‚Á‚½B
		clr.b	r_no1(a1)		;–{‘Ì‚ÌƒAƒNƒVƒ‡ƒ“‚ð‘€ìB‡@
		move.b	#word,r_no0(a1)		;			 ‡A

		lea	playerwk,a2		;ƒ\ƒjƒbƒN‚ð‘Å‚¿ã‚°‚éB
		move.w	yspeed(a0),yspeed(a2)	;Ž©•ª‚Ì‚xƒXƒs[ƒh‚ð”½“]‚µ‚Ä
		neg.w	yspeed(a2)		;ƒ\ƒjƒbƒN‚É“ü‚ê‚Ä‚â‚éB
		cmpi.b	#01,patno(a1)		;¡‚Í…•½‚©H
		bne.s	?pass0
		asr	yspeed(a2)
	?pass0:
		bset.b	#cd_jump,cddat(a2)	;ƒ\ƒjƒbƒN‚ÍƒWƒƒƒ“ƒv’†‚¾B
		bclr.b	#cd_rideon,cddat(a2)	;ƒ\ƒjƒbƒN‚Í‰½‚É‚àæ‚Á‚Ä‚¢‚È‚¢B
		clr.b	jumpflag(a2)		;jumpflag‚ðƒNƒŠƒAB
		move.l	a0,-(sp)
		lea	(a2),a0
		jsr	ballset			;‚±‚±‚Åƒ{[ƒ‹‚É‚µ‚Ä‚â‚éB
		movea.l	(sp)+,a0
		move.b	#word,r_no0(a2)		;ƒAƒNƒVƒ‡ƒ“‚Ìƒ‚[ƒh‚ð•ÏXB
		move.w	#$cc,d0			;ƒTƒEƒ“ƒhB
		jsr	soundset		;
	?jump1:
		clr.w	xspeed(a0)		;ƒXƒs[ƒh‚ð‚OƒNƒŠƒAB
		clr.w	yspeed(a0)		;
		addq.b	#word,r_no0(a0)		;ƒEƒGƒCƒg‚É•ÏXB
	?jump2:
		bra	blink_sball
	sballtbl:
		dc.w	-$08,-$1c,-$2f,-$1c,-$08
	special_colision0:
		dc.b	-$30/2.and.$ff,$30
		dc.b	-$30/2.and.$ff,$30
	special_colision1:
		dc.b	$10/2,-$10
		dc.b	$10/2,-$10
;-------------------------------
;
;	”š”­B			r_no0 == word * 4
;

	b4sb_bomb:
		move.b	#yarare2_act,(a0)	;actno
		clr.b	r_no0(a0)
		cmpi.w	#"SP",userflag(a0)
		beq.s	?bullet
		rts
	?bullet:
		move.w	syp_m(a0),yposi(a0)
		moveq	#4-1,d1
		lea	speedtbl(pc),a2
	?loop:
		jsr	actwkchk
		bne.s	?worknai		;z=0:ok	z=1:no
	?jump3:
		move.b	#b4sball_act,(a1)	;
		move.b	#word*5,r_no0(a1)	;
		move.l	#minipat,patbase(a1)	;
		move.b	#03,sprpri(a1)		;
		move.w	#$0518,sproffset(a1)	;ƒIƒtƒZƒbƒgƒf[ƒ^B
		move.w	xposi(a0),xposi(a1)	;
		move.w	yposi(a0),yposi(a1)	;
		move.w	(a2)+,xspeed(a1)	;
		move.w	(a2)+,yspeed(a1)	;
		move.b	#24+$80,colino(a1)	;
		ori.b	#af_scra,actflg(a1)	;ƒXƒNƒ[ƒ‹‚Éæ‚éB
		bset.b	#af_screen,actflg(a1)	;‰æ–Ê“à‚É‚¢‚éB

		move.b	#$18/2,sprhsize(a1)
	?worknai:
		dbra	d1,?loop
		rts
	speedtbl:	;”ò‚ÑŽU‚éƒXƒs[ƒhB
		dc.w	-$100,-$340,-$0a0,-$240
		dc.w	$0100,-$340,$0a0,-$240

;-------------------------------
;
;	”š”­Œã‚Ì‹…B			r_no0 == word * 5
;
	b4sb_mini:
		jsr	speedset2	
		move.w	xposi(a0),sxp_m(a0)	;
		move.w	yposi(a0),syp_m(a0)	;
		addi.w	#$18,yspeed(a0)	
		moveq	#04,d0			;‹­ˆø‚Èƒpƒ^[ƒ“ƒ`ƒFƒ“ƒWB
		and.w	systemtimer+2,d0	;
		lsr.w	#02,d0			;
		move.b	d0,patno(a0)		;
		tst.b	actflg(a0)	
		bpl.w	erase_status	
		rts
;------------------------------------------------------------------------------
minipat:
	dc.w	mini0-minipat
	dc.w	mini1-minipat
mini0:	; B11              ‚gƒTƒCƒY 008 ‚uƒTƒCƒY 008
	dc.b	$01
	dc.b	$fc,$00,$00,$27,$fc
mini1:	; B12              ‚gƒTƒCƒY 008 ‚uƒTƒCƒY 008
	dc.b	$01
	dc.b	$fc,$00,$00,$28,$fc

