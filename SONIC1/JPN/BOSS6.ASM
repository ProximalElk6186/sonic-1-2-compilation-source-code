	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss6,b6blk,boss7pat,boss7chg
	.XREF	boss1pat,boss1chg,speedset,speedset_m,boss2pat,bossbomb
	.XREF	switch2pat
	.extern	frameout,patchg,sinset,random,actionsub2,speedset2
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup

xstop_r		equ	$2140
sw_x		equ	$2130	;ƒXƒCƒbƒ`‚Ì‚wˆÊ’uB
sw_y		equ	$05bc	;	@ ‚x
initx		equ	$2160
inity		equ	$05a4
xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
boss_time	equ	$3c		;2:”Ä—p‚Ìƒ^ƒCƒ}[
boss_flag	equ	$3e		;1:”Ä—p‚Ìƒtƒ‰ƒO
boss_angle	equ	$3f		;1:ŽOŠpŠÖ”—pƒ[ƒNB
actwkadr	equ	$34		;4:–{‘Ì‚Ìƒ[ƒN‚ÌƒAƒhƒŒƒXB


;------------------------------------------------------------------------------
;	†®†¢†¢†¢†¢†²
;	†¤‚d‚w‚h‚s†¤
;	†¶†¢†¢†¢†¢†º
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	‚y‚n‚m‚d‚Ui‚r‚b‚q‚`‚o ‚a‚q‚`‚h‚mj—p@ƒ{ƒX‚P‚ÌƒAƒNƒVƒ‡ƒ“B
;

boss6:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss6init-?jt	;boss6init   ‰Šú‰»	00
		dc.w	boss6move-?jt	;boss6move  ƒGƒbƒOƒ}ƒ“	04
		dc.w	boss6swtch-?jt	;boss6switch ƒXƒCƒbƒ`	06
		
;---------------------------------------
	boss6_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,3	;ƒGƒbƒOƒ}ƒ“
		dc.b	word*2,0,3	;ƒXƒCƒbƒ`
;---------------------------------------
;
;	ƒ{ƒX‚U‰Šú‰»B
;
boss6init:
		lea	boss6_tbl(pc),a2	;‰Šú‰»ƒf[ƒ^ƒe[ƒuƒ‹B
	?body:
		move.w	#initx,xposi(a0)	;Šî–{ƒ|ƒWƒVƒ‡ƒ“‚ð
		move.w	#inity,yposi(a0)	;ƒZƒbƒgB
		move.b	#$0f,colino(a0)		;
		move.b	#16,colicnt(a0)		;‚g‚o
		bclr.b	#cd_right,cddat(a0)	;¶‚ðŒü‚­B
		clr.b	r_no1(a0)		;ƒXƒe[ƒ^ƒX‚ðƒZƒbƒgB
		move.b	(a2)+,r_no0(a0)		;
		move.b	(a2)+,mstno(a0)		;
		move.b	(a2)+,sprpri(a0)	;
		move.l	#boss7pat,patbase(a0)	;
		move.w	#$0400,sproffset(a0)	;
		move.b	#af_scra,actflg(a0)	;
		bset.b	#af_screen,actflg(a0)	;
		move.b	#$40/2,sprhsize(a0)	;
	?switch:
		jsr	actwkchk2		;ˆÈ‰º?pass0‚Ü‚ÅA–{‘ÌˆÈŠO—pB
		bne.s	?no_work_left		;‚±‚±‚Å”ò‚ñ‚¾‚ç­‚µ¢‚éB
		move.l	a0,actwkadr(a1)		;–{‘Ì‚ðŠo‚¦‚é
		move.b	#boss6_act,(a1)		;actno
		move.w	#sw_x,xposi(a1)		;ˆÊ’u‚ðÝ’èB
		move.w	#sw_y,yposi(a1)		;
		clr.b	r_no1(a0)		;ƒXƒe[ƒ^ƒX‚ðƒZƒbƒgB
		move.b	(a2)+,r_no0(a1)		;
		move.b	(a2)+,mstno(a1)		;
		move.b	(a2)+,sprpri(a1)	;
		move.l	#switch2pat,patbase(a1)	;
		move.w	#$04a4,sproffset(a1)	;
		move.b	#af_scra,actflg(a1)	;
		bset.b	#af_screen,actflg(a1)	;
		move.b	#$20/2,sprhsize(a1)	;
		move.b	#$00,patno(a1)		;—ˆ‚½‚©‚çƒpƒ^[ƒ“‚ð•Ï‚¦‚éB
	?no_work_left:				;ƒCƒjƒVƒAƒ‹‚ÌI—¹B
;---------------------------------------
;
;	ƒ{ƒX‚U‚ÌƒAƒNƒVƒ‡ƒ“B
;

boss6move:
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jsr	?jt(pc,d1.w)	
		lea	boss7chg(pc),a1	;ƒpƒ^[ƒ“ƒ`ƒFƒ“ƒWB
		jsr	patchg		;
