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
	dc.b	$f1+0,$04,$0000000000000000000066
S214FF56400000000000000000000000000000000056
S214FF56500000000000000000000000000000000046
S214FF56600000000000000000000000000000000036
S214FF56700000000000000000000000000000000026
S214FF56800000000000000000000000000000000016
S214FF56900000000000000000000000000000000006
S214FF56A0000000FF000000000000000000000000F7
S214FF56B000000000000000000000000000000000E6
S214FF56C000000000000000000000000000000000D6
S214FF56D000000000000000000000000000000000C6
S214FF56E000000000000000000000000000000000B6
S214FF56F000000000000000000000000000000000A6
S214FF57000000000000000000000000000000000095
S214FF57100000000000000000000000000000000085
S214FF57200000000000000000000000000000000075
S214FF57300000000000000000000000000000000065
S214FF57400000000000000000000000000000000055
S214FF57500000000000000000000000000000000045
S214FF57600000000000000000000000000000000035
S214FF57700000000000000000000000000000000025
S214FF57800000000000000000000000000000000015
S214FF57900000000000000000000000000000000005
S214FF57A000000000000000000000000000000000F5
S214FF57B000000000000000000000000000000000E5
S214FF57C000000000000000000000000000000000D5
S214FF57D000000000000000000000000000000000C5
S214FF57E000000000000000000000000000000000B5
S214FF57F000000000000000000000000000000000A5
S214FF58000000000000000000000000000000000094
S214FF58100000000000000000000000000000000084
S214FF58200000000000000000000000000000000074
S214FF58300000000000000000000000000000000064
S214FF58400000000000000000000000000000000054
S214FF58500000000000000000000000000000000044
S214FF58600000000000000000000000000000000034
S214FF58700000000000000000000000000000000024
S214FF58800000000000000000000000000000000014
S214FF58900000000000000000000000000000000004
S214FF58A0000000FF000000000000000000000000F5
S214FF58B000000000000000000000000000000000E4
S214FF58C000000000000000000000000000000000D4
S214FF58D000000000000000000000000000000000C4
S214FF58E000000000000000000000000000000000B4
S214FF58F000000000000000000000000000000000A4
S214FF59000000000000000000000000000000000093
S214FF59100000000000000000000000000000000083
S214FF59200000000000000000000000000000000073
S214FF59300000000000000000000000000000000063
S214FF59400000000000000000000000000000000053
S214FF59500000000000000000000000000000000043
S214FF59600000000000000000000000000000000033
S214FF59700000000000000000000000000000000023
S214FF59800000000000000000000000000000000013
S214FF59900000000000000000000000000000000003
S214FF59A000000000000000000000000000000000F3
S214FF59B000000000000000000000000000000000E3
S214FF59C000000000000000000000000000000000D3
S214FF59D000000000000000000000000000000000C3
S214FF59E000000000000000000000000000000000B3
S214FF59F000000000000000000000000000000000A3
S214FF5A000000000000000000000000000000000092
S214FF5A100000000000000000000000000000000082
S214FF5A200000000000000000000000000000000072
S214FF5A300000000000000000000000000000000062
S214FF5A400000000000000000000000000000000052
S214FF5A500000000000000000000000000000000042
S214FF5A600000000000000000000000000000000032
S214FF5A700000000000000000000000000000000022
S214FF5A800000000000000000000000000000000012
S214FF5A900000000000000000000000000000000002
S214FF5AA0000000FF000000000000000000000000F3
S214FF5AB000000000000000000000000000000000E2
S214FF5AC000000000000000000000000000000000D2
S214FF5AD000000000000000000000000000000000C2
S214FF5AE000000000000000000000000000000000B2
S214FF5AF000000000000000000000000000000000A2
S214FF5B000000000000000000000000000000000091
S214FF5B100000000000000000000000000000000081
S214FF5B200000000000000000000000000000000071
S214FF5B300000000000000000000000000000000061
S214FF5B400000000000000000000000000000000051
S214FF5B500000000000000000000000000000000041
S214FF5B600000000000000000000000000000000031
S214FF5B700000000000000000000000000000000021
S214FF5B800000000000000000000000000000000011
S214FF5B900000000000000000000000000000000001
S214FF5BA000000000000000000000000000000000F1
S214FF5BB000000000000000000000000000000000E1
S214FF5BC000000000000000onal Y speed.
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