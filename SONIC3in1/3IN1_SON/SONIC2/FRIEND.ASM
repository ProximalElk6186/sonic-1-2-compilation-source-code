;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	usagi,tensuu
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	xref	actwkchk,emycol_d,soundset,random,frameoutchk,dualmodesub
*** yama ************************************************************************
	xdef	f_flickypat
*********************************************************************************

friend_no	equ	$30	;2
xspeed_m	equ	$32	;2
yspeed_m	equ	$34	;2
runaway_tm	equ	$36	;2	see masin?asm
friendflag	equ	$38	;2

emytensuu	equ	$3e

f_usagi_no	equ	00
f_niwatori_no	equ	01
f_pengin_no	equ	02
f_azarashi_no	equ	03
f_buta_no	equ	04
f_flicky_no	equ	05
f_risu_no	equ	06
f_washi_no	equ	07
f_nezumi_no	equ	08
f_saru_no	equ	09
f_kame_no	equ	10
f_kuma_no	equ	11

dcwwl	macro	dcwwl1,dcwwl2,dcwwl3
	dc.w	(dcwwl1),(dcwwl2)
	dc.l	(dcwwl3)
	endm

;------------------------------------------------------------------------------
usagi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	usagi_move_tbl(pc,d0.w),d1
	jmp	usagi_move_tbl(pc,d1.w)
usagi_move_tbl:				;     word*..
	dc.w	usagiinit-usagi_move_tbl	;00:inittial
	dc.w	usagimove-usagi_move_tbl	;01:fall down
	dc.w	usagimove2-usagi_move_tbl	;02:usagi
	dc.w	usagimove3-usagi_move_tbl	;03:niwatori
	dc.w	usagimove4-usagi_move_tbl	;04:pengin
	dc.w	usagimove5-usagi_move_tbl	;05:azarasi
	dc.w	usagimove6-usagi_move_tbl	;06:buta
	dc.w	usagimove7-usagi_move_tbl	;07:flicky
	dc.w	usagimove8-usagi_move_tbl	;08:risu
	dc.w	usagimove9-usagi_move_tbl	;09:washi
	dc.w	usagimove10-usagi_move_tbl	;10:nezumi
	dc.w	usagimove11-usagi_move_tbl	;11:saru
	dc.w	usagimove12-usagi_move_tbl	;12:kame
	dc.w	usagimove13-usagi_move_tbl	;13:kuma
	dc.w	usagistay-usagi_move_tbl	;14:

	dc.w	endfleky_00-usagi_move_tbl	;$0f+00
	dc.w	endfleky_01-usagi_move_tbl	;$0f+01
	dc.w	endfleky_02-usagi_move_tbl	;$0f+02
	dc.w	endusagi_00-usagi_move_tbl	;$0f+03
	dc.w	endusagi_01-usagi_move_tbl	;$0f+04
	dc.w	endpenguin_00-usagi_move_tbl	;$0f+05
	dc.w	endpenguin_01-usagi_move_tbl	;$0f+06
	dc.w	endpig-usagi_move_tbl		;$0f+07
	dc.w	endazarashi-usagi_move_tbl	;$0f+08
	dc.w	endifhiken-usagi_move_tbl	;$0f+09
	dc.w	endrisu-usagi_move_tbl		;$0f+10

zonefriend:		;zone friend table
	dc.b	f_risu_no,f_flicky_no		;zone00
	dc.b	f_risu_no,f_flicky_no		;zone00
	dc.b	f_risu_no,f_flicky_no		;zone00
	dc.b	f_risu_no,f_flicky_no		;zone00
	dc.b	f_saru_no,f_washi_no		;zone04
	dc.b	f_saru_no,f_washi_no		;zone04
	dc.b	f_saru_no,f_washi_no		;zone04
	dc.b	f_saru_no,f_washi_no		;zone07
	dc.b	f_nezumi_no,f_azarashi_no	;zone08
	dc.b	f_nezumi_no,f_azarashi_no	;zone08
	dc.b	f_pengin_no,f_azarashi_no	;zone0a
	dc.b	f_nezumi_no,f_niwatori_no	;zone0b
	dc.b	f_kuma_no,f_flicky_no		;zone0c
	dc.b	f_usagi_no,f_washi_no		;zone0d
	dc.b	f_buta_no,f_niwatori_no		;zone0e
	dc.b	f_pengin_no,f_flicky_no		;zone0f
	dc.b	f_kame_no,f_niwatori_no		;zone10