;		moveq	#03,d0		;cddat ‚Ì‚¤‚¿‚Ì¶‰E‚Ìƒrƒbƒg‚Æ
;		and.b	cddat(a0),d0	;iƒWƒƒƒ“ƒv^•à‚«j‚Ìƒrƒbƒg‚ð•ÛŽB
;		andi.b	#$fc,actflg(a0)	;
;		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	?jt:			;			     r_no1(a0)
		dc.w	b6_wait-?jt	;ƒ\ƒjƒbƒN‚ð‘Ò‚ÂB	00
		dc.w	b6_smile-?jt	;Î‚¤B			02
		dc.w	b6_jump-?jt	;”ò‚ÔB			04
		dc.w	b6_s_again-?jt	;I‚í‚éB		06

;-------------------------------
	b6_wait:	;ƒ\ƒjƒbƒN‚ð‘Ò‚ÂB	00
		move.w	xposi(a0),d0	
		sub.w	xposi+actwk00,d0
		cmpi.w	#$0080,d0		;ƒ\ƒjƒbƒN‚Í—ˆ‚½‚©H
		bcc.s	?pass0			;ˆÚ“®‚µ‚½‚©H
		addq.b	#word,r_no1(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
		move.w	#60*3,boss_time(a0)	;ƒJƒEƒ“ƒ^[
		move.b	#01,mstno(a0)
	?pass0:
;		bra.s	b6move_common
;-------------------------------
;
;	ƒ{ƒX‚U‚Ì‹¤’Ê•”•ªB
;

	b6_s_again:		;I‚í‚éB		06
	b6move_common:
		jmp	speedset2		;ƒ}ƒXƒ^ƒ|ƒWƒVƒ‡ƒ“‚ÅˆÚ“®B
;-------------------------------
	b6_smile:	;Î‚¤B			02
		subq.w	#01,boss_time(a0)	
		bne.s	?exit			
		addq.b	#word,r_no1(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
		move.b	#02,mstno(a0)
		addi.w	#04,yposi(a0)		;‚µ‚á‚ª‚Þ
		move.w	#15,boss_time(a0)	;ƒEƒGƒCƒgƒJƒEƒ“ƒ^B
	?exit:
		bra.s	b6move_common
;-------------------------------
	b6_jump:	;”ò‚ÔB		04
		subq.w	#01,boss_time(a0)
		bgt.s	?exit
		bne.s	?reguler
		move.w	#-$00fc,xspeed(a0)	;ŽŸ‰ñˆÚ“®‘¬“x‚ðƒZƒbƒgB
		move.w	#-$03c0,yspeed(a0)	;
	?reguler:
		cmpi.w	#sw_x+2,xposi(a0)
		bgt.s	?pass0
		clr.w	xspeed(a0)
	?pass0:
		addi.w	#$0024,yspeed(a0)
		tst.w	yspeed(a0)
		bmi.s	?pass1
		cmpi.w	#sw_y-39,yposi(a0)
		bcs.s	?pass1
		move.w	#"SW",userflag(a0)	;ƒXƒCƒbƒ`‚ÉƒXƒCƒbƒ`iHHj
		cmpi.w	#sw_y-33,yposi(a0)
		bcs.s	?pass1
		move.w	#sw_y-33,yposi(a0)
		clr.w	yspeed(a0)
	?pass1:
		move.w	xspeed(a0),d0
		or.w	yspeed(a0),d0
		bne.s	?exit
	?break_floor:
		lea	actwk00,a1	;ƒuƒƒbƒN‚ð‚³‚ª‚¹I
		moveq	#63-1,d0	
		moveq	#$40,d1		
	?lp:
		adda.w	d1,a1
		cmpi.b	#b6blk_act,(a1)
		dbeq	d0,?lp
		bne.s	?exit
		move.w	#"GO",userflag(a1)	;—Ž‚¿‚ëII
		addq.b	#word,r_no1(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		move.b	#01,mstno(a0)
	?exit:
		bra.w	b6move_common