friendtbl:
	dcwwl	-$200,-$400,f_usagipat		;00: usagi
	dcwwl	-$200,-$300,f_niwatoripat	;01: niwatori
	dcwwl	-$180,-$300,f_penginpat		;02: pengin   -$200
	dcwwl	-$140,-$180,f_azarashipat	;03: azarasi
	dcwwl	-$1c0,-$300,f_butapat		;04: buta
	dcwwl	-$300,-$400,f_flickypat		;05: flicky
	dcwwl	-$280,-$380,f_risupat		;06: risu
	dcwwl	-$280,-$300,f_washipat		;07: washi
	dcwwl	-$200,-$380,f_nezumipat		;08: nezumi
	dcwwl	-$2c0,-$300,f_sarupat		;09: saru
	dcwwl	-$140,-$200,f_kamepat		;10: kame
	dcwwl	-$200,-$300,f_kumapat		;11: kuma
							     
endspdtbl:	;ending speed table
;		xsp   ysp   map
	dc.w	-$440,-$400	; 0: flicky
	dc.w	-$440,-$400	; 1: flicky
	dc.w	-$440,-$400	; 2: flicky
	dc.w	-$300,-$400	; 3: usagi
	dc.w	-$300,-$400	; 4: usagi
	dc.w	-$180,-$300	; 5: pengin   -$200
	dc.w	-$180,-$300	; 6: pengin   -$200
	dc.w	-$140,-$180	; 7: azarasi
	dc.w	-$1c0,-$300	; 8: fbuta
	dc.w	-$200,-$300	; 9: niwatori
	dc.w	-$280,-$380	;10: risu

endmap:	;ending map table
	dc.l	f_flickypat	; 0: flicky
	dc.l	f_flickypat	; 1: flicky
	dc.l	f_flickypat	; 2: flicky
	dc.l	f_usagipat	; 3: usagi
	dc.l	f_usagipat	; 4: usagi
	dc.l	f_penginpat	; 5: pengin
	dc.l	f_penginpat	; 6: pengin
	dc.l	f_azarashipat	; 7: azarasi
	dc.l	f_butapat	; 8: fbuta
	dc.l	f_niwatoripat	; 9: niwatori
	dc.l	f_risupat	;10: risu

endifg_tbl:	;@@@	endcg_tbl:
	dc.w	$05a5	;$0e fliccg	0
	dc.w	$05a5	;$0e fliccg	1
	dc.w	$05a5	;$0e fliccg	2
	dc.w	$0553	;$12 usagicg	3
	dc.w	$0553	;$12 usagicg	4
	dc.w	$0573	;$12 pengcg	5
	dc.w	$0573	;$12 pengcg	6
	dc.w	$0585	;$0e azarcg	7
	dc.w	$0593	;$12 fbutacg	8
	dc.w	$0565	;$0e niwacg	9
	dc.w	$05b3	;$12 risucg	10

usagiinit:
	tst.b	userflag(a0)	;エンディング用。
	beq	?reguler	;
;?endinit:
		moveq	#00,d0
		move.b	userflag(a0),d0	;10 to 20
		add.w	d0,d0		;*2
		move.b	d0,r_no0(a0)	;種類を設定。
		subi.w	#10*2,d0
		move.w	endifg_tbl(pc,d0.w),sproffset(a0)
		add.w	d0,d0		;*2
		move.l	endmap(pc,d0.w),patbase(a0)
		lea	endspdtbl(pc),a1
		move.w	(a1,d0.w),xspeed_m(a0)		;
		move.w	(a1,d0.w),xspeed(a0)		;スピードを
		move.w	2(a1,d0.w),yspeed_m(a0)	;設定。
		move.w	2(a1,d0.w),yspeed(a0)	;
	bsr.w	dualmodesub
		
		move.b	#12,sprvs(a0)		;全ての動物に共通な
		move.b	#af_scra,actflg(a0)	;ステータスをセット。
		bset.b	#af_lrrev,actflg(a0)	;
		move.b	#6,sprpri(a0)		;
		move.b	#$10/2,sprhsize(a0)	;
		move.b	#8-1,pattim(a0)		;
		bra.w	actionsub
		
		