;------------------------------------------------------------------------------
boss6swtch:		;ƒXƒCƒbƒ`
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jmp	?jt(pc,d0.w)	
	?jt:
		dc.w	b6s_wait-?jt
		dc.w	b6s_pushed-?jt
	b6s_wait:
		movea.l	actwkadr(a0),a1		;ƒ{ƒX‚ÍŠ’è‚ÌˆÊ’u‚É—ˆ‚½‚Ì‚©H
		cmpi.w	#"SW",userflag(a1)	
		bne.s	?exit			
		move.b	#01,patno(a0)		;—ˆ‚½‚©‚çƒpƒ^[ƒ“‚ð•Ï‚¦‚éB
		addq.b	#word,r_no1(a0)		;ƒAƒNƒVƒ‡ƒ“‚ài‚ß‚éB
	?exit:
	b6s_pushed:
		jmp	actionsub	;
;------------------------------------------------------------------------------

boss7chg:
	dc.w	b7chg00-boss7chg	;—§‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.w	b7chg01-boss7chg	;—§‚Á‚ÄÎ‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.w	b7chg02-boss7chg	;‚µ‚á‚ª‚ñ‚ÅƒWƒƒƒ“ƒv‚·‚é‚¨‚â‚¶
	dc.w	b7chg03-boss7chg	;—§‚Á‚Ä“{‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.w	b7chg04-boss7chg	;“¦‚°‚é‚¨‚â‚¶
	dc.w	b7chg05-boss7chg	;”ò‚Ñæ‚é‚¨‚â‚¶
	dc.w	b7chg06-boss7chg	;—¼Žè‚ðL‚°‚½‚¨‚â‚¶

b7chg00:	;—§‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.b	127-1
	dc.b	00,-1
b7chg01:	;—§‚Á‚ÄÎ‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.b	7-1
	dc.b	01,02,-1
b7chg02:	;‚µ‚á‚ª‚ñ‚ÅƒWƒƒƒ“ƒv‚·‚é‚¨‚â‚¶
	dc.b	15-1
	dc.b	03,04,04,00,00,00,-1
b7chg03:	;—§‚Á‚Ä“{‚Á‚Ä‚¢‚é‚¨‚â‚¶
	dc.b	01-1
	dc.b	05,09,-1
b7chg04:	;“¦‚°‚é‚¨‚â‚¶
	dc.b	07-1
	dc.b	$07,$04,$08,$04,-1
b7chg05:	;”ò‚Ñæ‚é‚¨‚â‚¶
	dc.b	16-1
	dc.b	04,03,03,-1
b7chg06:	;‚Ç‚Á‚Ð‚á[
	dc.b	127-1
	dc.b	06,-1
;------------------------------------------------------------------------------
boss7pat:
		dc.w	b7pat00-boss7pat	;—§‚¿ƒ{ƒXB
		dc.w	b7pat01-boss7pat	;—§‚¿Î‚¢ƒ{ƒX‡@
		dc.w	b7pat02-boss7pat	;—§‚¿Î‚¢ƒ{ƒX‡A
		dc.w	b7pat03-boss7pat	;‚µ‚á‚ª‚Ýƒ{ƒXB
		dc.w	b7pat04-boss7pat	;”ò‚Ñƒ{ƒXB
		dc.w	b7pat05-boss7pat	;—§‚¿‹Á‚«ƒ{ƒXB‡@
		dc.w	b7pat06-boss7pat	;‚Ç‚Á‚Ð‚á[@‚Æ‹Á‚­ƒ{ƒXB
		dc.w	b7pat07-boss7pat	;‘–‚è‡@
		dc.w	b7pat08-boss7pat	;‘–‚è‡A
		dc.w	b7pat09-boss7pat	;—§‚¿‹Á‚«ƒ{ƒXB‡A
		dc.w	b7pat10-boss7pat	;•—–hE”w‚à‚½‚ê
;
;	‚¢‚Á‚Æ‚­‚ªA‘S•”‚Ìƒpƒ^[ƒ“‚Í¶Œü‚«‚¾B
;

b7pat00:	;—§‚¿ƒ{ƒXB
	dc.b	03
	dc.b	$fc,$00,$00,$8f,$e8	;BB13
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01

b7pat01:	;—§‚¿Î‚¢ƒ{ƒX‡@
	dc.b	04
	dc.b	$e8,$0d,$00,$0e,$f0	;B03
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01
	dc.b	$fc,$00,$00,$8f,$e8	;BB13

b7pat02:	;—§‚¿Î‚¢ƒ{ƒX‡A
	dc.b	04
	dc.b	$e8+1,$0d,$00,$0e,$f0	;B03
	dc.b	$e8+1,$0e,$00,$00,$f0	;B01
	dc.b	$00+1,$0f,$00,$7f,$f0	;BB02
	dc.b	$fc+1,$00,$00,$8f,$e8	;BB13

b7pat03:	;‚µ‚á‚ª‚Ýƒ{ƒXB
	dc.b	04
	dc.b	$f4,$0f,$08,$20,$f0	;B05
	dc.b	$f5,$04,$08,$30,$10	;B06
	dc.b	$08,$09,$08,$4e,$f0	;B13
	dc.b	$ec,$0e,$00,$00,$f0	;B01

b7pat04:	;”ò‚Ñƒ{ƒXB
	dc.b	04
	dc.b	$f0,$0f,$08,$20,$f0	;B05
	dc.b	$f1,$04,$08,$30,$10	;B06
	dc.b	$08,$06,$08,$3e,$f8	;B10
	dc.b	$e8,$0e,$00,$00,$f0	;B01


b7pat05:	;—§‚¿‹Á‚«ƒ{ƒXB
	dc.b	04
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01

b7pat06:	;‚Ç‚Á‚Ð‚á[@‚Æ‹Á‚­ƒ{ƒXB
	dc.b	07
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$04,$09,$08,$34,$00	;B08
	dc.b	$04,$05,$08,$3a,-$18	;B09
	dc.b	$f0,$0f,$08,$20,$f0	;B05
	dc.b	$f1,$04,$08,$54,$10	;B14	
	dc.b	$f1,$04,$00,$54,-$20	;B14	

b7pat07:	;‘–‚è‡@
	dc.b	05
	dc.b	$f0+0,$0f,$08,$20,$f0	;B05
	dc.b	$f1+0,$04,$08,$30,$10	;B06
	dc.b	$04+0,$09,$08,$34,$00	;B08
	dc.b	$04+0,$05,$08,$3a,-$18	;B09
	dc.b	$e8+0,$0e,$00,$00,$f0	;B01

b7pat08:	;‘–‚è‡A
	dc.b	06
	dc.b	$f0-2,$0f,$08,$20,$f0	;B05
	dc.b	$f1-2,$04,$08,$30,$10	;B06
	dc.b	$0b-2,$05,$08,$44,$00	;B11
	dc.b	$05-2,$01,$08,$48,$f8	;B12(1)
	dc.b	$0d-2,$05,$08,$4a,$e8	;B12(2)
	dc.b	$e8-2,$0e,$00,$00,$f0	;B01

b7pat09:	;—§‚¿“{‚èƒ{ƒX‡A
	dc.b	08
	dc.b	$e8,$0d,$00,$16,$ec	;B04(1)
	dc.b	$e8,$01,$00,$1e,$0c	;B04(2)
	dc.b	$e8,$0e,$00,$00,$f0	;B01
	dc.b	$00,$0f,$00,$6f,$f0	;BB01
	dc.b	$e0,$0d,$3e,$f0,$f0	;”’ƒxƒ^
	dc.b	$f0,$0d,$3e,$f0,$f0	;
	dc.b	$00,$0d,$3e,$f0,$f0	;
	dc.b	$10,$0d,$3e,$f0,$f0	;

b7pat10	equ	$	; B15              ‚gƒTƒCƒY 056 ‚uƒTƒCƒY 016
	dc.b	$03			;•—–h
	dc.b	-$14,$0d,$00,$56,-$1c
	dc.b	-$0c,$08,$00,$5e,$04
	dc.b	-$14,$0d,$00,$61,-$04	;”w‚à‚½‚ê

;------------------------------------------------------------------------------
;
;	‚y‚n‚m‚d‚Ui‚r‚b‚q‚`‚o ‚a‚q‚`‚h‚mj—p@ƒuƒƒbƒNB
;
b6blk:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:				
		dc.w	b6blk_init-?jt	;0	ƒ}ƒXƒ^[
		dc.w	b6blk_wait-?jt	;1
		dc.w	b6blk_break-?jt	;2
		dc.w	b6blk_exit-?jt	;3

		dc.w	b6mini_wait-?jt	;4	ŒÂ•ÊB
		dc.w	b6mini_fall-?jt	;5	‚Î‚ç‚¯‚éB
;---------------------------------------
	b6blk_init:
		move.w	#$2080,xposi(a0)	
		move.w	#$05d0,yposi(a0)	
		move.b	#$100/2,sprhsize(a0)	
		move.b	#$020/2,sprvsize(a0)	
		move.b	#af_scra,actflg(a0)	;ƒXƒNƒ[ƒ‹‚Éæ‚éB
		bset.b	#af_screen,actflg(a0)
		moveq	#00,d4			;ƒuƒƒbƒN‚Ì”Ô†
		move.w	#$2010,d5		;¶’[B
		moveq	#08-1,d6		;ƒuƒƒbƒN‚Í‚WŒÂB
		lea	$30(a0),a2
	?loop:
		jsr	actwkchk
		bne.s	?no_work_left
		move.w	a1,(a2)+		;Žq‚ÌƒAƒhƒŒƒXB
		move.b	#b6blk_act,(a1)		;actno
		move.l	#b6blk_pat,patbase(a1)	;ƒXƒvƒ‰ƒCƒg•\Ž¦—pB
		move.w	#$4518,sproffset(a1)	;	V
		move.b	#af_scra,actflg(a1)	;ƒXƒNƒ[ƒ‹‚Éæ‚éB
		move.b	#$20/2,sprhsize(a1)	;‰¡‚Ì‘å‚«‚³B
		move.b	#$20/2,sprvsize(a1)	;c‚Ì‘å‚«‚³B
		move.b	#03,sprpri(a1)		;ƒXƒvƒ‰ƒCƒgƒvƒ‰ƒCƒIƒŠƒeƒBB

		move.w	d5,xposi(a1)		;‰¡ˆÊ’uB
		move.w	#$5c0+$10,yposi(a1)	;cˆÊ’uB

		addi.w	#$20,d5			;ŽŸ‚Ì“z‚Ì‚wƒ|ƒWƒVƒ‡ƒ“B
		move.b	#word*4,r_no0(a1)	;ƒAƒNƒVƒ‡ƒ“‚ð•Ï‚¦‚éB
		dbra	d6,?loop
	?no_work_left:
		addq.b	#word,r_no0(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
		rts
;-------------------------------
	b6blk_wait:
		cmpi.w	#"GO",userflag(a0)	
		bne.s	?reguler			
		clr.b	patno(a0)		;ƒuƒƒbƒN‚ÌƒCƒ“ƒfƒbƒNƒXB
		addq.b	#word,r_no0(a0)		
	?reguler:
;		bra.s	b6blk_common
;-------------------------------
	b6blk_common:
		moveq	#00,d0		;
		move.b	patno(a0),d0	; 0, 1, 2, 3, 4, 5, 6, 7
		neg.b	d0		;
		ext.w	d0		;
		addq.w	#08,d0		; 8, 7, 6, 5, 4, 3, 2, 1
		asl.w	#05-1,d0	;x16/2
		move.w	#$2100,d4	;
		sub.w	d0,d4		;xposi
		move.b	d0,sprhsize(a0)	;H size
		move.w	d4,xposi(a0)	;center X position.
		moveq	#22/2,d1	;
		add.w	d0,d1		;
		moveq	#$20/2,d2	;
		moveq	#$11,d3		;
;		add.b	sprvsize(a0),d3	;
;		move.w	xposi(a0),d4	;
		jmp	atariridesub	;ƒRƒŠƒWƒ‡ƒ“‚ðŽæ‚éB
;-------------------------------
	b6blk_break:
		subi.b	#$0e,pattim(a0)	;
		bcc.s	?exit		;
		moveq	#-1,d0		;
		move.b	patno(a0),d0	;0,1,2,3,4,5,6,7
		ext.w	d0		;$ffffxxxx
		add.w	d0,d0		;
		move.w	$30(a0,d0.w),d0	;
		move.l	d0,a1		;
		move.w	#"GO",userflag(a1)
		addq.b	#01,patno(a0)	;
		cmpi.b	#08,patno(a0)	;
		beq.s	?nextmode
	?exit:
		bra.s	b6blk_common	;
	?nextmode:
;-------------------------------
	b6blk_exit:
		bclr.b	#cd_rideon,cddat(a0)
		bclr.b	#cd_rideon,cddat+actwk00
		bra.w	erase_status

;-------------------------------
	b6mini_wait:	;4	ŒÂ•Ê‚ÌƒuƒƒbƒNB
		cmpi.w	#"GO",userflag(a0)	;ƒ{ƒX‚É‘€ì‚³‚ê‚½‚©H
		beq.s	break_work		;
	;?make_break:
		jmp	actionsub

;-------------------------------
	b6mini_fall:	;5	‚Î‚ç‚¯‚éB
		tst.b	actflg(a0)	;‰æ–ÊŠO‚Éo‚é‚Ü‚ÅA—Ž‰º‚ð‘±‚¯‚éB
		bpl.w	erase_status
		jsr	speedset	;
		jmp	actionsub	;
;-------------------------------
	break_work:
		lea	b6blkspdtbl(pc),a4	;
		lea	b6blk_offset(pc),a5	;
		moveq	#01,d4			;patno.
		moveq	#04-1,d1		;loop_counter
		moveq	#$0038,d2		;additional Y speed.
	;?make_original_status:
		addq.b	#word,r_no0(a0)		;ƒAƒNƒVƒ‡ƒ“‚ði‚ß‚éB
		move.b	#$10/2,sprhsize(a0)
		move.b	#$10/2,sprvsize(a0)
		lea	(a0),a1
		bra.b	?pass0
	?loop:
		jsr	actwkchk2
		bne.b	?no_work_left		;z=0:ok	z=1:no
	?pass0:
		lea	(a0),a2	;source
		lea	(a1),a3	;distination
		moveq	#04-1,d3	;copy original status.
	?lp:				;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		dbra	d3,?lp		;copy original status.

		move.w	(a4)+,yspeed(a1)	;
		move.w	(a5)+,d3		;offset position
		add.w	d3,xposi(a1)		;  against origin.
		move.w	(a5)+,d3		;
		add.w	d3,yposi(a1)		;
		move.b	d4,patno(a1)		;
		addq.w	#01,d4			;ƒpƒ^[ƒ“ƒiƒ“ƒo[‚ði‚ß‚é
		dbra	d1,?loop
	?no_work_left:
		move.w	#$cb,d0			*b9,d0
		jsr	soundset
		jmp	actionsub
;---------------------------------------
;	ƒoƒ‰‚¯‚éƒXƒs[ƒhB		

b6blkspdtbl:	; v0   v1   v2    v3
	dc.w	$080,$000,$120,$0c0
;---------------------------------------
;	ƒIƒŠƒWƒiƒ‹‚©‚ç‚ÌƒIƒtƒZƒbƒgB
b6blk_offset:	;  h    v    h    v    h    v    h    v
	dc.w	00-8,00-8,08+8,08-8,08-8,08+8,08+8,08+8

;------------------------------------------------------------------------------
;
;	ƒ}ƒbƒv@ƒe[ƒuƒ‹
;

b6blk_pat:
	dc.w	b6blk00-b6blk_pat	;Š®‘S
	dc.w	b6blk01-b6blk_pat	;¶ã
	dc.w	b6blk02-b6blk_pat	;‰Eã
	dc.w	b6blk03-b6blk_pat	;¶‰º
	dc.w	b6blk04-b6blk_pat	;‰E‰º
b6blk00:	;‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
	dc.b	$01
	dc.b	$f0,$0f,$00,$00,$f0
b6blk01:	;H 16	V 16	‰Eã
	dc.b	$02
	dc.b	$f8,$01,$00,$00,$f8
	dc.b	$f8,$01,$00,$04,$00
b6blk02:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$08,$f8
	dc.b	$f8,$01,$00,$0c,$00
b6blk03:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$02,$f8
	dc.b	$f8,$01,$00,$06,$00
b6blk04:	;H 16	V 16
	dc.b	$02
	dc.b	$f8,$01,$00,$0a,$f8
	dc.b	$f8,$01,$00,$0e,$00