?reguler:
	addq.b	#word,r_no0(a0)
	jsr	random	;@@@	bsr.w	random
	move.w	#$0580,sproffset(a0)
	andi.w	#1,d0
	beq.b	?jump
	move.w	#$0594,sproffset(a0)
?jump:
	moveq	#0,d1
	move.b	stageno,d1
	add.w	d1,d1
	add.w	d0,d1
	lea	zonefriend(pc),a1
	move.b	(a1,d1.w),d0
	move.b	d0,friend_no(a0)
	lsl.w	#3,d0
	lea	friendtbl(pc),a1
	adda.w	d0,a1
	move.w	(a1)+,xspeed_m(a0)
	move.w	(a1)+,yspeed_m(a0)
	move.l	(a1)+,patbase(a0)
	bsr.w	dualmodesub

	move.b	#12,sprvs(a0)
	move.b	#af_scra,actflg(a0)
	bset.b	#af_lrrev,actflg(a0)
	move.b	#6,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#8-1,pattim(a0)
	move.b	#2,patno(a0)
	move.w	#-$400,yspeed(a0)
	tst.b	friendflag(a0)
	bne.b	?machine
	bsr.w	actwkchk
	bne.b	?worknai
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	emytensuu(a0),d0
	lsr.w	#1,d0
	move.b	d0,patno(a1)
?worknai:
	bra.w	actionsub

?machine:
	move.b	#word*14,r_no0(a0)
	clr.w	xspeed(a0)
	bra.w	actionsub

usagimove:
	tst.b	actflg(a0)
	bpl.w	frameout
	bsr.w	speedset
	tst.w	yspeed(a0)
	bmi.b	usagimove_e
	jsr	emycol_d
	tst.w	d1
	bpl.b	usagimove_e
	add.w	d1,yposi(a0)
usagisub:
	move.w	xspeed_m(a0),xspeed(a0)
	move.w	yspeed_m(a0),yspeed(a0)
	move.b	#1,patno(a0)
	move.b	friend_no(a0),d0
	add.b	d0,d0
	addq.b	#word*2,d0
	move.b	d0,r_no0(a0)
	tst.b	friendflag(a0)
	beq.b	?end
	btst.b	#4,systemtimer+3
	beq.b	?end
	neg.w	xspeed(a0)
	bchg.b	#af_lrrev,actflg(a0)
?end:
usagimove_e:
	bra.w	actionsub

usagimove2:	;usagi
usagimove4:	;pengin
usagimove5:	;azarashi
usagimove6:	;buta
usagimove8:	;risu
usagimove10:	;nezumi
usagimove11:	;saru
usagimove12:	;kame
usagimove13:	;kuma
	bsr.w	speedset	
	move.b	#1,patno(a0)	;jump up pattern
	tst.w	yspeed(a0)
	bmi.b	?jump
	move.b	#0,patno(a0)	;jump doen pattern
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed_m(a0),yspeed(a0)
?jump:
	tst.b	userflag(a0)
	bne.s	ending_fout_chk
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

usagimove3:	;niwatori
usagimove7:	;flicky
usagimove9:	;washi
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	tst.w	yspeed(a0)
	bmi.b	?jump
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed_m(a0),yspeed(a0)
	tst.b	userflag(a0)
	beq.s	?jump
	cmpi.b	#10,userflag(a0)
	beq.s	?jump
	neg.w	xspeed(a0)
	bchg.b	#af_lrrev,actflg(a0)
?jump:
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#2-1,pattim(a0)
	addq.b	#1,patno(a0)
	andi.b	#1,patno(a0)
?jump2:
	tst.b	userflag(a0)
	bne.s	ending_fout_chk
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

;	ending only frame out check

ending_fout_chk:
		move.w	xposi(a0),d0
		sub.w	xposi+actwk00,d0
		bcs.s	?exit
		subi.w	#08*48,d0
		bpl.s	?exit
		tst.b	actflg(a0)
		bpl.w	frameout
	?exit:
		bra.w	actionsub

usagistay:	;run away from masin
		tst.b	actflg(a0)
		bpl.w	frameout
		subq.w	#01,runaway_tm(a0)
		bne.w	?exit
	?fall:
		move.b	#word*1,r_no0(a0)
		move.b	#01,sprpri(a0)
	?exit:
		bra.w	actionsub

;---------------------------------------
endfleky_00:	;$0a+00	通常のフリッキー
;		clr.b	userflag(a0)	;こいつは、本当に普通のフリッキー。
;---------------------------------------
endfleky_01:	;$0a+01	行ったり来たりのフリッキー
		bsr	where_is_sonic
		bcc.s	?wait
		move.w	xspeed_m(a0),xspeed(a0)
		move.w	yspeed_m(a0),yspeed(a0)
		move.b	#word*7,r_no0(a0)
		bra	usagimove7		;フリッキー
	?wait:
		bra.w	ending_fout_chk
;---------------------------------------
endfleky_02:	;$0a+02	垂直ジャンプ。フリッキー
		bsr	where_is_sonic
		bpl.s	?jump2
		clr.w	xspeed(a0)
		clr.w	xspeed_m(a0)
		bsr.w	speedset2		;自由落下をしない。
		addi.w	#$0018,yspeed(a0)	;ゆっくり自由落下をさせる。
		bsr	vjump_common
		bsr	look_sonic
		subq.b	#1,pattim(a0)	;羽をパタパタ・パターンチェンジ。
		bpl.b	?jump2		
		move.b	#2-1,pattim(a0)	
		addq.b	#1,patno(a0)	
		andi.b	#1,patno(a0)	
	?jump2:
		bra.w	ending_fout_chk
;---------------------------------------
endusagi_00:	;$0a+03	２回ジャンプのウサギ
		bsr	where_is_sonic
		bpl.s	xjump
		move.w	xspeed_m(a0),xspeed(a0)
		move.w	yspeed_m(a0),yspeed(a0)
		move.b	#word*2,r_no0(a0)
		bra	usagimove2

endrisu:	;$0a+10	２回ジャンプのリス
		bsr.w	speedset	
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		not.b	userflag+1(a0)
		bne.s	?pass
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
	?pass:
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
	xjump:
		bra.w	ending_fout_chk
;---------------------------------------
endusagi_01:	;$0a+04	垂直ジャンプのウサギ
endpenguin_01:	;$0a+06	垂直ジャンプのペンギン
endazarashi:	;$0a+08	垂直ジャンプのアザラシ
		bsr	where_is_sonic
		bpl.s	?jump
		clr.w	xspeed(a0)
		clr.w	xspeed_m(a0)
		bsr.w	speedset	
		bsr	vjump_common
		bsr	look_sonic
	?jump:
		bra.w	ending_fout_chk
;---------------------------------------
endpenguin_00:	;$0a+05	行ったり来たりのペンギン
endpig:		;$0a+07	行ったり来たりのブタ
		bsr	where_is_sonic
		bpl.s	?jump
		bsr.w	speedset	
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
		bra.w	ending_fout_chk
;---------------------------------------
	endifhiken:	;$0a+09	２回ジャンプのニワトリ
		bsr	where_is_sonic
		bpl.s	?jump2
		bsr.w	speedset2		;自由落下をしない。
		addi.w	#$0018,yspeed(a0)	;ゆっくり自由落下をさせる。
		tst.w	yspeed(a0)
		bmi.b	?jump

		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		not.b	userflag+1(a0)
		bne.s	?pass
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
	?pass:
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
		subq.b	#1,pattim(a0)	;羽をパタパタ・パターンチェンジ。
		bpl.b	?jump2		
		move.b	#2-1,pattim(a0)	
		addq.b	#1,patno(a0)	
		andi.b	#1,patno(a0)	
	?jump2:
		bra.w	ending_fout_chk
;------------------------------------------------------------------------------
;
;	垂直ジャンプの共通部分。
;

vjump_common:
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)
	?jump:
		rts
;------------------------------------------------------------------------------
;
;	ソニック・ザ・ヘッジホッグを見つめる。
;

look_sonic:
		bset.b	#af_lrrev,actflg(a0)	;反対を向く。
		move.w	xposi(a0),d0
		sub.w	xposi+actwk00,d0
		bcc.s	?ok
		bclr.b	#af_lrrev,actflg(a0)	;反対を向く。
	?ok:
		rts
;------------------------------------------------------------------------------
;
;	ソニック・ザ・ヘッジホッグの位置から移動開始を判断。
;
;	Carry Set	Go
;	Carry Clear	Wait
	where_is_sonic:
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		subi.w	#08*23,d0
		rts
;------------------------------------------------------------------------------
tensuu:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tensuu_move_tbl(pc,d0.w),d1
	jmp	tensuu_move_tbl(pc,d1.w)
tensuu_move_tbl:
	dc.w	tensuuinit-tensuu_move_tbl
	dc.w	tensuumove-tensuu_move_tbl
tensuuinit:
	addq.b	#word,r_no0(a0)
	move.l	#tensuupat,patbase(a0)
	move.w	#$84ac,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#-$300,yspeed(a0)
tensuumove:
	tst.w	yspeed(a0)
	bpl.w	frameout
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bra.w	actionsub
;------------------------------------------------------------------------------
f_flickypat:
f_niwatoripat:
f_washipat:
	dc.w	f_flicky01-f_flickypat
	dc.w	f_flicky02-f_flickypat
	dc.w	f_flicky00-f_flickypat
f_flicky00:
; 1                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$ec,$07,$0000,$f8

f_flicky01:
; 2                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0008,$f8

f_flicky02:
; 3                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000c,$f8

f_risupat:
f_nezumipat:
f_sarupat:
f_kamepat:
f_kumapat:
	dc.w	f_risu01-f_risupat
	dc.w	f_risu02-f_risupat
	dc.w	f_risu00-f_risupat
f_risu00:
; 1                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$ec,$07,$0000,$f8

f_risu01:
; 2                Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0008,$f4

f_risu02:
; 3                Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$000e,$f4

f_butapat:
	dc.w	f_buta01-f_butapat
	dc.w	f_buta02-f_butapat
	dc.w	f_buta00-f_butapat
f_buta00:
; 1                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0000,$f8

f_buta01:
; 2                Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0006,$f4

f_buta02:
; 3                Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$000c,$f4

f_azarashipat:
	dc.w	f_azarashi01-f_azarashipat
	dc.w	f_azarashi02-f_azarashipat
	dc.w	f_azarashi00-f_azarashipat
f_azarashi00:
; 1                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0000,$f8

f_azarashi01:
; 2                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006,$f8

f_azarashi02:
; 3                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000a,$f8

f_penginpat:
f_usagipat:
	dc.w	f_pengin01-f_penginpat
	dc.w	f_pengin02-f_penginpat
	dc.w	f_pengin00-f_penginpat
f_pengin00:
; 1                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0000,$f8

f_pengin01:
; 2                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0006,$f8

f_pengin02:
; 3                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$000c,$f8

;------------------------------------------------------------------------------
tensuupat:
	dc.w	tensuusp0-tensuupat
	dc.w	tensuusp1-tensuupat
	dc.w	tensuusp2-tensuupat
	dc.w	tensuusp3-tensuupat
	dc.w	tensuusp4-tensuupat
	dc.w	tensuusp5-tensuupat
	dc.w	tensuusp6-tensuupat

tensuusp0:
; 100              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0002,$f8

tensuusp1:
; 200              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006,$f8

tensuusp2:
; 500              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000a,$f8

tensuusp3:
; 10              Hsize 008 Vsize 016
	dc.b	$00,$02

	spno	$f8,$01,$0000,$f8
; 00               Hsize 016 Vsize 016
	spno	$f8,$05,$000e,$00

tensuusp4:
; 10               Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0000,$fc

tensuusp5:
; 100              Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0002,$f0
; 00               Hsize 016 Vsize 016
	spno	$f8,$05,$000e,$00

tensuusp6:
; 500              Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$000a,$f0
; 00               Hsize 016 Vsize 016
	spno	$f8,$05,$000e,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
