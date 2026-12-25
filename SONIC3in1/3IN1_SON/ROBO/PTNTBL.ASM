;===========================================
;	ÉpÉ^Å[ÉìÉlÅ[ÉÄê›íËÇÃÉeÅ[ÉuÉã
;===========================================
	include	.\INC\fix1_sym.inc	
	public	tbl_vdpcom,	title_back
	
ptn_a	equ	$c000
ptn_b	equ	$e000
ptn_w	equ	$f000
	
full	equ	0*4		; ìhÇËÇ¬Ç‘Çµ
byte	equ	1*4		; byte ì]ëó
word	equ	2*4		; word ì]ëó
multi	equ	3*4		; èdÇÀÇ†ÇÌÇπ
color	equ	4*4		; color tbl ì]ëó
word2	equ	5*4		; word ì]ëó

off:	set	$0000
pri:	set	$8000
cp0:	set	$0000
cp1:	set	$2000
cp2:	set	$4000
cp3:	set	$6000
nn:	set	$0000
vf:	set	$1000
hf:	set	$0800

col	macro	_0,	_1,	_2,	_3,	_4,	_5,	_6,	_7
	dc.b	_3*64+_2*16+_1*4+_0
	dc.b	_7*64+_6*16+_5*4+_4
	endm
	
;----------------------------------------
;	ÇuÇcÇoÉRÉ}ÉìÉhÇÃÉeÅ[ÉuÉã
;----------------------------------------
tbl_vdpcom:
	dc.l	field0,	field1,	field2,	fl00,	fl01,	fl02,	over,	select
	dc.l	lanking,	ending0,	ending1,	ending2
	
	;dc.l	op_b0,	op_b1,	op_b2,	op_b3
	;dc.l	op_p0,	op_p1,	op_p2,	op_p3
;(12..)
	dc.l	mode0,	mode1,	mode2,	mode3
;(16..)
	dc.l	mode4,	mode5,	docont,	over_kabe
;(20..)
	dc.l	password,	0,	fl01,	fl010

;(24..)
	;dc.l	op_a0,	op_a1,	op_a2,	op_a3,	op_a4,	op_a5
	dc.l	0,	0,	0,	0,	0,	0
;(30..)
	dc.l	monster,	menu
;(32..)
	dc.l	title,	half,	half0
;(35)
	dc.l	sega
;(36..)
	;dc.l	op_eye0,	op_eye1,	op_eye2
	;dc.l	op_mouth0,	op_mouth1,	op_mouth2
	dc.l	cast0,	staff0,	0,	0,	0,	0
;(42..)
	dc.l	explain,	explain_init
;(44..)
	dc.l	field3,	field4,	field5,	field6		; for cast demo
	dc.l	field7
	dc.l	field2
;------------------------------------------
staff0:
	dc.w	1
	dc.l	?v0
?v0
	dc.w	word2
	dc.b	40,11
	dc.w	ptn_a+(36*64+00)*2
	dc.l	fix7_bmap_star
	dc.w	off+cp1+$000
;----------------------------------------
cast0:
	dc.w	2
	dc.l	?v0,?v1

?v0:
	dc.w	byte
	dc.b	10,	07
	dc.w	ptn_a+(45*64+04)*2
	dc.l	cast_fd0
	dc.w	pri+cp0+nn+nn+$100
?v1:
	dc.w	byte
	dc.b	18,	03
	dc.w	ptn_a+(46*64+17)*2
	dc.l	cast_fd1
	dc.w	pri+cp0+nn+nn+$100

cast_fd0:
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$0e,$0f
 dc.b	$00,$00,$00,$00,$00,$00,$00,$18,$19,$1a
 dc.b	$00,$00,$00,$00,$00,$00,$00,$25,$26,$27
 dc.b	$00,$00,$00,$00,$00,$00,$00,$33,$34,$27
 dc.b	$00,$00,$00,$00,$00,$00,$43,$44,$45,$27
 dc.b	$00,$00,$00,$00,$00,$55,$56,$57,$58,$59
 dc.b	$00,$00,$00,$00,$00,$6c,$6d,$6e,$6f,$70

cast_fd1:
 dc.b	$1e,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$1f,$20,$21		         
 dc.b	$2a,$2b,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$2c,$2d,$2e,$2f		         
 dc.b	$38,$39,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3a,$3b,$3c,$3d,$17
	
;--------------------------
;	ÉÇÅ[ÉhëIë
;--------------------------
chrtop:		set	$0190
hpos:		set	09
hpos1:		set	08
vpos:		set	10


;----------------------------------------------

mode0
	dc.w	4
	dc.l	?v0,	?v1,	?v2,	?v3
?v0:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(09*128+hpos)*2
	dc.l	mode00
	dc.w	pri+cp3+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(12*128+09)*2
	dc.l	mode01
	dc.w	pri+cp0+nn+nn+chrtop
?v2:
	dc.w	word2
	dc.b	25,	3
	dc.w	ptn_a+(15*128+hpos1)*2
	dc.l	mode02
	dc.w	pri+cp0+nn+nn+chrtop
?v3:
	dc.w	word2
	dc.b	14,	3
	dc.w	ptn_a+(18*128+hpos1)*2
	dc.l	mode03
	dc.w	pri+cp0+nn+nn+chrtop
mode1:
	dc.w	4
	dc.l	?v0,	?v1,	?v2,	?v3
?v0:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(09*128+hpos)*2
	dc.l	mode00
	dc.w	pri+cp0+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(12*128+hpos)*2
	dc.l	mode01
	dc.w	pri+cp3+nn+nn+chrtop
?v2:
	dc.w	word2
	dc.b	25,	3
	dc.w	ptn_a+(15*128+hpos1)*2
	dc.l	mode02
	dc.w	pri+cp0+nn+nn+chrtop
?v3:
	dc.w	word2
	dc.b	14,	3
	dc.w	ptn_a+(18*128+hpos1)*2
	dc.l	mode03
	dc.w	pri+cp0+nn+nn+chrtop
mode2:
	dc.w	4
	dc.l	?v0,	?v1,	?v2,	?v3
?v0:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(09*128+hpos)*2
	dc.l	mode00
	dc.w	pri+cp0+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(12*128+hpos)*2
	dc.l	mode01
	dc.w	pri+cp0+nn+nn+chrtop
?v2:
	dc.w	word2
	dc.b	25,	3
	dc.w	ptn_a+(15*128+hpos1)*2
	dc.l	mode02
	dc.w	pri+cp3+nn+nn+chrtop
?v3:
	dc.w	word2
	dc.b	14,	3
	dc.w	ptn_a+(18*128+hpos1)*2
	dc.l	mode03
	dc.w	pri+cp0+nn+nn+chrtop
mode3:
	dc.w	4
	dc.l	?v0,	?v1,	?v2,	?v3
?v0:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(09*128+hpos)*2
	dc.l	mode00
	dc.w	pri+cp0+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	24,	3
	dc.w	ptn_a+(12*128+hpos)*2
	dc.l	mode01
	dc.w	pri+cp0+nn+nn+chrtop
?v2:
	dc.w	word2
	dc.b	25,	3
	dc.w	ptn_a+(15*128+hpos1)*2
	dc.l	mode02
	dc.w	pri+cp0+nn+nn+chrtop
?v3:
	dc.w	word2
	dc.b	14,	3
	dc.w	ptn_a+(18*128+hpos1)*2
	dc.l	mode03
	dc.w	pri+cp3+nn+nn+chrtop

;---------------------------------
;	select 'START'
mode4:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	word2
	dc.b	10,	3
	dc.w	ptn_a+(10*128+54)*2
	dc.l	mode04
	dc.w	pri+cp3+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	16,	3
	dc.w	ptn_a+(13*128+53)*2
	dc.l	mode05
	dc.w	pri+cp0+nn+nn+chrtop

;-----------------------------------
;	select 'CONTINUE'
mode5:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	word2
	dc.b	10,	3
	dc.w	ptn_a+(10*128+54)*2
	dc.l	mode04
	dc.w	pri+cp0+nn+nn+chrtop
?v1:
	dc.w	word2
	dc.b	16,	3
	dc.w	ptn_a+(13*128+53)*2
	dc.l	mode05
	dc.w	pri+cp3+nn+nn+chrtop



;------------------------------------
docont:
	dc.w	1
	dc.l	?v0

?v0
	dc.w	word2
	dc.b	43,	02
	dc.w	ptn_b+(24*64+00)*2
	dc.l	do_you_con
	dc.w	pri+cp3+$2a0
null:	set	$0000
do_you_con:
	dc.w	$02A6,$02A7,$02A8,$0AA8,$0000,$02A9,$02AA,$02A8
	dc.w	$0AA8,$02AB,$02AB,$0000,$02AC,$0AAC,$02AD,$0AAD
	dc.w	$02AE,$02AF,$02B0,$02B1,$0000,$02B0,$02B1,$02A8
	dc.w	$0AA8,$0000,$02A8,$02B2,$02A8,$0AA8,$02AE,$02AF
	dc.w	$02B0,$02B1,$02B3,$02AE,$02AF,$02AB,$02AB,$02B4
	dc.w	$02B5,$02B6,$02B7
	dc.w	$12A6,$12A7,$12A8,$1AA8,$0000,$02B8,$02B9,$12A8
	dc.w	$1AA8,$02BA,$0ABA,$0000,$02BB,$0ABB,$02BC,$0ABC
	dc.w	$02BD,$02BE,$02B8,$02B9,$0000,$02B8,$02B9,$12A8
	dc.w	$1AA8,$0000,$12A8,$12B2,$12A8,$1AA8,$02BD,$02BE
	dc.w	$02B8,$02B9,$12B3,$02BD,$02BE,$02BA,$0ABA,$12B4
	dc.w	$12B5,$02BF,$02C0

over_kabe:
	dc.w	1
	dc.l	?v0
?v0
	dc.w	full
	dc.b	64,	15
	dc.w	ptn_b
	dc.w	off+cp1+$2a0+$14c
	
	
;----------------------
;	ÉÅÉjÉÖÅ[
;----------------------
menu:
	dc.w	17
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6,	?v7
	dc.l	?v8,	?v9,	?v10,	?v11,	?v12,	?v13,	?v14,	?v15
	dc.l	?v16
;	dc.w	19
;	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6,	?v7
;	dc.l	?v8,	?v9,	?v10,	?v11,	?v12,	?v13,	?v14,	?v15
;	dc.l	?v16,	?v17,	?v18
?v0:
	dc.w	full
	dc.b	80,	28
	dc.w	ptn_a+256*0+2*0
	dc.w	10000000b*$100
?v1:					; îwåiÇaÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+256*14
	dc.l	field00
	dc.w	00000001b*$100
?v2:					; îwåiÇaÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+256*14+64
	dc.l	field01
	dc.w	00000001b*$100
	
;------------------------------------------------ ãÛ ;
?v3:					; ãÛèâä˙âª
	dc.w	full
	dc.b	128,	14
	dc.w	ptn_b+128*0+0
	dc.w	00000010b*$100+149
?v4:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*0+2*2
	dc.l	croud0
	dc.w	00000010b*$100
?v5:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*4+2*28
	dc.l	croud1
	dc.w	00000010b*$100
?v6:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*9+2*26
	dc.l	croud0
	dc.w	00000010b*$100
?v7:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*9+2*2
	dc.l	croud1
	dc.w	00000010b*$100
?v8:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*3+2*41
	dc.l	croud0
	dc.w	00000010b*$100
?v9:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*9+2*68
	dc.l	croud1
	dc.w	00000010b*$100
?v10:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*9+2*56
	dc.l	croud0
	dc.w	00000010b*$100
?v11:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*5+2*52
	dc.l	croud1
	dc.w	00000010b*$100
	
?v12:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*2+2*82
	dc.l	croud0
	dc.w	00000010b*$100
?v13:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*10+2*100
	dc.l	croud1
	dc.w	00000010b*$100
?v14:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+256*8+2*86
	dc.l	croud0
	dc.w	00000010b*$100
?v15:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+256*4+2*94
	dc.l	croud1
	dc.w	00000010b*$100
	
;------------------------------------------------ window ;
?v16:
	dc.w	byte
	dc.b	30,	22
	dc.w	ptn_a+256*3+2*5
	dc.l	menu00
	dc.w	11100000b*$100
;?v17:
;	dc.w	byte
;	dc.b	32,	23
;	dc.w	ptn_a+256*2+2*(40+0)
;	dc.l	menu01
;	dc.w	11100000b*$100
;?v18:
;	dc.w	byte
;	dc.b	8,	23
;	dc.w	ptn_a+256*2+2*(40+32)
;	dc.l	menu02
;	dc.w	11100000b*$100
	
;-------------------------------
;	ÉãÅ[Éãê‡ñæÉÇÅ[Éh
;-------------------------------
explain:
	dc.w	7
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6
?v0:
	dc.w	full
	dc.b	23,	25
	dc.w	ptn_a+128*2+2*15
	dc.w	10000000b*$100
?v1:
	dc.w	full
	dc.b	22,	24-7
	dc.w	ptn_b+128*2+2*16
	dc.w	01100011b*$100+$fd
?v2:
	dc.w	full
	dc.b	21,	24-8
	dc.w	ptn_b+128*3+2*17
	dc.w	01100011b*$100+$fc
?v3:
	dc.w	byte
	dc.b	1,	24-7
	dc.w	ptn_b+128*2+2*15
	dc.l	explain0
	dc.w	01000000b*$100
?v4:
	dc.w	byte
	dc.b	23,	8
	dc.w	ptn_b+128*19+2*15
	dc.l	explain1
	dc.w	01000000b*$100
?v5:
	dc.w	full
	dc.b	14,	6
	dc.w	ptn_b+128*20+2*16
	dc.w	01100011b*$100+$fd
?v6:
	dc.w	full
	dc.b	13,	5
	dc.w	ptn_b+128*21+2*17
	dc.w	01100011b*$100+$fc
	
;-------------------------------
;	ÉãÅ[Éãê‡ñæÉÇÅ[Éh
;-------------------------------
explain_init:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	full
	dc.b	22,	24-7
	dc.w	ptn_a+128*2+2*16
	dc.w	10000000b*$100
	
;-----------------------------
;	ÉZÉKÉçÉSÇÃï\é¶
;-----------------------------
sega:
	dc.w	3
	dc.l	?v0,	?v1,	?v2
?v0:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_a
	dc.w	10000000b*$100
?v1:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_b
	dc.w	00000000b*$100
?v2:
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_a+128*12+2*14
	dc.l	sega0
	dc.w	10000000b*$100
	
;-----------------------
;	íÜä‘ÉfÉÇ
;-----------------------
half0:				; ÉÅÉbÉZÅ[ÉWè¡ãé
	if	0
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	full
	dc.b	128,	4
	dc.w	ptn_w+128*20
	dc.w	10000101b*$100+16*5
	endif
	
half:
	if	0
	dc.w	10
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6,	?v7
	dc.l	?v8,	?v9
	
?v0:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_a
	dc.w	00000000b*$100
?v1:
	dc.w	full
	dc.b	128,	16
	dc.w	ptn_w
	dc.w	10000101b*$100+16*5
?v2:
	dc.w	byte
	dc.b	32,	16
	dc.w	ptn_b+256*0+64*0
	dc.l	hf0
	dc.w	01100011b*$100
?v3:
	dc.w	byte
	dc.b	32,	16
	dc.w	ptn_b+256*0+64*1
	dc.l	hf0
	dc.w	01100011b*$100
?v4:
	dc.w	byte
	dc.b	32,	16
	dc.w	ptn_b+256*0+64*2
	dc.l	hf0
	dc.w	01100011b*$100
?v5:
	dc.w	byte
	dc.b	32,	16
	dc.w	ptn_b+256*0+64*3
	dc.l	hf0
	dc.w	01100011b*$100
	
?v6:
	dc.w	multi
	dc.b	32,	16
	dc.w	ptn_a+256*4+64*3
	dc.l	hf1
	dc.l	hf10
	dc.w	01000000b*$100
	dc.w	01000001b*$100
?v7:
	dc.w	multi
	dc.b	32,	16
	dc.w	ptn_a+256*4+0
	dc.l	hf2
	dc.l	hf20
	dc.w	01000000b*$100
	dc.w	01000010b*$100
?v8:
	dc.w	multi
	dc.b	32,	16
	dc.w	ptn_a+256*4+44*2
	dc.l	hf2
	dc.l	hf20
	dc.w	01000000b*$100
	dc.w	01000010b*$100
?v9:
	dc.w	byte
	dc.b	20,	12
	dc.w	ptn_a+256*8+76*2
	dc.l	hf3
	dc.w	01000011b*$100
	endif
	
;-----------------------
;	É^ÉCÉgÉã
;-----------------------
title:
	dc.w	8
	dc.l	?v0,	?v1,	?v2,	?v3
	dc.l	title0a,	title1a,	title2a,	title3a
?v0:
	dc.w	full
	dc.b	128,	32
	dc.w	ptn_a
	dc.w	00000101b*$100
?v1:
	dc.w	word
	dc.b	40,	4
	dc.w	ptn_b+256*0
	dc.l	title_back+80*8
?v2:
	dc.w	word
	dc.b	40,	12
	dc.w	ptn_b+256*4
	dc.l	title_back
?v3:
	dc.w	word
	dc.b	40,	12
	dc.w	ptn_b+256*16
	dc.l	title_back
	
;------------------------------------------
;	É^ÉCÉgÉãÉçÉSï\é¶îƒópÉRÉ}ÉìÉh
;------------------------------------------
title0a:
	dc.w	byte
	dc.b	8,	7
	dc.w	ptn_a+256*6+2*(4+8*0)
	dc.l	ttl0
	dc.w	11100011b*$100
title1a:
	dc.w	byte
	dc.b	8,	7
	dc.w	ptn_a+256*6+2*(4+8*1)
	dc.l	ttl1
	dc.w	11100011b*$100
title2a:
	dc.w	byte
	dc.b	8,	7
	dc.w	ptn_a+256*6+2*(4+8*2)
	dc.l	ttl2
	dc.w	11100011b*$100
title3a:
	dc.w	byte
	dc.b	8,	7
	dc.w	ptn_a+256*6+2*(4+8*3)
	dc.l	ttl3
	dc.w	11100011b*$100
	
;--------------------------------------------
;	ÉIÅ[ÉvÉjÉìÉOÉfÉÇÅFÉAÉãÉãÇÃìµ
;--------------------------------------------
	if	0
op_eye0:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	6,	2
	dc.w	ptn_a+128*11+2*17
	dc.l	opeye0
	dc.w	00000001b*$100
op_eye1:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	6,	2
	dc.w	ptn_a+128*11+2*17
	dc.l	opeye1
	dc.w	00000001b*$100
op_eye2:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	6,	2
	dc.w	ptn_a+128*11+2*17
	dc.l	opeye2
	dc.w	00000001b*$100
	
;--------------------------------------------
;	ÉIÅ[ÉvÉjÉìÉOÉfÉÇÅFÉAÉãÉãÇÃå˚
;--------------------------------------------
op_mouth0:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	3,	2
	dc.w	ptn_a+128*13+2*18
	dc.l	opmouth0
	dc.w	00000001b*$100
op_mouth1:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	3,	2
	dc.w	ptn_a+128*13+2*18
	dc.l	opmouth1
	dc.w	00000001b*$100
op_mouth2:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	3,	2
	dc.w	ptn_a+128*13+2*18
	dc.l	opmouth2
	dc.w	00000001b*$100
	
;----------------------------------------
;	ÉIÅ[ÉvÉjÉìÉOÉfÉÇÇÃÉAÉãÉã
;----------------------------------------
op_a0:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa0
	dc.w	00000001b*$100
	
op_a1:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa1
	dc.w	00000001b*$100
	
op_a2:
	
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa2
	dc.w	00000010b*$100
	
op_a3:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa3
	dc.w	00000011b*$100
	
op_a4:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa4
	dc.w	00000011b*$100
	
op_a5:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opa5
	dc.w	00000100b*$100
	
;-------------------------------------
;	ÉIÅ[ÉvÉjÉìÉOÉfÉÇÇÃîwåi
;-------------------------------------
op_b3:
	dc.w	1
	dc.l	open_init
open_init:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_w
	dc.w	10000010b*$100+128
	
op_b0:
	dc.w	7
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	open_init
?v0:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_a
	dc.w	10000000b*$100
	
?v1:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_b
	dc.w	00000000b*$100
	
?v2:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*0
	dc.l	opb0
	dc.w	00100011b*$100
	
?v3:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*16
	dc.l	opb0
	dc.w	00100011b*$100
	
?v4:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*32
	dc.l	opb0
	dc.w	00100011b*$100
	
?v5:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*48
	dc.l	opb0
	dc.w	00100011b*$100
	
op_b1:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*12
	dc.l	opb1
	dc.w	00100000b*$100
op_b2:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	byte
	dc.b	16,	10
	dc.w	ptn_b+128*8+2*12
	dc.l	opb2
	dc.w	01100000b*$100
?v1:
	dc.w	word
	dc.b	16,	10
	dc.w	ptn_a+128*8+2*12
	dc.l	opb3
	
;---------------------------------------
;	ÉIÅ[ÉvÉjÉìÉOÉfÉÇÇÃÇ’ÇÊ
;---------------------------------------
op_p0:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	9,	6
	dc.w	ptn_a+128*11+2*3
	dc.l	opp2
	dc.w	00000100b*$100
op_p1:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	9,	6
	dc.w	ptn_a+128*11+2*3
	dc.l	opp1
	dc.w	00000100b*$100
op_p2:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	9,	6
	dc.w	ptn_a+128*11+2*3
	dc.l	opp3
	dc.w	00000100b*$100
	
op_p3:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	full
	dc.b	12+16,	10
	dc.w	ptn_a+128*10+2*0
	dc.w	00000000b*$100
	
?v1:
	dc.w	byte
	dc.b	7,	5
	dc.w	ptn_a+128*12+2*17
	dc.l	opp0
	dc.w	00000011b*$100
	endif
	
;----------------------------
;	ÉXÉ^ÉbÉtÉçÅ[Éã
;----------------------------
ending1:
	dc.w	10
	dc.l	?v0,	?v00,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6
	dc.l	?v7,	?v8
	
?v0:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_a
	dc.w	10000000b*$100+$ff
	
?v00:
	dc.w	full
	dc.b	32,	3
	dc.w	ptn_a+2*4+128*14
	dc.w	10000000b*$100
	
?v1:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_b
	dc.w	00000000b*$100
	
?v2:					; ínñ 
	dc.w	byte
	dc.b	32,	7
	dc.w	ptn_a+128*17+2*4
	dc.l	ending05
	dc.w	10000001b*$100
	
?v3:					; ãÛÇ`
	dc.w	byte
	dc.b	32,	9
	dc.w	ptn_a+128*4+2*4
	dc.l	ending04
	dc.w	10000000b*$100
	
?v4:					; ãÛÇ`
	dc.w	byte
	dc.b	32,	1
	dc.w	ptn_a+128*13+2*4
	dc.l	ending02
	dc.w	10000000b*$100
	
?v5:					; ãÛÇa
	dc.w	full
	dc.b	64,	9
	dc.w	ptn_b+128*4+2*0
	dc.w	00000000b*$100+$0f
	
?v6:					; ãÛÇa
	dc.w	byte
	dc.b	32,	4
	dc.w	ptn_b+128*13+2*0
	dc.l	ending03
	dc.w	00000000b*$100
	
?v7:					; ãÛÇa
	dc.w	byte
	dc.b	32,	4
	dc.w	ptn_b+128*13+2*32
	dc.l	ending03
	dc.w	00000000b*$100
	
?v8:					; ãÛÇa
	dc.w	byte
	dc.b	32,	4
	dc.w	ptn_b+128*13+2*4
	dc.l	ending03
	dc.w	00000000b*$100
	
;---------------------------------
;	ÉXÉ^ÉbÉtÉçÅ[Éã(ñÈ)
;---------------------------------
ending2:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	byte
	dc.b	32,	20
	dc.w	ptn_a+128*4+2*4
	dc.l	ending06
	dc.w	10000001b*$100
	
;--------------------------
;	ÉGÉìÉfÉBÉìÉO
;--------------------------
ending0:
	dc.w	6
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5
	
?v0:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_a
	dc.w	00000000b*$100
	
?v1:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_b
	dc.w	00000000b*$100
	
?v2:
	dc.w	byte
	dc.b	24,	16
	dc.w	ptn_a+256*8+2*16
	dc.l	ending00
	dc.w	00100010b*$100
	
?v3:
	dc.w	byte
	dc.b	24,	4
	dc.w	ptn_a+256*24+2*16
	dc.l	ending01
	dc.w	00100011b*$100
	
?v4:
	dc.w	byte
	dc.b	32,	13
	dc.w	ptn_b+256*4+2*4
	dc.l	ending04
	dc.w	00000000b*$100
	
?v5:
	dc.w	byte
	dc.b	32,	7
	dc.w	ptn_b+256*17+2*4
	dc.l	ending05
	dc.w	00000001b*$100
	
;------------------------------
;	ÉâÉìÉLÉìÉOï\é¶
;------------------------------
lanking:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_a
	dc.w	pri+$500
	
;-----------------------------------
;	ìGÉLÉÉÉâÉNÉ^ëIëâÊñ 
;-----------------------------------
select:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_a
	dc.w	10000101b*$100
?v1:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_b
	dc.w	00000101b*$100
	
password:
	dc.w	2
	dc.l	?v0,	?v1
?v0:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_a
	dc.w	10000000b*$100
?v1:
	dc.w	full
	dc.b	128,	28
	dc.w	ptn_b
	dc.w	00000000b*$100
	
;-----------------------------------------
;	ìGÉLÉÉÉâÉNÉ^ï\é¶âÊñ (èâä˙âª)
;-----------------------------------------
monster:
	dc.w	1
	dc.l	?v0
?v0:
	dc.w	full
	dc.b	56,	28
	dc.w	ptn_a
;	dc.w	10000101b*$100
	dc.w	00000000b*$100
	
;----------------------------
;	ÉQÅ[ÉÄÉIÅ[ÉoÅ[
;----------------------------
over:
	dc.w	7
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6
	
?v6:
	dc.w	full
	dc.b	64,	28
	dc.w	ptn_a
	dc.w	00000001b*$100+$f8
?v0:					; è„
	dc.w	full
	dc.b	40,	4
	dc.w	ptn_b+128*8+0
	dc.w	00000000b*$100+1
	
?v5:					; â∫
	dc.w	full
	dc.b	40,	2
	dc.w	ptn_b+128*26+0
	dc.w	00000001b*$100+1
	
?v1:					; ç∂è„
	dc.w	byte
	dc.b	32,	12
	dc.w	ptn_b+128*8+0
	dc.l	over00
	dc.w	00000000b*$100
	
?v2:					; âEè„
	dc.w	byte
	dc.b	8,	8
	dc.w	ptn_b+128*12+32*2
	dc.l	over01
	dc.w	00000000b*$100
	
?v3:					; ç∂â∫
	dc.w	byte
	dc.b	32,	6
	dc.w	ptn_b+128*20+0
	dc.l	over02
	dc.w	00000001b*$100
	
?v4:					; âEâ∫
	dc.w	byte
	dc.b	8,	6
	dc.w	ptn_b+128*20+32*2
	dc.l	over03
	dc.w	00000001b*$100
	
;------------------------------------------------ ògÇÃï\é¶(scenario,battle) ;
battle_init:
	dc.w	full
	dc.b	40,	4
	dc.w	ptn_a+128*28+0
	dc.w	10000000b*$100
battle_init_b:
	dc.w	full
	dc.b	40,	4
	dc.w	ptn_b+128*28+0
	dc.w	10000000b*$100
fl00:
	dc.w	9
	dc.l	?v0,	?v1,	?v2,	?v3
	dc.l	?v4,	?v5,	?v6,	?v7
	dc.l	battle_init
?v0:					; ògÇ`ÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_a+128*0+0
	dc.l	flame00
	dc.w	11000000b*$100
	
?v1:					; ògÇ`ÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*0+64
	dc.l	flame01
	dc.w	11000000b*$100
	
?v2:					; ògÇ`ÇÃç∂â∫
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_a+128*14+0
	dc.l	flame02
	dc.w	11000000b*$100
	
?v3:					; ògÇ`ÇÃâEâ∫
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*14+64
	dc.l	flame03
	dc.w	11000000b*$100
	
?v4:					; ògÇaÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*0+0
	dc.l	flame04
	dc.w	01000000b*$100
	
?v5:					; ògÇaÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*0+64
	dc.l	flame05
	dc.w	01000000b*$100
	
?v6:					; ògÇaÇÃç∂â∫
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*14+0
	dc.l	flame06
	dc.w	01000000b*$100
	
?v7:					; ògÇaÇÃâEâ∫
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*14+64
	dc.l	flame07
	dc.w	01000000b*$100
	
;------------------------------------------------ ògÇå≥Ç…ñﬂÇ∑(battle) ;
fl010:
	dc.w	4
	dc.l	?v0,	?v1,	?v2,	?v3
?v0:					; ògÇ`ÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_a+128*0+0
;	dc.l	flame10
	dc.l	flame00
;	dc.w	11100000b*$100
	dc.w	11000000b*$100
	
?v1:					; ògÇ`ÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*0+64
	dc.l	flame01
	dc.w	11000000b*$100
	
?v2:					; ògÇ`ÇÃç∂â∫
	dc.w	byte
	dc.b	32,	12
	dc.w	ptn_a+128*14+0
	dc.l	flame02
	dc.w	11000000b*$100
	
?v3:					; ògÇ`ÇÃâEâ∫
	dc.w	byte
	dc.b	8,	12
	dc.w	ptn_a+128*14+64
	dc.l	flame03
	dc.w	11000000b*$100
	
;------------------------------------------------ ògÇÃï\é¶(battle) ;
fl01:
	dc.w	12
	dc.l	?v0,	?v1,	?v2,	?v3
	dc.l	?v4,	?v5,	?v6,	?v7
	dc.l	?v8,	?v9,	battle_init,	battle_init_b
	
?v0:					; ògÇ`ÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_a+128*0+0
	dc.l	flame00
	dc.w	11000000b*$100
	
?v1:					; ògÇ`ÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*0+64
	dc.l	flame01
	dc.w	11000000b*$100
	
?v2:					; ògÇ`ÇÃç∂â∫
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_a+128*14+0
	dc.l	flame02
	dc.w	11000000b*$100
	
?v3:					; ògÇ`ÇÃâEâ∫
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*14+64
	dc.l	flame03
	dc.w	11000000b*$100
	
?v4:					; ògÇaÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*0+0
	dc.l	flame04
	dc.w	01000000b*$100
	
?v5:					; ògÇaÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*0+64
	dc.l	flame05
	dc.w	01000000b*$100
	
?v6:					; ògÇaÇÃç∂â∫
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*14+0
	dc.l	flame06
	dc.w	01000000b*$100
	
?v7:					; ògÇaÇÃâEâ∫
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*14+64
	dc.l	flame07
	dc.w	01000000b*$100
	
?v8:					; ògÇ`ÇÃç∂è„ÇògÇaÇ…
	dc.w	byte
	dc.b	32,	2
	dc.w	ptn_b+128*0+0
	dc.l	flame00
	dc.w	01000000b*$100
	
?v9:					; ògÇ`ÇÃâEè„ÇògÇaÇ…
	dc.w	byte
	dc.b	8,	2
	dc.w	ptn_b+128*0+64
	dc.l	flame01
	dc.w	01000000b*$100
	
;------------------------------------------------ ògÇÃï\é¶(scenario#2) ;
fl02:
	dc.w	6
	dc.l	?v0,	?v1,	?v2,	?v3
	dc.l	battle_init,	battle_init_b
	
?v0:					; ògÇ`ÇÃç∂
	dc.w	byte
	dc.b	32,	28
	dc.w	ptn_a+128*0+0
	dc.l	flame20
	dc.w	11000000b*$100
	
?v1:					; ògÇ`ÇÃâE
	dc.w	byte
	dc.b	8,	28
	dc.w	ptn_a+128*0+64
	dc.l	flame21
	dc.w	11000000b*$100
	
?v2:					; ògÇaÇÃç∂
	dc.w	byte
	dc.b	32,	28
	dc.w	ptn_b+128*0+0
	dc.l	flame22
	dc.w	01000000b*$100
	
?v3:					; ògÇaÇÃâE
	dc.w	byte
	dc.b	8,	28
	dc.w	ptn_b+128*0+64
	dc.l	flame23
	dc.w	01000000b*$100
	
;------------------------------------------------ ògÇÃï\é¶(endless) ;
fl03:
	dc.w	11
	dc.l	?v0,	?v1,	?v2,	?v3
	dc.l	?v4,	?v5,	?v6,	?v7
	dc.l	?v8,	?v9,	?v10
	dc.l	battle_init
?v10:
	dc.w	full
	dc.b	40,	4
	dc.w	ptn_a+128*32+28+0
	dc.w	10000000b*$100
?v0:					; ògÇ`ÇÃç∂è„
	dc.w	color
	dc.b	32,	14
	dc.w	ptn_a+128*0+0
	dc.l	flame30
	dc.l	flame30c
	dc.w	10000000b*$100
	
?v1:					; ògÇ`ÇÃâEè„
	dc.w	color
	dc.b	8,	14
	dc.w	ptn_a+128*0+64
	dc.l	flame31
	dc.l	flame31c
	dc.w	10000000b*$100
	
?v2:					; ògÇ`ÇÃç∂â∫
	dc.w	color
	dc.b	32,	14
	dc.w	ptn_a+128*14+0
	dc.l	flame32
	dc.l	flame32c
	dc.w	10000000b*$100
	
?v3:					; ògÇ`ÇÃâEâ∫
	dc.w	color
	dc.b	8,	14
	dc.w	ptn_a+128*14+64
	dc.l	flame33
	dc.l	flame33c
	dc.w	10000000b*$100
	
?v4:					; ògÇaÇÃç∂è„
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*0+0
	dc.l	flame34
	dc.w	01000000b*$100
	
?v5:					; ògÇaÇÃâEè„
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*0+64
	dc.l	flame35
	dc.w	01000000b*$100
	
?v6:					; ògÇaÇÃç∂â∫
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*14+0
	dc.l	flame36
	dc.w	01000000b*$100
	
?v7:					; ògÇaÇÃâEâ∫
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*14+64
	dc.l	flame37
	dc.w	01000000b*$100
	
?v8:					; ògÇ`ÇÃç∂è„ÇògÇaÇ…
	dc.w	color
	dc.b	32,	2
	dc.w	ptn_b+128*0+0
	dc.l	flame30
	dc.l	flame30c
	dc.w	00000000b*$100
	
?v9:					; ògÇ`ÇÃâEè„ÇògÇaÇ…
	dc.w	color
	dc.b	8,	2
	dc.w	ptn_b+128*0+64
	dc.l	flame31
	dc.l	flame31c
	dc.w	00000000b*$100
	
;------------------------------------------------ îwåi#0ÇÃï\é¶ ;
field3:					; castópèâä˙âª command

	dc.w	2
	dc.l	fld000,	fld001
field4:
	dc.w	8
	dc.l	fld000,	fld001,	fld002,	fld003,	fld004,	fld005,	fld006,	fld007
field5:
	dc.w	8
	dc.l	fld008,	fld009,	fld010,	fld011,	fld012,	fld013,	fld014,	fld015
field6:
	dc.w	8
	dc.l	fld016,	fld017,	fld018,	fld019,	fld020,	fld021,	fld022,	fld023
field0:
	dc.w	2
	dc.l	fld008,	fld_00,	fld002,	fld003,	fld004,	fld005,	fld006,	fld007
	dc.l	fld008,	fld009,	fld010,	fld011,	fld012,	fld013,	fld014,	fld015
	dc.l	fld016,	fld017,	fld018,	fld019,	fld020,	fld021,	fld022,	fld023

fld_00:	
	dc.w	full
	dc.b	64,	64
	dc.w	ptn_a+128*0+0
	dc.w	00100010b*$100
fld000:					; îwåiÇ`ÇÃç∂è„
	dc.w	byte
	dc.b	32,	16
	dc.w	ptn_a+128*(64-28)+0
	dc.l	field00
	dc.w	00100001b*$100
fld001:					; îwåiÇ`ÇÃâEè„
	dc.w	byte
	dc.b	8,	16
	dc.w	ptn_a+128*(64-28)+64
	dc.l	field01
	dc.w	00100001b*$100
fld002:					; îwåiÇ`ÇÃç∂â∫
	dc.w	byte
	dc.b	32,	9
	dc.w	ptn_a+128*(64-12)+0
	dc.l	field02
	dc.w	01100010b*$100
fld003:					; îwåiÇ`ÇÃâEâ∫
	dc.w	byte
	dc.b	8,	9
	dc.w	ptn_a+128*(64-12)+64
	dc.l	field03
	dc.w	01100010b*$100
fld004:					; ëêÇÃç∂è„
	dc.w	word
	dc.b	2,	3
	dc.w	ptn_a+128*(64-6)+0
	dc.l	kusa00
fld005:					; ëêÇÃâEè„
	dc.w	word
	dc.b	2,	4
	dc.w	ptn_a+128*(64-7)+76
	dc.l	kusa01
fld006:					; ëêÇÃç∂â∫
	dc.w	byte
	dc.b	32,	3
	dc.w	ptn_a+128*(64-3)+0
	dc.l	kusa02
	dc.w	11100001b*$100
fld007:					; ëêÇÃâEâ∫
	dc.w	byte
	dc.b	8,	3
	dc.w	ptn_a+128*(64-3)+64
	dc.l	kusa03
	dc.w	11100001b*$100
fld008:					; ãÛèâä˙âª
	dc.w	full
	dc.b	64,	64
	dc.w	ptn_b+128*0+0
	dc.w	00100010b*$100
fld009:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-23)+2*0
	dc.l	croud0
	dc.w	00100010b*$100
fld010:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-22)+2*12
	dc.l	croud0
	dc.w	00100010b*$100
fld011:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-22)+2*26
	dc.l	croud0
	dc.w	00100010b*$100
fld012:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-23)+2*41
	dc.l	croud0
	dc.w	00100010b*$100
fld013:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-22)+2*52
	dc.l	croud0
	dc.w	00100010b*$100
fld014:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-17)+2*0
	dc.l	croud0
	dc.w	00100010b*$100
fld015:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-17)+2*14
	dc.l	croud0
	dc.w	00100010b*$100
fld016:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-16)+2*25
	dc.l	croud0
	dc.w	00100010b*$100
fld017:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-17)+2*38
	dc.l	croud0
	dc.w	00100010b*$100
fld018:					; â_
	dc.w	byte
	dc.b	11,	5
	dc.w	ptn_b+128*(64-16)+2*50
	dc.l	croud0
	dc.w	00100010b*$100
fld019:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+128*(64-10)+2*2
	dc.l	croud1
	dc.w	00100010b*$100
fld020:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+128*(64-11)+2*18
	dc.l	croud1
	dc.w	00100010b*$100
fld021:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+128*(64-11)+2*31
	dc.l	croud1
	dc.w	00100010b*$100
fld022:					; â_
	dc.w	byte
	dc.b	12,	4
	dc.w	ptn_b+128*(64-10)+2*46
	dc.l	croud1
	dc.w	00100010b*$100
fld023:					; â_
	dc.w	byte
	dc.b	3,	2
	dc.w	ptn_b+128*(64-8)+2*60
	dc.l	croud2
	dc.w	00100010b*$100
	
;------------------------------------------------ îwåi#1ÇÃï\é¶ ;
field7:
	dc.w	2
	dc.l	fld102,	fld103
field1:
	dc.w	12
	dc.l	fld100,	fld101,	fld102,	fld103
	dc.l	fld104,	fld105,	fld106,	fld107
	dc.l	fld108,	fld109,	fld110,	fld111
fld110:
	dc.w	full
	dc.b	40,	4
	dc.w	ptn_a
	dc.w	10100001b*$100+$00
fld111:
	dc.w	full
	dc.b	40,	8
	dc.w	ptn_b
	dc.w	00100001b*$100+$00
fld100:					; îwåiÇ`ÇÃâEâ∫
	dc.w	byte
	dc.b	32,	8
	dc.w	ptn_a+128*(64-8)+16
	dc.l	field10
	dc.w	10100001b*$100
fld101:					; îwåiÇ`ÇÃç∂â∫
	dc.w	byte
	dc.b	8,	8
	dc.w	ptn_a+128*(64-8)+0
	dc.l	field11
	dc.w	10100001b*$100
fld102:					; îwåiÇ`ÇÃâEè„
	dc.w	byte
	dc.b	21,	20
	dc.w	ptn_a+128*(64-28)+19*2
	dc.l	field12
	dc.w	10100001b*$100
fld103:					; îwåiÇ`ÇÃç∂è„
	dc.w	byte
	dc.b	19,	20
	dc.w	ptn_a+128*(64-28)+0
	dc.l	field13
	dc.w	10100010b*$100
fld104:					; îwåiÇaÇÃç∂
	dc.w	byte
	dc.b	32,	12
	dc.w	ptn_b+128*(64-20)+0
	dc.l	field14
	dc.w	01100010b*$100
fld105:					; îwåiÇaÇÃâE
	dc.w	byte
	dc.b	8,	12
	dc.w	ptn_b+128*(64-20)+32*2
	dc.l	field15
	dc.w	01100010b*$100
fld106:					; îwåiÇaÇÃâ∫
	dc.w	full
	dc.b	40,	8
	dc.w	ptn_b+128*(64-8)+0
	dc.w	01100010b*$100+$bc
fld107:
	dc.w	word
	dc.b	10,	3
	dc.w	ptn_b+128*(64-11)+2*30
	dc.l	field16
fld108:
	dc.w	byte
	dc.b	3,	6
	dc.w	ptn_a+128*(64-19)+2*19
	dc.l	field17
	dc.w	00100001b*$100
fld109:
	dc.w	byte
	dc.b	4,	8
	dc.w	ptn_a+128*(64-21)+2*14
	dc.l	field18
	dc.w	00100010b*$100
field17:
	dc.b	$46,$47,$00,	$6a,$6b,$00,	$94,$64,$00
	dc.b	$97,$5d,$00,	$82,$64,$9b,	$a1,$6b,$a2
field18:
	dc.b	$00,$20,$00,$00,	$00,$27,$00,$00
	dc.b	$00,$2b,$00,$20,	$00,$2c,$00,$27
	dc.b	$00,$2d,$00,$2d,	$00,$2d,$00,$2c
	dc.b	$00,$33,$00,$2d,	$38,$39,$00,$2c
	
;------------------------------------------------ îwåi#2ÇÃï\é¶ ;
field2:
	dc.w	7
	dc.l	?v0,	?v1,	?v2,	?v3,	?v4,	?v5,	?v6
?v0:					; îwåiÇ`ÇÃè„
	dc.w	full
	dc.b	64,	14
	dc.w	ptn_a+128*(64-28)+0
	dc.w	10100010b*$100
?v1:					; îwåiÇ`ÇÃâE
	dc.w	byte
	dc.b	32,	15
	dc.w	ptn_a+128*(64-15)+16
	dc.l	field20
	dc.w	10100001b*$100
?v2:					; îwåiÇ`ÇÃç∂
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_a+128*(64-14)
	dc.l	field21
	dc.w	10100001b*$100
?v3:					; îwåiÇaÇÃâÊñ äO
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*(64-20)+2*32
	dc.l	field22
	dc.w	00100010b*$100
?v4:					; îwåiÇaÇÃâE
	dc.w	byte
	dc.b	32,	14
	dc.w	ptn_b+128*(64-20)+16
	dc.l	field22
	dc.w	00100010b*$100
?v5:					; îwåiÇaÇÃç∂
	dc.w	byte
	dc.b	8,	14
	dc.w	ptn_b+128*(64-20)
	dc.l	field23
	dc.w	00100010b*$100
?v6:					; îwåiÇaÇÃâ∫
	dc.w	full
	dc.b	64,	6
	dc.w	ptn_b+128*(64-6)
	dc.w	00100010b*$100+$ae
	
;-------------------------------------
;	ÉåÉCÉAÉEÉgÇÃÉeÅ[ÉuÉã
;-------------------------------------
	
;-------------------------------------------
;	ògÇ`(ç∂è„)
;	patturn)	òg
;	palette)	2
;	size)		32*14
;-------------------------------------------
flame00:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	
	DB	034H,035H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03AH,03BH
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	DB	034H,035H,000H,000H,000H,000H,000H,000H
	
	DB	046H,047H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,04CH,000H
	DB	000H,000H,000H,049H,04AH,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	058H,059H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,05EH,000H
	DB	000H,000H,000H,05BH,05CH,000H,000H,000H
	DB	000H,059H,000H,000H,000H,000H,000H,000H
	
	DB	06AH,06BH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,070H,000H
	DB	000H,000H,000H,06DH,06EH,000H,000H,000H
	DB	000H,06BH,000H,000H,000H,000H,000H,000H
	
	DB	07CH,07DH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,082H,000H
	DB	000H,000H,000H,07FH,080H,000H,000H,000H
	DB	000H,07DH,000H,000H,000H,000H,000H,000H
	
	DB	08EH,08FH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,094H,000H
	DB	000H,000H,000H,091H,092H,000H,000H,000H
	DB	000H,08FH,000H,000H,000H,000H,000H,000H
	
	DB	0A0H,0A1H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,0A6H,000H
	DB	000H,000H,000H,0A3H,0A4H,000H,000H,000H
	DB	000H,0A1H,000H,000H,000H,000H,000H,000H
	
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	
	DB	034H,035H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03AH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,035H,000H,000H,000H,000H,000H,000H
	
	DB	046H,047H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,04CH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
;-------------------------------------------
;	ògÇ`(âEè„)
;	patturn)	òg
;	palette)	2
;	size)		8*14
;-------------------------------------------
flame01:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	DB	000H,000H,000H,000H,000H,000H,03AH,03BH
	
	DB	000H,000H,000H,000H,000H,000H,04CH,04DH
	DB	000H,000H,000H,000H,000H,000H,05EH,05FH
	DB	000H,000H,000H,000H,000H,000H,070H,071H
	DB	000H,000H,000H,000H,000H,000H,082H,083H
	
	DB	000H,000H,000H,000H,000H,000H,094H,095H
	DB	000H,000H,000H,000H,000H,000H,0A6H,0A7H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	
	DB	000H,000H,000H,000H,000H,000H,03AH,03BH
	DB	000H,000H,000H,000H,000H,000H,04CH,04DH
	
;-------------------------------------------
;	ògÇ`(ç∂â∫)
;	patturn)	òg
;	palette)	2
;	size)		32*14
;-------------------------------------------
flame02:
	DB	058H,059H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,05EH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,059H,000H,000H,000H,000H,000H,000H
	
	DB	06AH,06BH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,070H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,06BH,000H,000H,000H,000H,000H,000H
	
	DB	07CH,07DH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,082H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,07DH,000H,000H,000H,000H,000H,000H
	
	DB	08EH,08FH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,094H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,08FH,000H,000H,000H,000H,000H,000H
	
	DB	0A0H,0A1H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,0A6H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,0A1H,000H,000H,000H,000H,000H,000H
	
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	DB	022H,023H,000H,000H,000H,000H,000H,000H
	
	DB	034H,035H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03AH,03BH
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	DB	034H,035H,000H,000H,000H,000H,000H,000H
	
	DB	046H,047H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,04CH,04DH
	DB	046H,047H,048H,049H,04AH,04BH,04CH,04DH
	DB	046H,047H,000H,000H,000H,000H,000H,000H
	
	DB	058H,059H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,05EH,05FH
	DB	058H,059H,05AH,05BH,05CH,05DH,05EH,05FH
	DB	058H,059H,000H,000H,000H,000H,000H,000H
	
	DB	06AH,06BH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,070H,071H
	DB	06AH,06BH,06CH,06DH,06EH,06FH,070H,071H
	DB	06AH,06BH,000H,000H,000H,000H,000H,000H
	
	DB	07CH,07DH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,082H,083H
	DB	07CH,07DH,07EH,07FH,080H,081H,082H,083H
	DB	07CH,07DH,000H,000H,000H,000H,000H,000H
	
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	
;-------------------------------------------
;	ògÇ`(âEâ∫)
;	patturn)	òg
;	palette)	2
;	size)		8*14
;-------------------------------------------
flame03:
	DB	000H,000H,000H,000H,000H,000H,05EH,05FH
	DB	000H,000H,000H,000H,000H,000H,070H,071H
	DB	000H,000H,000H,000H,000H,000H,082H,083H
	DB	000H,000H,000H,000H,000H,000H,094H,095H
	
	DB	000H,000H,000H,000H,000H,000H,0A6H,0A7H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	DB	000H,000H,000H,000H,000H,000H,028H,029H
	DB	000H,000H,000H,000H,000H,000H,03AH,03BH
	
	DB	000H,000H,000H,000H,000H,000H,04CH,04DH
	DB	000H,000H,000H,000H,000H,000H,05EH,05FH
	DB	000H,000H,000H,000H,000H,000H,070H,071H
	DB	000H,000H,000H,000H,000H,000H,082H,083H
	
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	
;-------------------------------------------
;	ògÇa(ç∂è„)
;	patturn)	òg
;	palette)	2
;	size)		32*14
;-------------------------------------------
flame04:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	
	DB	022H,023H,009H,00AH,00BH,00CH,00DH,00EH
	DB	00FH,010H,009H,00AH,00BH,00CH,028H,029H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	DB	022H,023H,009H,00AH,00BH,00CH,00DH,00EH
	
	DB	034H,035H,019H,01AH,01BH,01CH,01DH,01EH
	DB	01FH,020H,021H,01AH,01BH,01CH,03AH,03BH
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	DB	034H,035H,019H,01AH,01BH,01CH,01DH,01EH
	
	DB	046H,047H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,02CH,02DH,04CH,009H
	DB	00AH,00BH,00CH,049H,04AH,009H,00AH,00BH
	DB	00CH,047H,02AH,02BH,02CH,02DH,02EH,02FH
	
	DB	058H,059H,03CH,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,03EH,03FH,05EH,019H
	DB	01AH,01BH,01CH,05BH,05CH,019H,01AH,01BH
	DB	01CH,059H,03CH,03DH,03EH,03FH,040H,041H
	
	DB	06AH,06BH,04EH,04FH,050H,051H,052H,053H
	DB	054H,055H,056H,057H,050H,051H,070H,02AH
	DB	02BH,02CH,02DH,06DH,06EH,02AH,02BH,02CH
	DB	02DH,06BH,04EH,04FH,050H,051H,052H,053H
	
	DB	07CH,07DH,060H,061H,062H,063H,064H,065H
	DB	066H,067H,068H,069H,062H,063H,082H,03CH
	DB	03DH,03EH,03FH,07FH,080H,03CH,03DH,03EH
	DB	03FH,07DH,060H,061H,062H,063H,064H,065H
	
	DB	08EH,08FH,072H,073H,074H,075H,076H,077H
	DB	078H,079H,07AH,07BH,074H,075H,094H,04EH
	DB	04FH,050H,051H,091H,092H,04EH,04FH,050H
	DB	051H,08FH,072H,073H,074H,075H,076H,077H
	
	DB	0A0H,0A1H,084H,085H,086H,087H,088H,089H
	DB	08AH,08BH,08CH,08DH,086H,087H,0A6H,060H
	DB	061H,062H,063H,0A3H,0A4H,060H,061H,062H
	DB	063H,0A1H,084H,085H,086H,087H,088H,089H
	
	DB	011H,012H,096H,097H,098H,099H,09AH,09BH
	DB	09CH,09DH,09EH,09FH,098H,099H,017H,072H
	DB	073H,074H,075H,014H,015H,072H,073H,074H
	DB	075H,012H,096H,097H,098H,099H,09AH,09BH
	
	DB	022H,023H,009H,0A8H,0A9H,0AAH,0ABH,0ACH
	DB	0ADH,0AEH,0AFH,0B0H,0A9H,0AAH,028H,084H
	DB	085H,086H,087H,025H,026H,084H,085H,086H
	DB	087H,023H,009H,0A8H,0A9H,0AAH,0ABH,0ACH
	
	DB	034H,035H,019H,01AH,0B1H,0B2H,0B3H,0B4H
	DB	0B5H,0B6H,0B7H,0B8H,0B1H,0B2H,03AH,009H
	DB	00AH,00BH,00CH,00DH,00EH,00FH,010H,009H
	DB	00AH,035H,019H,01AH,0B1H,0B2H,0B3H,0B4H
	
	DB	046H,047H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,02CH,02DH,04CH,019H
	DB	01AH,01BH,01CH,01DH,01EH,01FH,020H,021H
	DB	01AH,047H,02AH,02BH,02CH,02DH,02EH,02FH
	
;-------------------------------------------
;	ògÇa(âEè„)
;	patturn)	òg
;	palette)	2
;	size)		8*14
;-------------------------------------------
flame05:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	00FH,010H,009H,00AH,00BH,00CH,028H,029H
	DB	01FH,020H,021H,01AH,01BH,01CH,03AH,03BH
	
	DB	030H,031H,032H,033H,02CH,02DH,04CH,04DH
	DB	042H,043H,044H,045H,03EH,03FH,05EH,05FH
	DB	054H,055H,056H,057H,050H,051H,070H,071H
	DB	066H,067H,068H,069H,062H,063H,082H,083H
	
	DB	078H,079H,07AH,07BH,074H,075H,094H,095H
	DB	08AH,08BH,08CH,08DH,086H,087H,0A6H,0A7H
	DB	09CH,09DH,09EH,09FH,098H,099H,017H,018H
	DB	0ADH,0AEH,0AFH,0B0H,0A9H,0AAH,028H,029H
	
	DB	0B5H,0B6H,0B7H,0B8H,0B1H,0B2H,03AH,03BH
	DB	030H,031H,032H,033H,02CH,02DH,04CH,04DH
	
;-------------------------------------------
;	ògÇa(ç∂â∫)
;	patturn)	òg
;	palette)	2
;	size)		32*14
;-------------------------------------------
flame06:
	DB	058H,059H,03CH,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,03EH,03FH,05EH,02AH
	DB	02BH,02CH,02DH,02EH,02FH,030H,031H,032H
	DB	033H,059H,03CH,03DH,03EH,03FH,040H,041H
	
	DB	06AH,06BH,04EH,04FH,050H,051H,052H,053H
	DB	054H,055H,056H,057H,050H,051H,070H,03CH
	DB	03DH,03EH,03FH,040H,041H,042H,043H,044H
	DB	045H,06BH,04EH,04FH,050H,051H,052H,053H
	
	DB	07CH,07DH,060H,061H,062H,063H,064H,065H
	DB	066H,067H,068H,069H,062H,063H,082H,04EH
	DB	04FH,050H,051H,052H,053H,054H,055H,056H
	DB	057H,07DH,060H,061H,062H,063H,064H,065H
	
	DB	08EH,08FH,072H,073H,074H,075H,076H,077H
	DB	078H,079H,07AH,07BH,074H,075H,094H,060H
	DB	061H,062H,063H,064H,065H,066H,067H,068H
	DB	069H,08FH,072H,073H,074H,075H,076H,077H
	
	DB	0A0H,0A1H,084H,085H,086H,087H,088H,089H
	DB	08AH,08BH,08CH,08DH,086H,087H,0A6H,072H
	DB	073H,074H,075H,076H,077H,078H,079H,07AH
	DB	07BH,0A1H,084H,085H,086H,087H,088H,089H
	
	DB	011H,012H,096H,097H,098H,099H,09AH,09BH
	DB	09CH,09DH,09EH,09FH,098H,099H,017H,084H
	DB	085H,086H,087H,088H,089H,08aH,08bH,08cH
	DB	08dH,012H,096H,097H,098H,099H,09AH,09BH
	
	DB	022H,023H,009H,0A8H,0A9H,0AAH,0ABH,0ACH
	DB	0ADH,0AEH,0AFH,0B0H,0A9H,0AAH,028H,096H
	DB	097H,098H,099H,09aH,09bH,09cH,09dH,09eH
	DB	09fH,023H,009H,0A8H,0A9H,0AAH,0ABH,0ACH
	
	DB	034H,035H,019H,01AH,0B1H,0B2H,0B3H,0B4H
	DB	0B5H,0B6H,0B7H,0B8H,0B1H,0B2H,03AH,009H
	DB	0a8H,0a9H,0aaH,0abH,0acH,0adH,0aeH,0afH
	DB	0b0H,035H,019H,01AH,0B1H,0B2H,0B3H,0B4H
	
	DB	046H,047H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,02CH,02DH,04CH,019H
	DB	01aH,0b1H,0b2H,0b3H,0b4H,0b5H,0b6H,0b7H
	DB	0b8H,047H,02AH,02BH,02CH,02DH,02EH,02FH
	
	DB	058H,059H,03CH,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,03EH,03FH,05EH,02aH
	DB	02bH,02cH,02dH,02eH,02fH,030H,031H,032H
	DB	033H,059H,03CH,03DH,03EH,03FH,040H,041H
	
	DB	06AH,06BH,04EH,04FH,050H,051H,052H,053H
	DB	054H,055H,056H,057H,050H,051H,070H,03cH
	DB	03dH,03eH,03fH,040H,041H,042H,043H,044H
	DB	045H,06BH,04EH,04FH,050H,051H,052H,053H
	
	DB	07CH,07DH,060H,061H,062H,063H,064H,065H
	DB	066H,067H,068H,069H,062H,063H,082H,04eH
	DB	04fH,050H,051H,052H,053H,054H,055H,056H
	DB	057H,07DH,060H,061H,062H,063H,064H,065H
	
	DB	08EH,08FH,072H,073H,074H,075H,076H,077H
	DB	078H,079H,07aH,07bH,074H,075H,094H,095H
	DB	08EH,08FH,090H,091H,092H,093H,094H,095H
	DB	08EH,08FH,072H,073H,074H,075H,076H,077H
	
	DB	0A0H,0A1H,084H,085H,086H,087H,088H,089H
	DB	08aH,08bH,08cH,08dH,086H,087H,0A6H,0A7H
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	DB	0A0H,0A1H,084H,085H,086H,087H,088H,089H
	
;-------------------------------------------
;	ògÇa(âEâ∫)
;	patturn)	òg
;	palette)	2
;	size)		8*14
;-------------------------------------------
flame07:
	DB	042H,043H,044H,045H,03EH,03FH,05EH,05FH
	DB	054H,055H,056H,057H,050H,051H,070H,071H
	DB	066H,067H,068H,069H,062H,063H,082H,083H
	DB	078H,079H,07AH,07BH,074H,075H,094H,095H
	
	DB	08AH,08BH,08CH,08DH,086H,087H,0A6H,0A7H
	DB	09CH,09DH,09EH,09FH,098H,099H,017H,018H
	DB	0ADH,0AEH,0AFH,0B0H,0A9H,0AAH,028H,029H
	DB	0B5H,0B6H,0B7H,0B8H,0B1H,0B2H,03AH,03BH
	
	DB	030H,031H,032H,033H,02CH,02DH,04CH,04DH
	DB	042H,043H,044H,045H,03EH,03FH,05EH,05FH
	DB	054H,055H,056H,057H,050H,051H,070H,071H
	DB	066H,067H,068H,069H,062H,063H,082H,083H
	
	DB	078H,079H,07aH,07bH,074H,075H,094H,095H
	DB	08aH,08bH,08cH,08dH,086H,087H,0A6H,0A7H
	
;-------------------------------------------
;	ínè„îwåi(ç∂è„)
;	patturn)	îwåi#0
;	palette)	4
;	size)		32*16
;-------------------------------------------
field00:
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
	DB	001H,001H,002H,003H,002H,004H,005H,006H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,002H
	
	DB	007H,008H,009H,00AH,00BH,00CH,00DH,00EH
	DB	00FH,010H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,007H,011H,008H,009H
	
	DB	016H,017H,018H,019H,01AH,00BH,01BH,01CH
	DB	01DH,01EH,01FH,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,020H,012H,016H,021H,017H
	
	DB	023H,026H,00EH,023H,027H,028H,029H,02AH
	DB	02BH,02CH,00DH,02DH,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,02EH,023H,02FH,013H,030H,031H
	
	DB	035H,036H,00CH,00DH,037H,038H,039H,027H
	DB	03AH,03BH,03CH,03DH,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,03EH,00FH,00AH,023H,026H,03FH,023H
	
	DB	00DH,023H,022H,02CH,043H,036H,00CH,044H
	DB	034H,01CH,029H,01CH,045H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,011H,046H,018H,035H,00EH,00DH,023H
	
	DB	048H,049H,04AH,04BH,022H,04CH,04DH,04EH
	DB	022H,04FH,02AH,029H,050H,051H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	02EH,00BH,052H,023H,018H,04BH,048H,049H
	
	DB	055H,056H,057H,058H,059H,029H,03CH,00DH
	DB	05AH,023H,047H,05BH,05CH,05DH,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,05EH
	DB	049H,01AH,03FH,05FH,060H,055H,056H,00EH
	
	DB	063H,055H,064H,065H,049H,066H,067H,068H
	DB	069H,032H,024H,028H,06AH,02DH,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,03EH
	DB	04DH,05AH,063H,06BH,064H,06CH,06DH,057H
	
	DB	00DH,06CH,070H,047H,071H,072H,073H,074H
	DB	075H,059H,076H,03AH,01FH,05DH,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,077H
	DB	038H,032H,02AH,00DH,078H,079H,07AH,073H
	
	DB	048H,07FH,080H,081H,082H,083H,084H,085H
	DB	086H,07EH,02CH,053H,087H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,088H
	DB	00FH,00BH,049H,066H,07FH,089H,08AH,08BH
	
	DB	056H,00EH,01CH,094H,095H,096H,097H,098H
	DB	07FH,04BH,099H,09AH,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	09BH,09CH,09DH,09CH,028H,09EH,09FH,0A0H
	
	DB	0A7H,0A8H,0A9H,0AAH,0ABH,0ACH,0ADH,0AEH
	DB	0A7H,0A8H,0AFH,0B0H,0B0H,0B0H,0B0H,0B0H
	DB	0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H,0B0H
	DB	0B0H,0B0H,0B0H,0B0H,0A7H,0B1H,0A8H,0A9H
	
	DB	0B8H,0B8H,0B8H,0B9H,0BAH,0BBH,0BCH,0B8H
	DB	0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
	DB	0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
	DB	0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H,0B8H
	
;-------------------------------------------
;	ínè„îwåi(âEè„)
;	patturn)	îwåi#0
;	palette)	4
;	size)		8*16
;-------------------------------------------
field01:
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	003H,002H,004H,005H,006H,001H,001H,001H
	DB	012H,00BH,013H,014H,00AH,00FH,015H,010H
	
	DB	022H,019H,023H,00BH,01BH,01CH,024H,025H
	DB	032H,01DH,027H,028H,029H,033H,02BH,034H
	DB	018H,040H,037H,038H,039H,041H,03AH,042H
	DB	047H,02CH,043H,036H,00CH,044H,034H,01CH
	
	DB	04AH,053H,022H,04CH,04DH,04EH,054H,04FH
	DB	032H,059H,029H,03CH,061H,022H,029H,062H
	DB	058H,01EH,06EH,06FH,054H,00EH,069H,024H
	DB	065H,071H,07BH,07CH,044H,07DH,07EH,076H
	
	DB	08CH,08DH,08EH,08FH,090H,091H,092H,093H
	DB	0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,04BH,038H
	DB	0B2H,0B3H,0B4H,0B5H,0B6H,0AEH,0A9H,0B7H
	DB	0B8H,0BDH,0BEH,083H,0BFH,0B8H,0B8H,0B8H
	
;-------------------------------------------
;	ínè„îwåi(ç∂â∫)
;	patturn)	îwåi#1
;	palette)	5
;	size)		32*9
;-------------------------------------------
field02:
	DB	05DH,05EH,05FH,001H,002H,003H,004H,060H
	DB	061H,005H,062H,063H,064H,065H,066H,060H
	DB	05DH,067H,068H,069H,06AH,06BH,067H,06CH
	DB	06DH,05DH,06EH,06FH,070H,05DH,071H,005H
	
	DB	072H,00CH,00DH,00EH,00FH,010H,011H,012H
	DB	013H,00BH,073H,074H,075H,076H,077H,077H
	DB	078H,077H,064H,079H,07AH,07BH,077H,07CH
	DB	077H,077H,07DH,07EH,07FH,014H,015H,016H
	
	DB	01EH,01FH,020H,021H,022H,023H,024H,025H
	DB	026H,027H,032H,07EH,080H,07BH,081H,082H
	DB	083H,058H,084H,085H,086H,087H,088H,089H
	DB	088H,06CH,080H,08AH,08BH,028H,029H,02AH
	
	DB	062H,033H,034H,035H,036H,037H,038H,039H
	DB	03AH,063H,005H,04AH,088H,050H,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04AH,08CH,03BH,03CH,03DH
	
	DB	064H,082H,08CH,067H,08DH,047H,08EH,057H
	DB	04AH,089H,050H,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,050H,044H,045H,046H
	
	DB	077H,08FH,090H,045H,051H,091H,087H,06CH
	DB	092H,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	
	DB	000H,05CH,07CH,06CH,044H,057H,050H,093H
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	
	DB	000H,000H,094H,064H,088H,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	
	DB	000H,000H,077H,092H,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	DB	04FH,04FH,04FH,04FH,04FH,04FH,04FH,04FH
	
;-------------------------------------------
;	ínè„îwåi(âEâ∫)
;	patturn)	îwåi#1
;	palette)	5
;	size)		8*9
;-------------------------------------------
field03:
	DB	006H,007H,008H,009H,00AH,00BH,077H,060H
	DB	017H,018H,019H,01AH,01BH,01CH,01DH,05DH
	DB	02BH,02CH,02DH,02EH,02FH,030H,031H,032H
	DB	03EH,03FH,040H,033H,041H,042H,043H,077H
	
	DB	047H,048H,049H,04AH,04BH,04CH,04DH,04EH
	DB	050H,044H,051H,052H,053H,054H,055H,000H
	DB	04FH,050H,056H,057H,058H,059H,000H,000H
	DB	04FH,04FH,05AH,05BH,05CH,055H,000H,000H
	
	DB	04FH,04FH,04FH,050H,05CH,054H,000H,000H
	
;-----------------------------------------------
;	ínè„îwåiÇÃëê(ç∂è„)
;	patturn)	îwåi#0
;	palette)	5
;	size)		2*3
;-----------------------------------------------
kusa00:
	dc.w	11100001b*$100+$C0,	11100010b*$100+$5c
	dc.w	11100001b*$100+$C1,	11100001b*$100+$C2
	dc.w	11100001b*$100+$C3,	11100001b*$100+$C4
	
;-----------------------------------------
;	ínè„îwåiÇÃëê(âEè„)
;	patturn)	îwåi#0
;	palette)	5
;	size)		2*4
;-----------------------------------------
kusa01:
	dc.w	11100010b*$100+$55,	11100001b*$100+$CA
	dc.w	11100001b*$100+$EB,	11100001b*$100+$EC
	dc.w	11100001b*$100+$ED,	11100001b*$100+$EE
	dc.w	11100001b*$100+$EF,	11100001b*$100+$F0
	
;-----------------------------------------------
;	ínè„îwåiÇÃëê(ç∂â∫)
;	patturn)	îwåi#0
;	palette)	5
;	size)		32*3
;-----------------------------------------------
kusa02:
	DB	0C5H,0C6H,0C7H,0C8H,0C9H,0C0H,0FCH,0FCH
	DB	0FCH,0FCH,0FCH,0FCH,0FCH,0FCH,0FCH,0FCH
	DB	0FCH,0FCH,0FCH,0FCH,0CAH,0C8H,0C9H,0C0H
	DB	0FCH,0FCH,0FCH,0FCH,0FCH,0FCH,0CAH,0C8H
	
	DB	0CBH,0CCH,0CDH,0CEH,0CFH,0D0H,0D1H,0D2H
	DB	0D3H,0D4H,0D5H,0D6H,0D7H,0D8H,0D9H,0DAH
	DB	0D3H,0D4H,0D5H,0D6H,0CDH,0CEH,0CFH,0D0H
	DB	0D1H,0D2H,0D3H,0D4H,0D5H,0D6H,0CDH,0CEH
	
	DB	0DBH,0DCH,0DDH,0DEH,0DFH,0E0H,0E1H,0E2H
	DB	0E3H,0E4H,0DFH,0E5H,0E6H,0E7H,0E8H,0E9H
	DB	0E3H,0E4H,0DFH,0E5H,0DDH,0DEH,0DFH,0E0H
	DB	0E1H,0EAH,0E3H,0E4H,0DFH,0E5H,0DDH,0DEH
	
;-----------------------------------------
;	ínè„îwåiÇÃëê(âEâ∫)
;	patturn)	îwåi#0
;	palette)	5
;	size)		8*3
;-----------------------------------------
kusa03:
	DB	0F1H,0C0H,0FCH,0FCH,0F2H,0F3H,0F4H,0F5H
	DB	0CFH,0D0H,0D1H,0D2H,0F6H,0F7H,0F8H,0F9H
	DB	0DFH,0E0H,0E1H,0EAH,0E3H,0E4H,0FAH,0FBH
	
;-------------------------------------------
;	â_#0
;	patturn)	îwåi#1
;	palette)	4
;	size)		11*5
;-------------------------------------------
croud0:
	db	000h,000h,000h,0bbh,0bch,0bdh,0beh,0bfh,0c0h,0c1h,000h
	db	000h,0c2h,0c3h,0c4h,0a2h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah
	db	0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0d2h,0d3h,0d4h,0d5h
	db	0d6h,0d7h,0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh,0b1h
	db	000h,0e0h,0e1h,0e2h,0e3h,0e4h,0e5h,0b8h,0b9h,0bah,000h
	
;-------------------------------------------
;	â_#1
;	patturn)	îwåi#1
;	palette)	4
;	size)		12*4
;-------------------------------------------
croud1:
	db	000h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,000h,000h
	db	09fh,0a0h,0a1h,0a2h,0a2h,0a2h,0a2h,0a2h,0a2h,0a3h,0a4h,0a5h
	db	0a6h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,0afh,0b0h,0b1h
	db	000h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,000h,000h
	
;-------------------------------------------
;	â_#2
;	patturn)	îwåi#1
;	palette)	4
;	size)		3*2
;-------------------------------------------
croud2:
	db	0e6h,0e7h,0e8h
	db	0e9h,0eah,0ebh
	
;-----------------------------
;	à‚ê’Ç`(âEâ∫)
;	size)	32*8
;-----------------------------
field10:
	DB	001H,002H,003H,004H,005H,006H,006H,006H
	DB	007H,008H,007H,008H,007H,009H,00AH,009H
	DB	00AH,00BH,00AH,00CH,00DH,00EH,00FH,010H
	DB	011H,006H,012H,013H,014H,015H,016H,00DH
	
	DB	017H,018H,019H,01AH,01BH,018H,019H,01CH
	DB	01BH,018H,019H,01CH,01DH,01EH,01FH,020H
	DB	021H,01FH,022H,023H,021H,01FH,024H,025H
	DB	026H,027H,028H,029H,021H,01FH,023H,02AH
	
	DB	02BH,02CH,02DH,02EH,02BH,02CH,02DH,02EH
	DB	02BH,02CH,02DH,02EH,02BH,02BH,02CH,02EH
	DB	02BH,02CH,02DH,02EH,02BH,02CH,02DH,02EH
	DB	02BH,02CH,02DH,02EH,02BH,02CH,02DH,02EH
	
	DB	02FH,030H,031H,032H,02FH,030H,031H,032H
	DB	02FH,033H,034H,033H,031H,032H,02FH,030H
	DB	031H,032H,02FH,02FH,030H,031H,032H,02FH
	DB	030H,031H,032H,02FH,030H,031H,032H,02FH
	
	
	
	DB	035H,036H,036H,035H,036H,037H,035H,036H
	DB	038H,039H,03AH,03BH,035H,036H,038H,039H
	DB	03BH,03AH,039H,038H,036H,035H,037H,035H
	DB	036H,035H,036H,03AH,035H,036H,035H,036H
	
	DB	03CH,03CH,03CH,03CH,03CH,03CH,03CH,03CH
	DB	03CH,03CH,03CH,03CH,03CH,03CH,03CH,03CH
	DB	03CH,03CH,03CH,03CH,03CH,03CH,03CH,03CH
	DB	03CH,03CH,03CH,03CH,03CH,03CH,03CH,03CH
	
	DB	03DH,03EH,03EH,03DH,03EH,03FH,03DH,03EH
	DB	040H,040H,041H,042H,043H,044H,045H,043H
	DB	042H,041H,040H,040H,03EH,03DH,03FH,03DH
	DB	03EH,03DH,03EH,041H,03DH,03EH,03DH,03EH
	
	DB	04aH,04aH,04aH,04aH,04aH,04aH,04aH,04aH
	DB	04aH,04aH,04aH,04aH,04aH,04aH,04aH,04aH
	DB	04aH,04aH,04aH,04aH,04aH,04aH,04aH,04aH
	DB	04aH,04aH,04aH,04aH,04aH,04aH,04aH,04aH
	
;-----------------------------
;	à‚ê’Ç`(ç∂â∫)
;	size)	8*8
;-----------------------------
field11:
	DB	00AH,04BH,04CH,04DH,04EH,04FH,050H,051H
	DB	052H,053H,054H,055H,056H,057H,058H,01CH
	DB	02BH,059H,05AH,05BH,02BH,02CH,02DH,02EH
	DB	033H,031H,032H,02FH,034H,033H,031H,032H
	
	DB	035H,036H,037H,035H,036H,038H,035H,036H
	DB	03CH,03CH,03CH,03CH,03CH,03CH,03CH,03CH
	DB	03DH,03EH,03FH,03DH,03EH,040H,03DH,03EH
	DB	04aH,04aH,04aH,04aH,04aH,04aH,04aH,04aH
	
;-----------------------------
;	à‚ê’Ç`(âEè„)
;	size)	21*20
;-----------------------------
field12:
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	05EH,05FH,060H,061H,062H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	065H,066H,067H,068H,069H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	065H,066H,06CH,068H,069H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	065H,066H,067H,06FH,069H,000H,000H,000H
	
	
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	071H,072H,067H,06FH,069H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,074H,075H,000H,000H,000H,000H
	dc.b	05EH,05FH,076H,077H,078H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,07AH,07BH,07CH,000H,000H,000H
	dc.b	07DH,07EH,07FH,080H,081H,000H,000H,000H
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,083H,084H,085H,000H,000H,000H
	dc.b	086H,087H,067H,088H,089H,000H,000H,000H
	
	
	
	dc.b	000H,000H,000H,000H,000H
	dc.b	000H,000H,08BH,08CH,08DH,000H,000H,000H
	dc.b	05EH,05FH,060H,061H,062H,000H,000H,000H
	
	dc.b	046H,047H,000H,000H,000H
	dc.b	000H,000H,08FH,090H,091H,000H,000H,000H
	dc.b	065H,066H,06CH,068H,069H,000H,000H,000H
	
	dc.b	06AH,06BH,000H,000H,000H
	dc.b	000H,000H,092H,093H,08DH,000H,000H,000H
	dc.b	071H,072H,067H,06FH,069H,000H,000H,000H
	
	dc.b	094H,064H,000H,000H,000H
	dc.b	000H,000H,095H,08CH,096H,000H,000H,000H
	dc.b	065H,066H,06CH,068H,069H,000H,000H,000H
	
	
	
	dc.b	097H,05DH,000H,000H,000H
	dc.b	000H,000H,083H,098H,099H,000H,000H,000H
	dc.b	071H,072H,067H,06FH,069H,000H,000H,09AH
	
	dc.b	082H,064H,09BH,000H,000H
	dc.b	000H,000H,08BH,09CH,091H,09DH,09EH,000H
	dc.b	05EH,05FH,060H,061H,062H,000H,09FH,0A0H
	
	dc.b	0A1H,06BH,0A2H,0A3H,0A4H
	dc.b	0A5H,000H,092H,093H,08DH,0A6H,0A7H,0A8H
	dc.b	065H,066H,06CH,068H,069H,0A9H,0AAH,0ABH
	
	dc.b	0ACH,0ADH,0AEH,0AFH,0B0H
	dc.b	0B1H,0B2H,095H,08CH,0B3H,0B4H,0B5H,0B6H
	dc.b	071H,072H,067H,06FH,069H,0B7H,0B5H,0B6H
	
	
	
	dc.b	0B8H,0B9H,0BAH,0BBH,0BCH
	dc.b	0BDH,0BEH,0BFH,0C0H,0C1H,0C2H,0C3H,0C4H
	dc.b	0C5H,0C6H,0C7H,0C8H,0C9H,0CAH,0CBH,0CCH
	
	dc.b	0CDH,0CEH,0CFH,0D0H,0CBH
	dc.b	0D1H,0D2H,0D3H,0D4H,0D5H,0D6H,0D7H,0D8H
	dc.b	0D9H,0DAH,0DBH,0DCH,0DDH,0DEH,006H,006H
	
	dc.b	0DFH,0E0H,0E1H,0E2H,0E3H
	dc.b	0E4H,0E5H,0E6H,0E7H,0E8H,0E9H,0EAH,0EBH
	dc.b	0ECH,0EDH,0EEH,0EFH,006H,006H,006H,006H
	
	dc.b	0F0H,0F1H,0F2H,0F3H,0F4H
	dc.b	0F5H,0F6H,0F7H,0F8H,0F9H,0FAH,0FBH,0FCH
	dc.b	0FDH,0FEH,0FFH,0FEH,0FFH,0FEH,0FFH,0FEH
	
;---------------------------
;	à‚ê’Ç`(ç∂è„)
;	size)	19*20
;---------------------------
field13:
	DB	000H,000H,000H,000H,000H,001H,002H,003H
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,008H,009H,00AH
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,00BH,009H,00CH
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,00DH,00EH,00FH
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,010H,011H,012H
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,013H,014H,015H
	DB	004H,005H,016H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,017H,009H,018H
	DB	004H,005H,006H,007H,000H,000H,000H,000H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,019H,01AH,01BH
	DB	01CH,01DH,01EH,01FH,000H,000H,000H,020H
	DB	000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,021H,022H,023H
	DB	024H,025H,026H,01FH,000H,000H,000H,027H
	DB	000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,028H,009H,029H
	DB	02AH,005H,006H,007H,000H,000H,000H,02BH
	DB	000H,020H,000H
	
	DB	000H,000H,000H,000H,000H,017H,009H,018H
	DB	004H,005H,006H,007H,000H,000H,000H,02CH
	DB	000H,027H,000H
	
	DB	000H,000H,000H,000H,000H,013H,014H,015H
	DB	004H,005H,016H,007H,000H,000H,000H,02DH
	DB	000H,02DH,000H
	
	
	
	DB	02EH,000H,000H,000H,000H,010H,011H,012H
	DB	004H,005H,006H,007H,000H,000H,000H,02DH
	DB	000H,02CH,000H
	
	DB	02FH,030H,031H,032H,000H,00DH,00EH,00FH
	DB	004H,005H,006H,007H,000H,000H,000H,033H
	DB	000H,02DH,000H
	
	DB	034H,035H,036H,037H,000H,00BH,009H,00CH
	DB	004H,005H,006H,007H,000H,000H,038H,039H
	DB	000H,02CH,000H
	
	DB	03AH,03BH,03CH,03DH,03EH,008H,009H,00AH
	DB	004H,005H,006H,007H,03FH,040H,041H,042H
	DB	043H,044H,045H
	
	
	
	DB	046H,046H,047H,048H,049H,001H,002H,003H
	DB	004H,005H,006H,007H,04AH,04BH,04CH,04DH
	DB	04EH,04FH,050H
	
	DB	046H,046H,051H,052H,053H,019H,01AH,01BH
	DB	01CH,01DH,01EH,01FH,054H,055H,056H,057H
	DB	058H,059H,05AH
	
	DB	046H,05BH,05CH,05DH,05EH,05FH,060H,061H
	DB	062H,063H,064H,065H,066H,046H,046H,067H
	DB	068H,069H,06AH
	
	DB	06BH,06CH,06DH,06EH,06FH,070H,071H,072H
	DB	073H,074H,075H,076H,046H,046H,046H,046H
	DB	06BH,077H,078H
	
;---------------------------
;	à‚ê’Ça(ç∂)
;	size)	32*12
;---------------------------
field14:
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	
	DB	07AH,07AH,07AH,07AH,07AH,07AH,07AH,07AH
	DB	07AH,07AH,07AH,07AH,07AH,07AH,07AH,07AH
	DB	07AH,07AH,07AH,07AH,07AH,07AH,07AH,07AH
	DB	07AH,07AH,07AH,07AH,07AH,07AH,07AH,07AH
	
	DB	07BH,07BH,07BH,07BH,07BH,07BH,07BH,07BH
	DB	07BH,07BH,07BH,07BH,07BH,07BH,07BH,07BH
	DB	07BH,07BH,07BH,07BH,07BH,07BH,07BH,07BH
	DB	07BH,07BH,07BH,07BH,07BH,07BH,07BH,07BH
	
	DB	07CH,07CH,07CH,07CH,07CH,07CH,07CH,07CH
	DB	07CH,07CH,07CH,07CH,07CH,07CH,07CH,07CH
	DB	07CH,07CH,07CH,07CH,07CH,07CH,07CH,07CH
	DB	07CH,07CH,07CH,07CH,07CH,07CH,07CH,07CH
	
	
	
	DB	07DH,07DH,07DH,07DH,07DH,07DH,07DH,07DH
	DB	07DH,07DH,07DH,07DH,07DH,07DH,07DH,07DH
	DB	07DH,07DH,07DH,07DH,07DH,07DH,07DH,07DH
	DB	07DH,07DH,07DH,07DH,07DH,07DH,07DH,07DH
	
	DB	07EH,07EH,07EH,07EH,07EH,07EH,07EH,07EH
	DB	07EH,07EH,07EH,07EH,07EH,07EH,07EH,07EH
	DB	07EH,07FH,080H,081H,082H,083H,084H,085H
	DB	086H,07EH,07EH,07EH,07EH,07EH,07EH,07EH
	
	DB	087H,087H,087H,087H,087H,087H,087H,087H
	DB	087H,087H,087H,087H,087H,087H,087H,087H
	DB	088H,089H,08AH,08BH,08CH,08DH,08EH,08FH
	DB	090H,091H,087H,087H,087H,087H,087H,087H
	
	DB	092H,092H,092H,092H,092H,092H,092H,092H
	DB	092H,092H,092H,092H,092H,092H,093H,094H
	DB	095H,096H,097H,098H,099H,09AH,09BH,09CH
	DB	09DH,09EH,09FH,0A0H,092H,092H,092H,092H
	
	
	
	DB	0A1H,0A1H,0A1H,0A1H,0A1H,0A1H,0A1H,0A1H
	DB	0A1H,0A1H,0A1H,0A1H,0A2H,0A3H,0A4H,0A5H
	DB	0A6H,0A7H,0A8H,0A9H,0AAH,0ABH,0ACH,0ADH
	DB	0AEH,0AFH,0B0H,0B1H,0B2H,0B3H,0A1H,0A1H
	
	DB	0B4H,0B4H,0B4H,0B4H,0B4H,0B4H,0B4H,0B4H
	DB	0B4H,0B5H,0B6H,0B7H,0B8H,0B9H,0BAH,0BBH
	DB	0BCH,0BDH,0BEH,0BFH,0C0H,0BCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0C1H,0B7H,0B6H
	
	DB	0C2H,0C2H,0C2H,0C2H,0C2H,0C2H,0C3H,0C4H
	DB	0C5H,0C6H,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	
	DB	0C7H,0C8H,0C9H,0CAH,0CBH,0CCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	DB	0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH,0BCH
	
;---------------------------
;	à‚ê’Ça(âE)
;	size)	32*12
;---------------------------
field15:
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	DB	07AH,07AH,07AH,07AH,07AH,07AH,07AH,07AH
	DB	07BH,07BH,07BH,07BH,07BH,07BH,07BH,07BH
	DB	07CH,07CH,07CH,07CH,07CH,07CH,07CH,07CH
	
	DB	07DH,07DH,07DH,07DH,07DH,07DH,07DH,07DH
	DB	07EH,07EH,07EH,07EH,07EH,07EH,07EH,07EH
	DB	087H,087H,087H,087H,087H,087H,087H,087H
	DB	092H,092H,092H,092H,092H,092H,092H,092H
	
	DB	0A1H,0A1H,0A1H,0A1H,0A1H,0A1H,0A1H,0A1H
	DB	0B5H,0B4H,0B4H,0B4H,0B4H,0B4H,0B4H,0B4H
	DB	0C6H,0C5H,0C4H,0C3H,0C2H,0C2H,0C2H,0C2H
	DB	0BCH,0BCH,0BCH,0BCH,0CCH,0CBH,0CAH,0C9H
	
;---------------------------
;	à‚ê’Ça
;	size)	10*3
;---------------------------
field16:
	dc.w	$6ab7,$6ab6,$6ab5,$6ab4,$62b4,$62b4,$62b4,$62b4,$62b4,$62b4
	dc.w	$62bc,$62bc,$6ac6,$6ac5,$6ac4,$6ac3,$62c2,$62c2,$62c2,$62c2
	dc.w	$62bc,$62bc,$62bc,$62bc,$62bc,$62bc,$6acc,$6acb,$6aca,$6ac9
	
;---------------------------------
;	ínè„îwåi#2Ç`ÇÃâE
;	size)	32*15
;---------------------------------
field20:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,001H,002H,000H,000H,000H,000H
	DB	000H,000H,003H,004H,000H,000H,000H,005H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	006H,007H,008H,006H,009H,00AH,00BH,00CH
	DB	00DH,00EH,00FH,010H,011H,012H,013H,009H
	DB	00AH,014H,015H,016H,017H,007H,008H,006H
	DB	009H,018H,019H,01AH,00CH,00DH,01BH,00AH
	
	DB	01CH,01DH,01EH,01FH,020H,021H,022H,023H
	DB	024H,025H,026H,027H,028H,029H,02AH,02BH
	DB	02CH,02DH,02EH,02FH,030H,031H,032H,033H
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	
	
	
	DB	03CH,03DH,03EH,03FH,040H,041H,042H,043H
	DB	044H,045H,046H,047H,048H,049H,04AH,04BH
	DB	04CH,04DH,04EH,04FH,050H,051H,052H,053H
	DB	054H,055H,056H,057H,058H,059H,05AH,05BH
	
	DB	05CH,05DH,05EH,05DH,05FH,060H,061H,062H
	DB	063H,064H,065H,066H,067H,068H,062H,061H
	DB	069H,06AH,06BH,06CH,06DH,06EH,06FH,070H
	DB	071H,072H,073H,074H,075H,076H,077H,078H
	
	DB	079H,07AH,079H,079H,079H,07BH,079H,07BH
	DB	079H,07CH,07DH,07EH,07FH,07BH,079H,079H
	DB	079H,080H,081H,082H,083H,079H,079H,079H
	DB	084H,085H,086H,087H,088H,089H,08AH,08BH
	
	DB	079H,08CH,079H,08CH,08DH,08EH,08DH,08EH
	DB	079H,08CH,079H,08CH,079H,08CH,079H,08CH
	DB	079H,08FH,090H,091H,092H,08CH,08CH,079H
	DB	08CH,093H,094H,095H,096H,097H,098H,099H
	
	
	
	DB	08DH,08EH,08DH,08EH,09AH,09BH,09CH,09DH
	DB	09EH,08EH,08DH,07AH,08DH,08EH,08DH,08EH
	DB	08DH,08EH,08DH,08EH,08DH,08EH,08DH,08EH
	DB	08DH,08EH,09FH,0A0H,0A1H,0A2H,0A3H,0A4H
	
	DB	0A5H,0A6H,0A5H,0A6H,0A7H,0A8H,0A9H,0AAH
	DB	08DH,0A6H,0A5H,0A6H,0ABH,0A6H,0ABH,0A6H
	DB	0ACH,0A6H,0ABH,0A6H,0ABH,0ACH,0ABH,0A6H
	DB	0ABH,0A6H,0ABH,0A6H,0ADH,0AEH,0AFH,0B0H
	
	DB	07AH,0B1H,0B2H,0B2H,0B3H,0B1H,0B1H,0B2H
	DB	0B3H,0B1H,0B2H,0B3H,0B1H,0B1H,0B2H,0B3H
	DB	0B1H,07AH,0B2H,0B1H,0B3H,0B1H,0B2H,0B4H
	DB	0B3H,0B5H,0B2H,0B1H,08CH,079H,0B3H,0B1H
	
	DB	0B6H,0B7H,0B8H,0B8H,0B6H,07AH,0B7H,0B6H
	DB	0B8H,0B6H,0B8H,0B6H,07AH,0B7H,0B8H,0B6H
	DB	0B7H,0B7H,0B8H,0B6H,0B7H,0B8H,0B7H,0B9H
	DB	0B6H,0B7H,0B9H,0B6H,0BAH,0BBH,0B6H,0B7H
	
	
	
	DB	0BCH,0BDH,0BDH,0BEH,0BFH,0BDH,0BCH,0BDH
	DB	0BDH,0BCH,0BDH,0BDH,0BCH,0BDH,0BDH,0BEH
	DB	0C0H,0BDH,0BCH,0BDH,0BDH,0BCH,0BDH,0BDH
	DB	0BCH,0BDH,0BDH,0BCH,0C1H,0C2H,0BCH,0C3H
	
	DB	0C4H,0C5H,0C6H,0C3H,0C5H,0C6H,0C4H,0C5H
	DB	0C6H,0C4H,0C5H,0C6H,0B5H,0C5H,0C6H,0C4H
	DB	0C7H,0C6H,0C4H,0C5H,0C6H,0C4H,0B5H,0C6H
	DB	0C8H,0C9H,0CAH,0C4H,0C5H,0C6H,0C4H,0C5H
	
	DB	0CBH,0CCH,0CDH,0CBH,0CCH,0CDH,0CBH,0CCH
	DB	0C8H,0C9H,0CAH,0CDH,0CBH,0CCH,0CDH,0CBH
	DB	0CCH,0CDH,0B5H,0CCH,0CDH,0CBH,0CCH,0CDH
	DB	0CEH,0CFH,0D0H,0CBH,0CCH,0CDH,0CBH,0CCH
	
	DB	0D1H,0D2H,0D3H,0D4H,0D0H,0D5H,0D1H,0D2H
	DB	0CEH,0CFH,0D0H,0D5H,0D1H,0D2H,0D3H,0D4H
	DB	0C3H,0D5H,0D1H,0D2H,0B5H,0D4H,0D0H,0D5H
	DB	0D1H,0D2H,0D3H,0D4H,0D0H,0D5H,0D1H,07AH
	
;--------------------------------
;	ínè„îwåi#2Ç`ÇÃç∂
;	size)	8*14
;--------------------------------
field21:
	DB	013H,009H,00AH,00BH,013H,009H,007H,008H
	DB	01EH,01CH,0D6H,0D7H,0D8H,01CH,0D9H,0DAH
	DB	0DBH,0DBH,0DCH,0DDH,0DEH,0DFH,0E0H,0E1H
	DB	0E2H,0E3H,0E4H,0E2H,0E3H,0E4H,0E2H,0E3H
	
	DB	079H,079H,079H,079H,079H,079H,079H,079H
	DB	079H,079H,08CH,079H,079H,079H,08CH,079H
	DB	08DH,08DH,08EH,08DH,08DH,08DH,08EH,08DH
	DB	0A5H,0A5H,0A6H,0A5H,0A5H,0A5H,0A6H,0A5H
	
	DB	0B2H,0B3H,0B1H,0B2H,0B2H,07AH,0B1H,0B2H
	DB	0B8H,07AH,0B7H,0B8H,0B8H,0B6H,0B7H,0B8H
	DB	0BDH,0BCH,0BDH,0BDH,0BDH,0BCH,0BDH,0BDH
	DB	0C6H,0C6H,0C4H,0C5H,0BEH,0C0H,0C5H,0C6H
	
	DB	0CDH,0CDH,0CBH,0CCH,0C4H,0C7H,0CCH,0CDH
	DB	0D3H,0D3H,0B5H,0D2H,0D3H,0D1H,0D2H,0D3H
	
;---------------------------------
;	ínè„îwåi#2ÇaÇÃâE
;	size)	32*14
;---------------------------------
field22:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	009H,00AH,00BH,00CH,00DH,001H,002H,003H
	DB	004H,005H,006H,007H,008H,009H,00AH,00BH
	DB	00CH,00DH,001H,002H,003H,004H,005H,006H
	
	DB	00EH,00FH,010H,011H,012H,013H,014H,015H
	DB	016H,017H,018H,019H,01AH,00EH,00FH,010H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	019H,01AH,00EH,00FH,010H,011H,012H,013H
	
	DB	01BH,01CH,01DH,01EH,01FH,020H,021H,022H
	DB	023H,024H,025H,026H,027H,01BH,01CH,01DH
	DB	01EH,01FH,020H,021H,022H,023H,024H,025H
	DB	026H,027H,01BH,01CH,01DH,01EH,01FH,020H
	
	DB	028H,029H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,034H,028H,029H,02AH
	DB	02BH,02CH,02DH,02EH,02FH,030H,031H,032H
	DB	033H,034H,028H,029H,02AH,02BH,02CH,02DH
	
	
	
	DB	035H,036H,037H,038H,039H,03AH,03BH,03CH
	DB	03DH,03EH,03FH,040H,041H,035H,036H,037H
	DB	038H,039H,03AH,03BH,03CH,03DH,03EH,03FH
	DB	040H,041H,035H,036H,037H,038H,039H,03AH
	
	DB	042H,043H,044H,045H,046H,047H,048H,049H
	DB	04AH,04BH,04CH,04DH,04EH,042H,043H,044H
	DB	045H,046H,047H,048H,049H,04AH,04BH,04CH
	DB	04DH,04EH,042H,043H,044H,045H,046H,047H
	
	DB	04FH,050H,051H,052H,053H,054H,055H,056H
	DB	057H,058H,059H,05AH,05BH,04FH,050H,051H
	DB	052H,053H,054H,055H,056H,057H,058H,059H
	DB	05AH,05BH,04FH,050H,051H,052H,053H,054H
	
	DB	066H,05DH,05EH,05FH,060H,061H,062H,063H
	DB	064H,065H,066H,05DH,05EH,05FH,060H,061H
	DB	062H,063H,064H,065H,066H,05DH,05EH,05FH
	DB	060H,061H,062H,063H,064H,065H,066H,05DH
	
	
	
	DB	05cH,067H,068H,069H,06AH,06BH,06CH,06DH
	DB	06EH,06FH,05cH,067H,068H,069H,06AH,06BH
	DB	06CH,06DH,06EH,06FH,05cH,067H,068H,069H
	DB	06AH,06BH,06CH,06DH,06EH,06FH,05cH,067H
	
	DB	070H,071H,072H,073H,074H,075H,076H,077H
	DB	078H,079H,070H,071H,072H,073H,074H,075H
	DB	076H,077H,078H,079H,070H,071H,072H,073H
	DB	074H,075H,076H,077H,078H,079H,070H,071H
	
	DB	07AH,07BH,07CH,07DH,07EH,07FH,080H,081H
	DB	082H,083H,07AH,07BH,07CH,07DH,07EH,07FH
	DB	080H,081H,082H,083H,07AH,07BH,07CH,07DH
	DB	07EH,07FH,080H,081H,082H,083H,07AH,07BH
	
	DB	092H,085H,086H,087H,088H,089H,08AH,08BH
	DB	08CH,08DH,08EH,08FH,090H,091H,092H,085H
	DB	086H,087H,088H,089H,08AH,08BH,08CH,08DH
	DB	08EH,08FH,090H,091H,092H,085H,086H,087H
	
	
	
	DB	084H,093H,094H,095H,096H,097H,098H,099H
	DB	09AH,09BH,09CH,099H,09DH,09BH,084H,093H
	DB	094H,095H,096H,097H,098H,099H,09AH,09BH
	DB	09CH,099H,09DH,09BH,084H,093H,094H,095H
	
	DB	09EH,09FH,0A0H,0A1H,0A2H,0A3H,0A4H,0A5H
	DB	0A6H,0A7H,0A8H,0A9H,0AAH,0ABH,09EH,09FH
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	DB	0A8H,0A9H,0AAH,0ABH,09EH,09FH,0A0H,0A1H
	
;--------------------------------
;	ínè„îwåi#2ÇaÇÃç∂
;	size)	8*14
;--------------------------------
field23:
	DB	006H,007H,008H,009H,00AH,00BH,00CH,00DH
	DB	013H,014H,015H,016H,017H,018H,019H,01AH
	DB	020H,021H,022H,023H,024H,025H,026H,027H
	DB	02DH,02EH,02FH,030H,031H,032H,033H,034H
	
	DB	03AH,03BH,03CH,03DH,03EH,03FH,040H,041H
	DB	047H,048H,049H,04AH,04BH,04CH,04DH,04EH
	DB	054H,055H,056H,057H,058H,059H,05AH,05BH
	DB	05EH,05FH,060H,061H,062H,063H,064H,065H
	
	DB	068H,069H,06AH,06BH,06CH,06DH,06EH,06FH
	DB	072H,073H,074H,075H,076H,077H,078H,079H
	DB	07CH,07DH,07EH,07FH,080H,081H,082H,083H
	DB	08AH,08BH,08CH,08DH,08EH,08FH,090H,091H
	
	DB	098H,099H,09AH,09BH,09CH,099H,09DH,09BH
	DB	0A4H,0A5H,0A6H,0A7H,0A8H,0A9H,0AAH,0ABH
	
;----------------------------------
;	ÉQÅ[ÉÄÉIÅ[ÉoÅ[(ç∂è„)
;	size)	32*(18-6)
;----------------------------------
over00:
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,002H,003H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,004H,001H,001H,001H,001H
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	005H,006H,007H,008H,009H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,00AH,00BH,00CH
	DB	00DH,00EH,00FH,010H,011H,012H,001H,001H
	
	
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	013H,014H,015H,016H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,017H,018H,019H
	DB	01AH,01BH,01CH,01DH,01EH,01FH,020H,001H
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	021H,022H,023H,024H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,025H,026H,027H,028H
	DB	029H,02AH,02BH,02CH,02DH,02EH,02FH,001H
	
	DB	035H,036H,037H,038H,030H,031H,032H,033H
	DB	034H,035H,036H,037H,038H,030H,031H,039H
	DB	03AH,03BH,03CH,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,046H,047H,048H,049H
	
	DB	051H,052H,053H,054H,04CH,04DH,04EH,04FH
	DB	050H,051H,052H,053H,054H,04CH,04DH,055H
	DB	056H,057H,058H,059H,05AH,05BH,05CH,05DH
	DB	05EH,05FH,060H,061H,062H,063H,064H,065H
	
	
	
	DB	06CH,06DH,06EH,06FH,068H,068H,069H,06AH
	DB	06BH,06CH,06DH,06EH,06FH,068H,068H,068H
	DB	070H,071H,072H,073H,074H,075H,076H,077H
	DB	078H,079H,07AH,07BH,07CH,07DH,07EH,068H
	
	DB	068H,068H,080H,068H,068H,068H,068H,068H
	DB	068H,068H,068H,080H,068H,068H,081H,082H
	DB	083H,084H,085H,086H,087H,088H,089H,08AH
	DB	08BH,08CH,08DH,08EH,08FH,090H,068H,091H
	
	DB	068H,068H,068H,068H,068H,068H,068H,068H
	DB	068H,068H,068H,068H,068H,095H,096H,097H
	DB	098H,099H,09AH,09BH,09CH,09DH,09EH,09FH
	DB	0A0H,0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H
	
	DB	068H,068H,068H,068H,068H,068H,0ACH,0ADH
	DB	0AEH,0AFH,068H,068H,068H,0B0H,0B1H,0B2H
	DB	0B3H,0B4H,0B5H,0B6H,0B7H,0B8H,0B9H,0BAH
	DB	0BBH,0BCH,0BDH,0BEH,0BFH,0C0H,0C1H,0C2H
	
	
	
	DB	068H,068H,068H,068H,068H,0C7H,0C8H,0C9H
	DB	0CAH,0CBH,068H,068H,068H,0CCH,0CDH,0CEH
	DB	0CFH,0D0H,0D1H,0D2H,0D3H,0D4H,0D5H,0D6H
	DB	0D7H,0D8H,0D9H,0DAH,0DBH,0DCH,0DDH,0DEH
	
	DB	068H,068H,068H,068H,068H,0E3H,0E4H,0E5H
	DB	0E6H,0E7H,0E8H,068H,0E9H,0EAH,0EBH,0ECH
	DB	0EDH,0EEH,0EFH,0F0H,0F1H,0F2H,0F3H,0F4H
	DB	0F5H,0F6H,0F7H,0F8H,0F9H,0FAH,0FBH,0FCH
	
;----------------------------------
;	ÉQÅ[ÉÄÉIÅ[ÉoÅ[(âEè„)
;	size)	8*(18-10)
;----------------------------------
over01:
	DB	04AH,04BH,032H,033H,034H,035H,036H,037H
	DB	066H,067H,04EH,04FH,050H,051H,052H,053H
	
	DB	068H,07FH,069H,06AH,06BH,06CH,06DH,06EH
	DB	092H,093H,094H,068H,068H,068H,068H,080H
	DB	0A8H,0A9H,0AAH,0ABH,068H,068H,068H,068H
	DB	0C3H,0C4H,0C5H,0C6H,068H,068H,068H,068H
	
	DB	0DFH,0E0H,0E1H,0E2H,068H,068H,068H,068H
	DB	0FDH,0FEH,0FFH,068H,068H,068H,068H,068H
	
;----------------------------------
;	ÉQÅ[ÉÄÉIÅ[ÉoÅ[(ç∂â∫)
;	size)	32*6
;----------------------------------
over02:
	DB	001H,001H,001H,001H,001H,002H,003H,004H
	DB	005H,006H,007H,001H,008H,009H,00AH,00BH
	DB	00CH,00DH,001H,00EH,00FH,010H,011H,012H
	DB	013H,014H,015H,016H,017H,018H,019H,01AH
	
	DB	001H,001H,001H,001H,001H,001H,01EH,01FH
	DB	020H,021H,022H,023H,024H,025H,001H,026H
	DB	027H,028H,029H,02AH,02BH,02CH,02DH,02EH
	DB	02FH,030H,031H,032H,033H,034H,035H,036H
	
	DB	001H,001H,001H,001H,001H,001H,001H,03AH
	DB	03BH,03CH,03DH,03EH,001H,03FH,040H,041H
	DB	042H,043H,044H,001H,045H,046H,047H,048H
	DB	049H,04AH,04BH,04CH,04DH,04EH,001H,01EH
	
	DB	001H,001H,001H,001H,001H,001H,001H,04FH
	DB	050H,051H,052H,053H,001H,001H,054H,042H
	DB	042H,055H,056H,001H,001H,001H,001H,001H
	DB	001H,001H,057H,058H,059H,05AH,001H,001H
	
	
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	01EH,01EH,001H,001H,001H,001H,05BH,05CH
	DB	05DH,05EH,05FH,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
;----------------------------------
;	ÉQÅ[ÉÄÉIÅ[ÉoÅ[(âEâ∫)
;	size)	8*6
;----------------------------------
over03:
	DB	01BH,01CH,01DH,001H,001H,001H,001H,001H
	DB	037H,038H,039H,001H,001H,001H,001H,001H
	DB	01EH,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
;--------------------------------------------
;	ÉâÉìÉLÉìÉOï\é¶âÊñ ÇÃÉåÉCÉAÉEÉg
;--------------------------------------------
lanking00:
	DB	060H,04DH,088H,089H,08AH,08BH,08CH,001H
	DB	08DH,041H,08EH,08FH,081H,082H,083H,084H
	DB	085H,086H,020H,087H,060H,04DH,088H,089H
	DB	08AH,08BH,08CH,001H,08DH,041H,08EH,08FH
	
	DB	080H,06DH,09AH,09BH,09CH,0CAH,0CBH,021H
	DB	0CCH,061H,0CDH,0CEH,090H,0A5H,0A6H,0A7H
	DB	0C8H,0C9H,040H,02DH,080H,06DH,09AH,09BH
	DB	09CH,0CAH,0CBH,021H,0CCH,061H,0CDH,0CEH
	
	DB	089H,08AH,08BH,08CH,001H,002H,003H,004H
	DB	005H,006H,007H,008H,009H,00AH,00BH,00CH
	DB	00DH,00EH,00FH,010H,011H,012H,013H,014H
	DB	015H,016H,017H,018H,019H,01AH,01BH,01CH
	
	DB	09BH,09CH,0CAH,0CBH,021H,022H,023H,024H
	DB	025H,026H,027H,028H,029H,02AH,02BH,02CH
	DB	02DH,02EH,02FH,030H,031H,032H,033H,034H
	DB	035H,036H,037H,038H,039H,03AH,03BH,03CH
	
	
	
	DB	08BH,08CH,001H,08DH,041H,042H,043H,044H
	DB	045H,046H,047H,048H,049H,04AH,04BH,04CH
	DB	04DH,04EH,04FH,050H,051H,052H,053H,054H
	DB	055H,056H,057H,058H,059H,05AH,05BH,05CH
	
	DB	0CAH,0CBH,021H,0CCH,061H,062H,063H,064H
	DB	065H,066H,067H,068H,069H,06AH,06BH,06CH
	DB	06DH,06EH,06FH,070H,071H,072H,073H,074H
	DB	075H,076H,077H,078H,079H,07AH,07BH,07CH
	
	DB	08DH,041H,08EH,08FH,081H,082H,083H,084H
	DB	085H,086H,020H,087H,060H,04DH,088H,089H
	DB	08AH,08BH,08CH,001H,08DH,041H,08EH,08FH
	DB	081H,082H,083H,084H,085H,086H,020H,087H
	
	DB	0CCH,061H,0CDH,0CEH,090H,091H,092H,093H
	DB	094H,095H,096H,097H,098H,099H,09AH,09BH
	DB	09CH,09DH,09EH,09FH,0A0H,0A1H,0A2H,0A3H
	DB	0A4H,0A5H,0A6H,0A7H,0A8H,0A9H,0AAH,0ABH
	
	
	
	DB	08EH,08FH,081H,082H,083H,0B0H,0B1H,0B2H
	DB	0B3H,0B4H,0B5H,0B6H,0B7H,089H,08AH,08BH
	DB	08CH,0B8H,0B9H,0BAH,0BBH,0BCH,0BDH,0BEH
	DB	0BFH,084H,085H,086H,0C0H,0C1H,0C2H,0C3H
	
	DB	0CDH,0CEH,090H,0A5H,0A6H,0A7H,0C8H,0C9H
	DB	040H,02DH,080H,06DH,09AH,09BH,09CH,0CAH
	DB	0CBH,021H,0CCH,061H,0CDH,0CEH,090H,0A5H
	DB	0A6H,0A7H,0C8H,0C9H,040H,02DH,080H,06DH
	
	DB	082H,083H,084H,085H,0CFH,0D0H,087H,060H
	DB	04DH,088H,089H,08AH,08BH,08CH,001H,08DH
	DB	041H,08EH,08FH,081H,082H,083H,084H,085H
	DB	086H,020H,087H,060H,04DH,088H,089H,08AH
	
	DB	0A5H,0A6H,0A7H,0C8H,0D1H,0D2H,02DH,080H
	DB	06DH,09AH,09BH,09CH,0CAH,0CBH,021H,0CCH
	DB	061H,0CDH,0CEH,090H,0A5H,0A6H,0A7H,0C8H
	DB	0C9H,040H,02DH,080H,06DH,09AH,09BH,09CH
	
	
	
	DB	084H,085H,086H,020H,087H,060H,04DH,088H
	DB	089H,08AH,08BH,08CH,001H,08DH,041H,08EH
	DB	08FH,081H,082H,083H,084H,085H,086H,020H
	DB	087H,060H,04DH,088H,089H,08AH,08BH,08CH
	
	DB	0A7H,0C8H,0C9H,040H,0D3H,0D4H,06DH,09AH
	DB	09BH,09CH,0CAH,0CBH,021H,0CCH,061H,0CDH
	DB	0CEH,090H,0A5H,0A6H,0A7H,0C8H,0C9H,040H
	DB	02DH,080H,06DH,09AH,09BH,09CH,0CAH,0CBH
	
	DB	020H,087H,060H,04DH,0D5H,0D6H,08AH,08BH
	DB	08CH,001H,08DH,041H,08EH,08FH,081H,082H
	DB	083H,084H,085H,086H,020H,087H,060H,04DH
	DB	088H,089H,08AH,08BH,08CH,001H,08DH,087H
	
	DB	040H,02DH,080H,06DH,09AH,09BH,09CH,0CAH
	DB	0CBH,021H,0CCH,061H,0CDH,0CEH,090H,0A5H
	DB	0A6H,0A7H,0C8H,0C9H,040H,02DH,080H,06DH
	DB	09AH,09BH,09CH,0CAH,0CBH,021H,0CCH,02DH
	
	DB	060H,04DH,088H,089H,0D7H,0D8H,08CH,001H
	DB	08DH,041H,08EH,08FH,081H,082H,083H,084H
	DB	085H,086H,020H,087H,060H,04DH,088H,089H
	DB	08AH,08BH,08CH,001H,08DH,087H,060H,04DH
	
	DB	080H,06DH,09AH,09BH,0D9H,0DAH,0CBH,021H
	DB	0CCH,061H,0CDH,0CEH,090H,0A5H,0A6H,0A7H
	DB	0C8H,0C9H,040H,02DH,080H,06DH,09AH,09BH
	DB	09CH,0CAH,0CBH,021H,0CCH,02DH,080H,06DH
	
	DB	089H,08AH,08BH,08CH,001H,08DH,041H,08EH
	DB	08FH,081H,082H,083H,084H,085H,086H,020H
	DB	087H,060H,04DH,088H,089H,08AH,08BH,08CH
	DB	001H,08DH,087H,060H,04DH,088H,089H,08AH
	
	DB	09BH,09CH,0CAH,0CBH,0DBH,0DCH,061H,0CDH
	DB	0CEH,090H,0A5H,0A6H,0A7H,0C8H,0C9H,040H
	DB	02DH,080H,06DH,09AH,09BH,09CH,0CAH,0CBH
	DB	021H,0CCH,02DH,080H,06DH,09AH,09BH,09CH
	
	DB	08BH,08CH,001H,08DH,0DDH,0DEH,08FH,081H
	DB	082H,083H,084H,085H,086H,020H,087H,060H
	DB	04DH,088H,089H,08AH,08BH,08CH,001H,08DH
	DB	087H,060H,04DH,088H,089H,08AH,08BH,08CH
	
	DB	0CAH,0CBH,021H,0CCH,02DH,080H,0CEH,090H
	DB	0A5H,0A6H,0A7H,0C8H,0C9H,040H,02DH,080H
	DB	06DH,09AH,09BH,09CH,0CAH,0CBH,021H,0CCH
	DB	02DH,080H,06DH,09AH,09BH,09CH,0CAH,0CBH
	
	
	
	DB	08DH,041H,08EH,08FH,0DFH,0E0H,083H,084H
	DB	085H,086H,020H,087H,060H,04DH,088H,089H
	DB	08AH,08BH,08CH,001H,08DH,087H,060H,04DH
	DB	088H,089H,08AH,08BH,08CH,001H,08DH,087H
	
	DB	0CCH,061H,0CDH,0CEH,0E1H,0E2H,0A6H,0A7H
	DB	0C8H,0C9H,040H,02DH,080H,06DH,09AH,09BH
	DB	09CH,0CAH,0CBH,021H,0CCH,02DH,080H,06DH
	DB	09AH,09BH,09CH,0CAH,0CBH,021H,0CCH,02DH
	
	DB	08EH,08FH,081H,082H,083H,084H,085H,086H
	DB	020H,087H,060H,04DH,088H,089H,08AH,08BH
	DB	08CH,001H,08DH,087H,060H,04DH,088H,089H
	DB	08AH,08BH,08CH,001H,08DH,087H,060H,04DH
	
	DB	0CDH,0CEH,090H,0A5H,0A6H,0A7H,0C8H,0C9H
	DB	040H,02DH,080H,06DH,09AH,09BH,09CH,0CAH
	DB	0CBH,021H,0CCH,02DH,080H,06DH,09AH,09BH
	DB	09CH,0CAH,0CBH,021H,0CCH,02DH,080H,06DH
	
	DB	082H,083H,08BH,085H,086H,020H,087H,060H
	DB	04DH,088H,089H,08AH,08BH,08CH,001H,08DH
	DB	087H,060H,04DH,088H,089H,08AH,08BH,08CH
	DB	001H,08DH,087H,060H,04DH,088H,089H,08AH
	
	DB	0A5H,0A6H,0CAH,0C8H,0C9H,040H,02DH,080H
	DB	06DH,09AH,09BH,09CH,0CAH,0CBH,021H,0CCH
	DB	02DH,080H,06DH,09AH,09BH,09CH,0CAH,0CBH
	DB	021H,0CCH,02DH,080H,06DH,09AH,09BH,09CH
	
	
lanking01:
	DB	081H,082H,083H,084H,085H,086H,020H,087H
	DB	090H,0A5H,0A6H,0A7H,0C8H,0C9H,040H,02DH
	DB	01DH,01EH,01FH,020H,087H,060H,04DH,088H
	DB	03DH,03EH,03FH,040H,02DH,080H,06DH,09AH
	
	DB	05DH,05EH,05FH,060H,04DH,088H,089H,08AH
	DB	07DH,07EH,07FH,080H,06DH,09AH,09BH,09CH
	DB	060H,04DH,088H,089H,08AH,08BH,08CH,001H
	DB	0ACH,0ADH,0AEH,0AFH,09CH,0CAH,0CBH,021H
	
	DB	0C4H,0C5H,0C6H,0C7H,08CH,001H,08DH,087H
	DB	09AH,09BH,09CH,0CAH,0CBH,021H,0CCH,02DH
	DB	08BH,08CH,001H,08DH,087H,060H,04DH,088H
	DB	0CAH,0CBH,021H,0CCH,02DH,080H,06DH,09AH
	
	DB	001H,08DH,087H,060H,04DH,088H,089H,08AH
	DB	021H,0CCH,02DH,080H,06DH,09AH,09BH,09CH
	
	DB	060H,04DH,088H,089H,08AH,08BH,08CH,001H
	DB	080H,06DH,09AH,09BH,09CH,0CAH,0CBH,021H
	DB	088H,089H,08AH,08BH,08CH,001H,08DH,087H
	DB	09AH,09BH,09CH,0CAH,0CBH,021H,0CCH,02DH
	
	DB	08BH,08CH,001H,08DH,087H,060H,04DH,088H
	DB	0CAH,0CBH,021H,0CCH,02DH,080H,06DH,09AH
	DB	001H,08DH,041H,08EH,04DH,088H,089H,08AH
	DB	021H,0CCH,061H,0CDH,06DH,09AH,09BH,09CH
	
	DB	060H,04DH,088H,089H,08AH,08BH,08CH,001H
	DB	080H,06DH,09AH,09BH,09CH,0CAH,0CBH,021H
	DB	088H,089H,08AH,08BH,08CH,001H,08DH,087H
	DB	09AH,09BH,09CH,0CAH,0CBH,021H,0CCH,02DH
	
	DB	08BH,08CH,001H,08DH,087H,060H,04DH,088H
	DB	0CAH,0CBH,021H,0CCH,02DH,080H,06DH,09AH
	
lanking02:
	dc.b	$86,	$20
	dc.b	$c9,	$40
	
	dc.b	$87,	$60
	dc.b	$2d,	$80
	
	dc.b	$88,	$89
	dc.b	$9a,	$9b
	
	dc.b	$8a,	$8b
	dc.b	$9c,	$ca
	
	dc.b	$01,	$8d
	dc.b	$21,	$cc
	
	dc.b	$41,	$8e
	dc.b	$61,	$cd
	
	dc.b	$81,	$82
	dc.b	$90,	$a5
	
;---------------------------
;	ÉGÉìÉfÉBÉìÉO
;---------------------------
	
;------------------------------------------------ aruru#0 ;
ending00:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,001H,002H,003H,004H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,005H
	DB	006H,007H,008H,009H,00AH,00BH,00CH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,00DH,00EH,00FH
	DB	010H,011H,012H,013H,014H,015H,016H,017H
	DB	018H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,019H,01AH,01BH,01CH,01DH,01EH
	DB	01FH,020H,021H,022H,023H,024H,025H,026H
	DB	027H,028H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,029H,02AH,02BH,02CH,02DH,02EH
	DB	02FH,030H,031H,032H,033H,034H,035H,036H
	DB	037H,038H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,039H,03AH,03BH,03CH,03DH,03EH
	DB	03FH,040H,041H,042H,043H,044H,045H,046H
	DB	047H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,048H,049H,04AH,04BH,04CH,04DH
	DB	04EH,04FH,050H,051H,052H,053H,054H,055H
	DB	056H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,057H,058H,059H,05AH,05BH
	DB	05CH,05DH,05EH,05FH,060H,061H,062H,063H
	DB	064H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,065H,066H,067H,068H,069H,06AH
	DB	06BH,06CH,06DH,06EH,06FH,070H,071H,072H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,073H,074H,075H,076H,077H,078H
	DB	079H,07AH,07BH,07CH,07DH,07EH,07FH,080H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,081H,082H,083H,084H,085H,086H
	DB	087H,088H,089H,08AH,08BH,08CH,08DH,08EH
	DB	08FH,090H,000H,000H,091H,092H,093H,094H
	
	DB	000H,000H,000H,095H,096H,097H,098H,099H
	DB	09AH,09BH,09CH,09DH,09EH,09FH,0A0H,0A1H
	DB	0A2H,0A3H,0A4H,000H,0A5H,0A6H,0A7H,0A8H
	
	DB	000H,000H,000H,0A9H,0AAH,0ABH,0ACH,0ADH
	DB	0AEH,0AFH,0B0H,0B1H,0B2H,0B3H,0B4H,0B5H
	DB	0B6H,0B7H,0B8H,000H,0B9H,0BAH,05EH,0BBH
	
	DB	000H,000H,000H,000H,0BCH,0BDH,05EH,0BEH
	DB	0BFH,0C0H,0C1H,0C2H,0C3H,0C4H,0C5H,0C6H
	DB	0C7H,09CH,0C8H,0C9H,0CAH,0CBH,0CCH,0CDH
	
	
	
	DB	000H,000H,000H,000H,0CEH,0CFH,0D0H,0D1H
	DB	0D2H,0D3H,0C0H,0C0H,0D4H,0D5H,0D6H,0D7H
	DB	0D8H,09CH,0D9H,0DAH,0DBH,0DCH,0DDH,000H
	
	DB	000H,000H,000H,000H,0DEH,0DFH,0E0H,0E1H
	DB	0E2H,0E3H,0C0H,0E4H,0E5H,0E6H,0E7H,0E8H
	DB	0E9H,0EAH,0EBH,0ECH,0EDH,0EEH,0EFH,000H
	
;------------------------------------------------ aruru#1 ;
ending01:
	DB	000H,000H,000H,000H,001H,002H,003H,004H
	DB	005H,006H,007H,008H,009H,00AH,00BH,00CH
	DB	00DH,000H,00EH,00FH,010H,011H,000H,000H
	
	DB	000H,000H,000H,000H,000H,012H,013H,014H
	DB	015H,016H,017H,018H,019H,01AH,01BH,01CH
	DB	01DH,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,01EH
	DB	01FH,020H,021H,022H,023H,024H,025H,026H
	DB	027H,028H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,029H,02AH
	DB	02BH,02CH,02DH,02EH,02FH,030H,031H,032H
	DB	033H,034H,035H,000H,000H,000H,000H,000H
	
;------------------------------------------------ ëæóz ;
ending03:
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,00FH,0C5H,0C6H,0C7H,0C8H,0C9H,0CAH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	
	DB	0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	DB	0D4H,0D5H,0D6H,0D7H,0D8H,0D8H,0D9H,0DAH
	DB	0DBH,0DCH,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	DB	0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	
	DB	0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DEH
	DB	0DFH,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H
	DB	0E0H,0E1H,0E2H,0DDH,0DDH,0DDH,0DDH,0DDH
	DB	0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH
	
	DB	0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E4H
	DB	0E5H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H
	DB	0D8H,0E0H,0E6H,0E3H,0E3H,0E3H,0E3H,0E3H
	DB	0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H
	
;------------------------------------------------ â_ ;
ending02:
	DB	0C0H,0C1H,0C2H,0C3H,0C4H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,0CBH
	DB	0CCH,0CDH,0CEH,0CFH,0D0H,0D1H,0D2H,00FH
	
;------------------------------------------------ ëæózÇ∆â_ ;
ending04:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	009H,00AH,00BH,00CH,00DH,00EH,00FH,00FH
	DB	00FH,00FH,010H,011H,012H,013H,014H,015H
	DB	016H,017H,018H,019H,01AH,01BH,01CH,01DH
	
	DB	01EH,01FH,020H,021H,022H,023H,024H,025H
	DB	026H,027H,028H,029H,00FH,00FH,00FH,00FH
	DB	00FH,00FH,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,034H,035H,036H,037H
	
	
	
	DB	038H,039H,03AH,03BH,03CH,03DH,03EH,03FH
	DB	040H,041H,042H,043H,044H,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,045H,046H,047H,048H
	DB	049H,04AH,04BH,04CH,04DH,04EH,04FH,050H
	
	DB	051H,052H,053H,054H,055H,056H,057H,058H
	DB	059H,05AH,05BH,05CH,05DH,00FH,00FH,00FH
	DB	00FH,00FH,05EH,05FH,060H,061H,062H,063H
	DB	064H,065H,066H,067H,068H,069H,06AH,06BH
	
	DB	06CH,00FH,06DH,00FH,06EH,06FH,070H,071H
	DB	072H,073H,074H,00FH,00FH,00FH,00FH,00FH
	DB	075H,076H,077H,078H,079H,07AH,07BH,07CH
	DB	07DH,07EH,07FH,080H,081H,082H,083H,084H
	
	DB	00FH,00FH,085H,00FH,00FH,00FH,00FH,086H
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,087H
	DB	088H,089H,08AH,08BH,00FH,08CH,08DH,08EH
	DB	08FH,090H,091H,092H,093H,094H,095H,00FH
	
	
	
	DB	00FH,096H,097H,098H,099H,09AH,09BH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,09CH,09DH,09EH
	DB	09FH,0A0H,00FH,0A1H,0A2H,00FH,00FH,00FH
	
	DB	0A3H,0A4H,0A5H,0A6H,0A7H,0A8H,0A9H,0AAH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,0ABH,0ACH,0ADH,0AEH,0AFH,0B0H,0B1H
	
	DB	0B2H,0B3H,0B4H,0B5H,00FH,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,00FH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,0B6H,0B7H
	DB	0B8H,0B9H,0BAH,0BBH,0BCH,0BDH,0BEH,0BFH
	
	DB	0C0H,0C1H,0C2H,0C3H,0C4H,00FH,00FH,00FH
	DB	00FH,00FH,0C5H,0C6H,0C7H,0C8H,0C9H,0CAH
	DB	00FH,00FH,00FH,00FH,00FH,00FH,00FH,0CBH
	DB	0CCH,0CDH,0CEH,0CFH,0D0H,0D1H,0D2H,00FH
	
	
	
	DB	0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	DB	0D4H,0D5H,0D6H,0D7H,0D8H,0D8H,0D9H,0DAH
	DB	0DBH,0DCH,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	DB	0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H,0D3H
	
	DB	0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DEH
	DB	0DFH,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H
	DB	0E0H,0E1H,0E2H,0DDH,0DDH,0DDH,0DDH,0DDH
	DB	0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH,0DDH
	
	DB	0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E4H
	DB	0E5H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H,0D8H
	DB	0D8H,0E0H,0E6H,0E3H,0E3H,0E3H,0E3H,0E3H
	DB	0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H,0E3H
	
;------------------------------------------------ ínñ  ;
ending05:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	009H,00AH,00BH,00CH,00DH,00EH,00FH,010H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	019H,01AH,01BH,01CH,01DH,01EH,01FH,020H
	
	
	
	DB	021H,022H,023H,024H,025H,026H,027H,028H
	DB	029H,02AH,02BH,02CH,02DH,02EH,02FH,030H
	DB	031H,032H,033H,034H,035H,036H,037H,038H
	DB	039H,03AH,03BH,03CH,03DH,03EH,03FH,040H
	
	DB	041H,042H,043H,044H,045H,046H,047H,048H
	DB	049H,04AH,04BH,04CH,04DH,04EH,04FH,050H
	DB	051H,052H,053H,054H,055H,056H,057H,058H
	DB	059H,05AH,05BH,05CH,05DH,05EH,05FH,060H
	
	DB	061H,062H,063H,064H,065H,066H,067H,068H
	DB	069H,06AH,06BH,06CH,06DH,06EH,06FH,070H
	DB	071H,072H,073H,074H,075H,076H,077H,078H
	DB	079H,07AH,07BH,07CH,07DH,07EH,07FH,080H
	
	DB	081H,082H,083H,084H,085H,086H,087H,088H
	DB	089H,08AH,08BH,08CH,08DH,08EH,08FH,090H
	DB	091H,092H,093H,094H,095H,096H,097H,098H
	DB	099H,09AH,09BH,09CH,09DH,09EH,09FH,0A0H
	
	
	
	DB	0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H,0A8H
	DB	0A9H,0AAH,0ABH,0ACH,0ADH,0AEH,0AFH,0B0H
	DB	0B1H,0B2H,0B3H,0B4H,0B5H,0B6H,0B7H,0B8H
	DB	0B9H,0BAH,0BBH,0BCH,0BDH,0BEH,0BFH,0C0H
	
	DB	0C1H,0C2H,0C3H,0C4H,0C5H,0C6H,0C7H,0C8H
	DB	0C9H,0CAH,0CBH,0CCH,0CDH,0CEH,0CFH,0D0H
	DB	0D1H,0D2H,0D3H,004H,0D4H,0D5H,0D6H,0D7H
	DB	004H,0D8H,0D9H,0DAH,0DBH,0DCH,0DDH,0DEH
	
;------------------------------------------------ ñÈÇÃîwåi ;
ending06:
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0E0H,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0E1H,0DFH,0E2H,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0E3H
	DB	0DFH,0E4H,0DFH,0DFH,0DFH,0DFH,0E5H,0DFH
	
	
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0E6H,0DFH
	DB	0E7H,0DFH,0E8H,0E9H,0DFH,0EAH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0E6H,0DFH,0DFH,0E2H
	DB	0EBH,0DFH,0DFH,0ECH,0EDH,0DFH,0DFH,0E5H
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0EEH,0DFH,0E1H,0EFH
	DB	0DFH,0F0H,0F1H,0DFH,0EAH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0E8H,0DFH,0DFH,0EDH,0F2H,0F3H
	DB	0E2H,0E5H,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0F4H,0F5H,0EAH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0F6H,0DFH,0DFH,0E4H,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0F7H,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	
	
	DB	0DFH,0DFH,0DFH,0F8H,0F9H,0DFH,0DFH,0DFH
	DB	0FAH,0FBH,0E0H,0FCH,0DFH,0EAH,0DFH,0DFH
	DB	0F4H,0F4H,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0E2H,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0FDH
	DB	0DFH,0E3H,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0E3H,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0FDH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0E2H,0DFH
	DB	0FEH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0EAH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0E1H,0E3H,0DFH
	DB	0DFH,0F2H,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	DB	0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH,0DFH
	
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	009H,00AH,00BH,00CH,00DH,00EH,00FH,010H
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	019H,01AH,01BH,01CH,01DH,01EH,01FH,020H
	
	
	
	DB	021H,022H,023H,024H,025H,026H,027H,028H
	DB	029H,02AH,02BH,02CH,02DH,02EH,02FH,030H
	DB	031H,032H,033H,034H,035H,036H,037H,038H
	DB	039H,03AH,03BH,03CH,03DH,03EH,03FH,040H
	
	DB	041H,042H,043H,044H,045H,046H,047H,048H
	DB	049H,04AH,04BH,04CH,04DH,04EH,04FH,050H
	DB	051H,052H,053H,054H,055H,056H,057H,058H
	DB	059H,05AH,05BH,05CH,05DH,05EH,05FH,060H
	
	DB	061H,062H,063H,064H,065H,066H,067H,068H
	DB	069H,06AH,06BH,06CH,06DH,06EH,06FH,070H
	DB	071H,072H,073H,074H,075H,076H,077H,078H
	DB	079H,07AH,07BH,07CH,07DH,07EH,07FH,080H
	
	DB	081H,082H,083H,084H,085H,086H,087H,088H
	DB	089H,08AH,08BH,08CH,08DH,08EH,08FH,090H
	DB	091H,092H,093H,094H,095H,096H,097H,098H
	DB	099H,09AH,09BH,09CH,09DH,09EH,09FH,0A0H
	
	
	
	DB	0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H,0A8H
	DB	0A9H,0AAH,0ABH,0ACH,0ADH,0AEH,0AFH,0B0H
	DB	0B1H,0B2H,0B3H,0B4H,0B5H,0B6H,0B7H,0B8H
	DB	0B9H,0BAH,0BBH,0BCH,0BDH,0BEH,0BFH,0C0H
	
	DB	0C1H,0C2H,0C3H,0C4H,0C5H,0C6H,0C7H,0C8H
	DB	0C9H,0CAH,0CBH,0CCH,0CDH,0CEH,0CFH,0D0H
	DB	0D1H,0D2H,0D3H,004H,0D4H,0D5H,0D6H,0D7H
	DB	004H,0D8H,0D9H,0DAH,0DBH,0DCH,0DDH,0DEH
	
;--------------------------
;	îwåi#0
;	size)	16*10
;--------------------------
	if	0
opb0:
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,002H,003H,004H,005H,006H,001H
	DB	007H,008H,009H,00AH,00BH,001H,001H,001H
	
	DB	00CH,001H,00DH,00EH,00FH,010H,011H,012H
	DB	013H,014H,015H,016H,017H,018H,019H,001H
	DB	01AH,01BH,01CH,01DH,01EH,01FH,020H,021H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	
	DB	02AH,02BH,02CH,02DH,02EH,02FH,030H,031H
	DB	032H,033H,034H,035H,036H,037H,038H,039H
	DB	03AH,03BH,03CH,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,046H,047H,048H,049H
	
	DB	04AH,04BH,04CH,04DH,04EH,04FH,050H,051H
	DB	052H,052H,053H,054H,055H,056H,057H,058H
	DB	059H,05AH,05BH,05CH,05DH,05EH,05FH,060H
	DB	061H,052H,052H,052H,062H,063H,064H,065H
	
	DB	066H,067H,068H,069H,065H,052H,052H,052H
	DB	052H,052H,052H,052H,06AH,06BH,06CH,06DH
	DB	052H,06EH,06FH,070H,071H,052H,052H,052H
	DB	052H,052H,052H,052H,072H,073H,074H,075H
	
;----------------------------
;	îwåi#1
;	size)	16*10
;----------------------------
opb1:
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	002H,003H,004H,005H,006H,007H,008H,001H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	
	DB	009H,00AH,00BH,00CH,00DH,00EH,001H,001H
	DB	001H,001H,00FH,010H,011H,012H,013H,014H
	DB	001H,001H,001H,001H,015H,016H,017H,018H
	DB	019H,01AH,01BH,01CH,01DH,01EH,01FH,020H
	
	DB	001H,001H,001H,001H,001H,001H,021H,022H
	DB	001H,001H,001H,001H,001H,001H,001H,001H
	DB	023H,024H,025H,026H,027H,028H,001H,001H
	DB	001H,001H,029H,02AH,02BH,02CH,02DH,02EH
	
	DB	02FH,030H,031H,032H,033H,034H,035H,036H
	DB	037H,038H,039H,03AH,03BH,03CH,03DH,03EH
	DB	03FH,040H,041H,042H,043H,044H,045H,046H
	DB	047H,048H,049H,04AH,04BH,04CH,04DH,04EH
	
	DB	04FH,050H,051H,052H,053H,054H,055H,056H
	DB	057H,058H,059H,05AH,05BH,05CH,05DH,05EH
	DB	05FH,060H,061H,062H,063H,064H,065H,066H
	DB	067H,068H,069H,06AH,06BH,06CH,06DH,06EH
	
;---------------------------
;	îwåi#2
;	size)	16*10
;---------------------------
opb2:
	DB	001H,002H,003H,004H,005H,006H,007H,007H
	DB	008H,009H,00AH,00BH,00CH,00DH,00EH,00FH
	DB	010H,011H,012H,013H,014H,015H,007H,016H
	DB	017H,018H,019H,01AH,01BH,01CH,01DH,01EH
	
	DB	01FH,020H,021H,022H,023H,024H,007H,025H
	DB	026H,027H,028H,029H,02AH,02BH,02CH,02DH
	DB	02EH,02FH,030H,031H,032H,007H,007H,007H
	DB	033H,034H,007H,007H,035H,036H,037H,038H
	
	DB	039H,006H,007H,007H,007H,007H,007H,007H
	DB	007H,007H,007H,03AH,03BH,03CH,03DH,03EH
	DB	007H,007H,007H,007H,007H,007H,007H,007H
	DB	007H,007H,007H,007H,03FH,040H,041H,042H
	
	DB	043H,044H,045H,046H,007H,007H,007H,007H
	DB	047H,048H,049H,007H,04AH,04BH,04CH,04DH
	DB	04EH,04FH,050H,051H,052H,007H,053H,054H
	DB	055H,056H,057H,007H,007H,007H,058H,059H
	
	DB	05AH,05BH,05CH,05DH,05EH,05FH,060H,061H
	DB	062H,063H,064H,007H,007H,007H,007H,065H
	DB	066H,067H,068H,069H,06AH,06BH,06CH,019H
	DB	00CH,06DH,06EH,06FH,007H,007H,007H,007H
	
;---------------------------
;	îwåi#3
;	size)	16*10
;---------------------------
opb3:
	dc.w	$0000,$0000,$0000,$0000,$4110,$4111,$4112,$4113
	dc.w	$4114,$4115,$4116,$4117,$0170,$0171,$0172,$0173
	
	dc.w	$0000,$0000,$0000,$0000,$4118,$4119,$411a,$411b
	dc.w	$411c,$411d,$411e,$411f,$0178,$0179,$017a,$017b
	
	dc.w	$0000,$0000,$0000,$0000,$4120,$4121,$4122,$4123
	dc.w	$4124,$4125,$4126,$4127,$0100,$0101,$0102,$0103
	
	dc.w	$0000,$0000,$0000,$0000,$4128,$4129,$412a,$412b
	dc.w	$412c,$412d,$412e,$412f,$0108,$0109,$010a,$010b
	
	dc.w	$0000,$0000,$0000,$0000,$4130,$4131,$4132,$4133
	dc.w	$4134,$4135,$4136,$4137,$0110,$0111,$0112,$0113
	
	dc.w	$0000,$0000,$0000,$0000,$4138,$4139,$413a,$413b
	dc.w	$413c,$413d,$413e,$413f,$0118,$0119,$011a,$011b
	
	dc.w	$4947,$4946,$4945,$4944,$4943,$4942,$4941,$4940
	dc.w	$0000,$0000,$0000,$0000,$0120,$0121,$0122,$0123
	
	dc.w	$494f,$494e,$494d,$494c,$494b,$494a,$4949,$4948
	dc.w	$0000,$0000,$0000,$0000,$0128,$0129,$012a,$012b
	
	dc.w	$4957,$4956,$4955,$4954,$4953,$4952,$4951,$4950
	dc.w	$0000,$0000,$0000,$0000,$0130,$0131,$0132,$0133
	
	dc.w	$495f,$495e,$495d,$495c,$495b,$495a,$4959,$4958
	dc.w	$0000,$0000,$0000,$0000,$0138,$0139,$013a,$013b
	
;------------------------
;	ÉAÉãÉã#0
;	size)	16*10
;------------------------
opa0:
	DB	000H,000H,000H,001H,002H,003H,004H,005H
	DB	006H,007H,008H,009H,00AH,000H,000H,000H
	DB	000H,000H,00BH,00CH,00DH,00EH,00FH,010H
	DB	011H,012H,013H,014H,015H,016H,017H,000H
	
	DB	000H,000H,018H,019H,01AH,01BH,01CH,01DH
	DB	01EH,01FH,020H,021H,022H,023H,024H,025H
	DB	000H,000H,000H,026H,027H,028H,029H,02AH
	DB	02BH,02CH,02DH,02EH,02FH,030H,031H,032H
	
	DB	000H,000H,000H,033H,034H,035H,036H,037H
	DB	038H,039H,03AH,03BH,03CH,03DH,03EH,03FH
	DB	000H,000H,000H,040H,041H,042H,043H,044H
	DB	045H,046H,047H,048H,049H,04AH,04BH,04CH
	
	DB	000H,000H,000H,018H,04DH,04EH,04FH,050H
	DB	051H,052H,053H,054H,055H,056H,057H,000H
	DB	000H,000H,000H,058H,059H,05AH,05BH,05CH
	DB	05DH,05EH,05FH,060H,061H,062H,000H,000H
	
	DB	000H,000H,063H,064H,065H,066H,067H,068H
	DB	069H,06AH,06BH,06CH,06DH,000H,000H,000H
	DB	000H,06EH,06FH,070H,071H,072H,073H,074H
	DB	075H,076H,077H,078H,000H,000H,000H,000H
	
;--------------------------
;	ÉAÉãÉã#1
;	size)	16*10
;--------------------------
opa1:
	DB	000H,000H,000H,000H,000H,000H,001H,002H
	DB	003H,004H,005H,006H,007H,008H,009H,00AH
	DB	000H,000H,000H,000H,000H,00BH,00CH,00DH
	DB	00EH,00FH,010H,011H,012H,013H,014H,015H
	
	DB	000H,000H,000H,000H,000H,018H,019H,01AH
	DB	01BH,01CH,01DH,01EH,01FH,020H,021H,022H
	DB	000H,000H,000H,000H,000H,000H,088H,027H
	DB	028H,029H,02AH,02BH,02CH,02DH,02EH,02FH
	
	DB	000H,000H,000H,000H,000H,091H,092H,093H
	DB	035H,036H,037H,038H,039H,03AH,03BH,094H
	DB	000H,000H,000H,09AH,09BH,09CH,09DH,09EH
	DB	042H,043H,044H,045H,09FH,0A0H,0A1H,0A2H
	
	DB	000H,000H,000H,0A3H,0A4H,0A5H,018H,04DH
	DB	0A6H,04FH,050H,0A7H,0A8H,0A9H,0AAH,000H
	DB	000H,000H,000H,0ABH,0ACH,0ADH,0AEH,0AFH
	DB	0B0H,0B1H,0B2H,0B3H,0B4H,0B5H,0B6H,0B7H
	
	DB	000H,000H,000H,0B8H,0B9H,0BAH,0BBH,0BCH
	DB	0BDH,0BEH,0BFH,0C0H,0C1H,0C2H,0C3H,0C4H
	DB	000H,000H,000H,000H,000H,0C5H,0C6H,0C7H
	DB	0C8H,0C9H,0CAH,0CBH,0CCH,0CDH,000H,000H
	
	
;----------------------------
;	ÉAÉãÉã#2
;	size)	16*10
;----------------------------
opa2:
	DB	000H,000H,000H,000H,000H,001H,002H,003H
	DB	004H,005H,006H,007H,008H,009H,00AH,000H
	DB	000H,000H,000H,000H,00BH,00CH,00DH,00EH
	DB	00FH,010H,011H,012H,013H,014H,015H,016H
	
	DB	000H,000H,000H,000H,017H,018H,019H,01AH
	DB	01BH,01CH,01DH,01EH,01FH,020H,021H,022H
	DB	000H,000H,000H,000H,023H,024H,025H,026H
	DB	027H,028H,029H,02AH,02BH,02CH,02DH,02EH
	
	DB	000H,000H,000H,02FH,030H,031H,032H,033H
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	DB	000H,000H,000H,000H,03CH,03DH,03EH,03FH
	DB	040H,041H,042H,043H,044H,045H,046H,000H
	
	DB	000H,000H,000H,000H,000H,047H,048H,049H
	DB	04AH,04BH,04CH,04DH,04EH,04FH,050H,000H
	DB	000H,000H,051H,052H,053H,054H,055H,056H
	DB	057H,058H,059H,05AH,05BH,05CH,05DH,05EH
	
	DB	000H,000H,05FH,060H,061H,062H,063H,064H
	DB	065H,066H,067H,068H,069H,06AH,06BH,06CH
	DB	000H,000H,000H,06DH,06EH,06FH,070H,071H
	DB	072H,073H,074H,075H,076H,077H,078H,079H
	
;---------------------------
;	ÉAÉãÉã#3
;	size)	16*10
;---------------------------
opa3:
	DB	000H,000H,000H,000H,000H,000H,001H,002H
	DB	003H,004H,005H,006H,007H,000H,000H,000H
	DB	000H,008H,009H,000H,000H,000H,00AH,00BH
	DB	00CH,00DH,00EH,00FH,010H,011H,000H,000H
	
	DB	000H,012H,013H,000H,000H,000H,014H,015H
	DB	016H,017H,018H,019H,01AH,01BH,01CH,01DH
	DB	000H,000H,000H,000H,01EH,01FH,020H,021H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
	
	DB	000H,000H,000H,02AH,02BH,02CH,02DH,02EH
	DB	02FH,030H,031H,032H,033H,028H,028H,028H
	DB	000H,03CH,000H,03DH,03EH,03FH,040H,041H
	DB	042H,043H,044H,045H,046H,047H,048H,049H
	
	DB	053H,054H,055H,056H,057H,058H,059H,05AH
	DB	05BH,05CH,05DH,05EH,05FH,060H,061H,062H
	DB	06DH,06EH,06FH,070H,071H,072H,073H,074H
	DB	075H,076H,077H,078H,079H,07AH,07BH,000H
	
	DB	000H,000H,000H,000H,080H,081H,082H,083H
	DB	084H,085H,086H,087H,088H,089H,08AH,000H
	DB	000H,000H,000H,000H,08FH,090H,091H,092H
	DB	093H,094H,095H,096H,097H,098H,099H,000H
	
;--------------------------
;	ÉAÉãÉã#4
;	size)	16*10
;--------------------------
opa4:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,034H,035H,036H,037H
	DB	038H,039H,03AH,03BH,011H,000H,000H,000H
	DB	000H,000H,000H,000H,04AH,04BH,04CH,04DH
	DB	04EH,04FH,050H,051H,01BH,052H,000H,000H
	
	DB	000H,000H,000H,01EH,063H,064H,065H,022H
	DB	066H,067H,068H,069H,06AH,06BH,06CH,000H
	DB	000H,000H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,07CH,07DH,07EH,07FH,000H
	
	DB	000H,000H,03DH,03EH,03FH,040H,041H,042H
	DB	043H,044H,045H,08BH,08CH,08DH,08EH,000H
	DB	000H,000H,056H,057H,058H,059H,05AH,05BH
	DB	05CH,05DH,05EH,05FH,060H,061H,000H,000H
	
;---------------------------
;	ÉAÉãÉã#5
;	size)	16*10
;---------------------------
opa5:
	DB	000H,000H,000H,000H,001H,002H,003H,004H
	DB	005H,006H,007H,008H,000H,000H,000H,000H
	DB	000H,000H,009H,00AH,00BH,00CH,00DH,00EH
	DB	00FH,010H,011H,012H,013H,000H,000H,000H
	
	DB	000H,000H,014H,015H,016H,017H,018H,019H
	DB	01AH,01BH,01CH,01DH,01EH,000H,000H,000H
	DB	000H,000H,01FH,020H,021H,022H,023H,024H
	DB	025H,026H,027H,028H,029H,000H,000H,000H
	
	DB	000H,000H,02AH,02BH,02CH,02DH,02EH,02FH
	DB	030H,031H,032H,033H,034H,035H,000H,000H
	DB	000H,000H,036H,037H,038H,039H,03AH,03BH
	DB	03CH,031H,03DH,03EH,03FH,040H,000H,000H
	
	DB	000H,000H,000H,041H,042H,043H,044H,045H
	DB	046H,047H,048H,049H,04AH,04BH,04CH,04DH
	DB	000H,000H,000H,04EH,04FH,050H,051H,052H
	DB	053H,054H,055H,056H,057H,058H,059H,05AH
	
	DB	000H,000H,000H,05BH,05CH,05DH,05EH,05FH
	DB	060H,061H,062H,063H,064H,065H,066H,000H
	DB	000H,000H,000H,000H,067H,068H,069H,06AH
	DB	06BH,06CH,06DH,06EH,06FH,031H,070H,071H
	
;---------------------------
;	ÉAÉãÉãÇÃìµ#0
;	size)	6*2
;---------------------------
opeye0:
	dc.b	028H,029H,02AH,02BH,02CH,02DH
	dc.b	035H,036H,037H,038H,039H,03AH
	
;---------------------------
;	ÉAÉãÉãÇÃìµ#1
;	size)	6*2
;---------------------------
opeye1:
	dc.b	079H,07AH,02AH,07BH,07CH,07DH
	dc.b	081H,082H,037H,083H,084H,085H
	
;---------------------------
;	ÉAÉãÉãÇÃìµ#2
;	size)	6*2
;---------------------------
opeye2:
	dc.b	089H,08AH,08BH,08CH,08DH,07DH
	dc.b	095H,096H,037H,097H,098H,099H
	
;---------------------------
;	ÉAÉãÉãÇÃå˚#0
;	size)	3*2
;---------------------------
opmouth0:
	DB	043H,044H,045H
	DB	04FH,050H,051H
	
;---------------------------
;	ÉAÉãÉãÇÃå˚#1
;	size)	3*2
;---------------------------
opmouth1:
	DB	07EH,07FH,080H
	DB	086H,087H,051H
	
;---------------------------
;	ÉAÉãÉãÇÃå˚#2
;	size)	3*2
;---------------------------
opmouth2:
	DB	08EH,08FH,090H
	DB	086H,087H,051H
	
;-------------------------
;	Ç’ÇÊ#0
;	size)	7*5
;-------------------------
opp0:
	DB	000H,000H,09AH,09BH,09CH,000H,000H
	DB	001H,002H,003H,004H,005H,006H,007H
	DB	00AH,00BH,00CH,00DH,00EH,00FH,09DH
	DB	014H,015H,016H,017H,018H,019H,09EH
	DB	09FH,0A0H,0A1H,0A2H,0A3H,0A4H,000H
	
;--------------------------
;	Ç’ÇÊ#1
;	size)	9*6
;--------------------------
opp1:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H
	DB	000H,00EH,00FH,010H,011H,012H,013H,014H
	DB	000H
	DB	023H,024H,025H,026H,027H,028H,029H,02AH
	DB	02BH
	DB	03AH,03BH,03CH,03DH,03EH,03FH,040H,041H
	DB	042H
	DB	051H,052H,053H,054H,055H,056H,057H,058H
	DB	059H
	
;--------------------------
;	Ç’ÇÊ#2
;	size)	7*6
;--------------------------
opp2:
	dc.b	000H,000H,000H,000H,000H,000H,000H,000H,000H
	dc.b	000H,000H,004H,005H,006H,007H,008H,000H,000H
	dc.b	000H,015H,016H,017H,018H,019H,01AH,01BH,000H
	dc.b	000H,02CH,02DH,02EH,02FH,030H,031H,032H,000H
	dc.b	000H,043H,044H,045H,046H,047H,048H,049H,000H
	dc.b	000H,05AH,05BH,05CH,05DH,05EH,05FH,060H,000H
	
;--------------------------
;	Ç’ÇÊ#3
;	size)	7*6
;--------------------------
opp3:
	DB	000H,000H,000H,001H,002H,003H,000H,000H,000H
	DB	000H,000H,009H,00AH,00BH,00CH,00DH,000H,000H
	DB	000H,01CH,01DH,01EH,01FH,020H,021H,022H,000H
	DB	000H,033H,034H,035H,036H,037H,038H,039H,000H
	DB	000H,04AH,04BH,04CH,04DH,04EH,04FH,050H,000H
	DB	000H,061H,062H,063H,064H,065H,066H,067H,000H
	endif
	
;---------------------------
;	É^ÉCÉgÉãîwåi
;---------------------------
title_back:
	dc.w	$4202H,$4216H,$4217H,$4218H,$4219H,$421AH,$4202H,$4216H
	dc.w	$4217H,$421BH,$4219H,$421AH,$4202H,$4216H,$4217H,$421BH
	dc.w	$4219H,$421AH,$4202H,$4216H,$4217H,$421BH,$4219H,$421AH
	dc.w	$4202H,$4216H,$4217H,$421BH,$4219H,$421AH,$4202H,$4216H
	dc.w	$4217H,$421BH,$4219H,$421AH,$4202H,$4216H,$4217H,$421BH
	
	dc.w	$421CH,$421DH,$421EH,$421FH,$421cH,$421cH,$421CH,$421DH
	dc.w	$421EH,$421FH,$421CH,$421CH,$421CH,$421DH,$421EH,$421FH
	dc.w	$421CH,$421CH,$421CH,$421DH,$421EH,$421FH,$421CH,$421CH
	dc.w	$421CH,$421DH,$421EH,$421FH,$421CH,$421CH,$421CH,$421DH
	dc.w	$421EH,$421FH,$421CH,$421CH,$421CH,$421DH,$421EH,$421FH
	
	dc.w	$4220H,$4221H,$4222H,$4223H,$4224H,$4225H,$4226H,$4227H
	dc.w	$4222H,$4228H,$4229H,$4225H,$4226H,$4227H,$4222H,$4228H
	dc.w	$4229H,$4225H,$4226H,$4227H,$4222H,$4228H,$4229H,$4225H
	dc.w	$4226H,$4227H,$4222H,$4228H,$4229H,$4225H,$4226H,$4227H
	dc.w	$4222H,$4228H,$4229H,$4225H,$4226H,$4227H,$4222H,$4228H
	
	dc.w	$422AH,$422BH,$422CH,$422DH,$422EH,$422FH,$4230H,$422BH
	dc.w	$4231H,$422DH,$422EH,$422FH,$4230H,$422BH,$4231H,$422DH
	dc.w	$422EH,$422FH,$4230H,$422BH,$4231H,$422DH,$422EH,$422FH
	dc.w	$4230H,$422BH,$4231H,$422DH,$422EH,$422FH,$4230H,$422BH
	dc.w	$4231H,$422DH,$422EH,$422FH,$4230H,$422BH,$4231H,$422DH
	
	
	
	dc.w	$4232H,$4233H,$4234H,$4235H,$4236H,$4237H,$4238H,$4233H
	dc.w	$4234H,$4235H,$4236H,$4237H,$4238H,$4233H,$4234H,$4235H
	dc.w	$4236H,$4237H,$4238H,$4233H,$4234H,$4235H,$4236H,$4237H
	dc.w	$4238H,$4233H,$4234H,$4235H,$4236H,$4237H,$4238H,$4233H
	dc.w	$4234H,$4235H,$4236H,$4237H,$4238H,$4233H,$4234H,$4235H
	
	dc.w	$4239H,$423AH,$423BH,$423CH,$423DH,$423EH,$4239H,$423AH
	dc.w	$423BH,$423CH,$423DH,$423EH,$4a3DH,$423AH,$423BH,$423CH
	dc.w	$423DH,$423EH,$4239H,$423AH,$423BH,$423CH,$423DH,$423EH
	dc.w	$4239H,$423AH,$423BH,$423CH,$423DH,$423EH,$4239H,$423AH
	dc.w	$423BH,$423CH,$423DH,$423EH,$4239H,$423AH,$423BH,$423CH
	
	dc.w	$423FH,$4240H,$4241H,$4242H,$4243H,$4244H,$423FH,$4240H
	dc.w	$4241H,$4242H,$4243H,$4244H,$423FH,$4240H,$4241H,$4242H
	dc.w	$4243H,$4244H,$423FH,$4240H,$4241H,$4242H,$4243H,$4244H
	dc.w	$423FH,$4240H,$4241H,$4242H,$4243H,$4244H,$423FH,$4240H
	dc.w	$4241H,$4242H,$4243H,$4244H,$423FH,$4240H,$4241H,$4242H
	
	dc.w	$4245H,$4246H,$4247H,$4a46H,$4a45H,$4248H,$4245H,$4246H
	dc.w	$4247H,$4a46H,$4a45H,$4248H,$4245H,$4249H,$4247H,$4a46H
	dc.w	$4a45H,$4248H,$4245H,$4249H,$4247H,$4a46H,$4a45H,$4248H
	dc.w	$4245H,$4246H,$4247H,$4a46H,$4a45H,$4248H,$4245H,$4246H
	dc.w	$4247H,$4a46H,$4a45H,$4248H,$4245H,$4246H,$4247H,$4a46H
	
	
	
	dc.w	$424AH,$424BH,$424CH,$424DH,$4a4AH,$424EH,$424AH,$424FH
	dc.w	$4250H,$4251H,$4a4AH,$424EH,$424AH,$4252H,$4253H,$4254H
	dc.w	$4a4AH,$424EH,$424AH,$4a51H,$4a50H,$4a4FH,$4a4AH,$424EH
	dc.w	$424AH,$4a4DH,$4a4CH,$4a4BH,$4a4AH,$424EH,$424AH,$424bH
	dc.w	$424cH,$424dH,$4a4AH,$424EH,$424AH,$424fH,$4250H,$4251H
	
	dc.w	$4256H,$4257H,$4258H,$4259H,$4a56H,$425AH,$4256H,$425BH
	dc.w	$425CH,$425DH,$4a56H,$425AH,$4256H,$425EH,$425FH,$4260H
	dc.w	$4a56H,$425AH,$4256H,$4a5DH,$4a5CH,$4a5BH,$4a56H,$425AH
	dc.w	$4256H,$4a59H,$4a58H,$4a57H,$4a56H,$425AH,$4256H,$4257H
	dc.w	$4258H,$4259H,$4a56H,$425AH,$4256H,$425bH,$425cH,$425dH
	
	dc.w	$4262H,$4263H,$4264H,$4a63H,$4a62H,$4265H,$4262H,$4263H
	dc.w	$4266H,$4a63H,$4a62H,$4265H,$4262H,$4263H,$4267H,$4a63H
	dc.w	$4a62H,$4265H,$4262H,$4268H,$4269H,$4a63H,$4a62H,$4265H
	dc.w	$4262H,$4263H,$426AH,$4a63H,$4a62H,$4265H,$4262H,$4263H
	dc.w	$4269H,$4a63H,$4a62H,$4265H,$4262H,$4263H,$426AH,$4a63H
	
	dc.w	$426BH,$523AH,$523BH,$523CH,$4a6BH,$426CH,$426BH,$523AH
	dc.w	$523BH,$523CH,$4a6BH,$426CH,$426BH,$523AH,$523BH,$523CH
	dc.w	$4a6BH,$426CH,$426BH,$523AH,$523BH,$523CH,$4a6BH,$426CH
	dc.w	$426BH,$523AH,$523BH,$523CH,$4a6BH,$426CH,$426BH,$523AH
	dc.w	$523BH,$523CH,$4a6BH,$426CH,$426BH,$523AH,$523BH,$523CH
	
;----------------------------
;	É^ÉCÉgÉãÉçÉS#0
;	size)	8*7
;----------------------------
ttl0:
	DB	000H,001H,002H,003H,004H,000H,000H,000H
	DB	000H,009H,00AH,00BH,00CH,000H,000H,000H
	DB	000H,000H,013H,014H,015H,000H,000H,000H
	DB	01BH,01CH,01DH,01EH,01FH,020H,021H,022H
	
	DB	029H,02AH,02BH,02CH,02DH,02EH,02FH,030H
	DB	039H,03AH,03BH,03CH,03DH,03EH,03FH,040H
	DB	000H,000H,049H,04AH,04BH,04CH,000H,000H
	
;----------------------------
;	É^ÉCÉgÉãÉçÉS#1
;	size)	8*7
;----------------------------
ttl1:
	DB	000H,000H,005H,006H,007H,008H,000H,000H
	DB	000H,000H,00DH,00EH,00FH,010H,011H,012H
	DB	000H,000H,000H,016H,017H,018H,019H,01AH
	DB	000H,023H,024H,025H,026H,027H,028H,000H
	
	DB	031H,032H,033H,034H,035H,036H,037H,038H
	DB	041H,042H,043H,044H,045H,046H,047H,048H
	DB	04DH,04EH,04FH,050H,051H,052H,053H,054H
	
;----------------------------
;	É^ÉCÉgÉãÉçÉS#2
;	size)	8*7
;----------------------------
ttl2:
	DB	000H,001H,002H,003H,004H,000H,000H,000H
	DB	000H,009H,00AH,00BH,00CH,000H,000H,000H
	DB	000H,000H,013H,014H,015H,000H,000H,000H
	DB	01BH,01CH,01DH,01EH,01FH,020H,021H,022H
	
	DB	029H,02AH,02BH,02CH,02DH,02EH,02FH,030H
	DB	039H,03AH,03BH,03CH,03DH,03EH,03FH,040H
	DB	000H,000H,049H,04AH,04BH,04CH,000H,000H
	
;----------------------------
;	É^ÉCÉgÉãÉçÉS#3
;	size)	8*7
;----------------------------
ttl3:
	DB	000H,000H,005H,006H,007H,008H,000H,000H
	DB	000H,000H,00DH,00EH,00FH,010H,011H,012H
	DB	000H,000H,000H,016H,017H,018H,019H,01AH
	DB	000H,023H,024H,025H,026H,027H,028H,000H
	
	DB	031H,032H,033H,034H,035H,036H,037H,038H
	DB	041H,042H,043H,044H,045H,046H,047H,048H
	DB	04DH,04EH,04FH,050H,051H,052H,053H,054H
	
;--------------------------
;	íÜä‘ÉfÉÇÇa
;	size)	32*16
;--------------------------
	if	0
hf0:
	DB	001H,002H,003H,004H,005H,006H,007H,008H
	DB	009H,00AH,00BH,00CH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00EH,00FH,010H,011H,012H,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,013H,014H,015H,016H,017H,018H,019H
	DB	01AH,01BH,00DH,01CH,01DH,01EH,01FH,020H
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,021H,022H
	DB	023H,024H,025H,026H,027H,028H,029H,02AH
	DB	02BH,02CH,02DH,02EH,02FH,030H,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,031H,032H,033H
	DB	034H,035H,036H,037H,038H,039H,03AH,03BH
	DB	03CH,03DH,03EH,03FH,040H,041H,00DH,00DH
	DB	00DH,00DH,00DH,042H,043H,044H,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,045H,046H,047H,048H
	DB	049H,04AH,04BH,04CH,04DH,04EH,04FH,050H
	DB	051H,052H,053H,054H,055H,056H,00DH,057H
	DB	058H,059H,05AH,05BH,05CH,05DH,05EH,05FH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,060H,061H
	DB	062H,063H,064H,065H,066H,067H,068H,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,069H
	DB	06AH,06BH,06CH,06DH,06EH,06FH,070H,071H
	
	
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	00DH,00DH,00DH,00DH,072H,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,073H,074H,075H,076H
	DB	077H,00DH,00DH,00DH,00DH,00DH,00DH,00DH
	
	DB	078H,079H,07AH,07BH,07CH,07DH,00DH,00DH
	DB	00DH,00DH,00DH,00DH,073H,07EH,07FH,080H
	DB	081H,082H,083H,084H,085H,086H,087H,088H
	DB	089H,08AH,08BH,087H,08CH,08DH,080H,00DH
	
;------------------------------
;	íÜä‘ÉfÉÇÇ`(ç∂è„)
;	size)	32*16
;------------------------------
hf1:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	001H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,002H,003H,004H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	005H,006H,002H,007H,008H,000H,009H,00AH
	DB	000H,000H,00BH,00CH,000H,000H,00DH,00EH
	DB	00FH,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	010H,011H,012H,013H,014H,00AH,015H,000H
	DB	000H,000H,016H,017H,000H,018H,019H,01AH
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	01BH,01CH,01DH,01EH,01FH,000H,000H,000H
	DB	000H,020H,021H,022H,023H,024H,025H,026H
	DB	027H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,028H,029H,02AH,02BH,000H,000H,000H
	DB	000H,000H,02CH,02DH,02EH,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,016H,02FH,006H,000H,000H
	DB	000H,000H,030H,031H,007H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,032H
	DB	000H,000H,000H,000H,033H,034H,000H,000H
	DB	000H,035H,036H,037H,038H,039H,03AH,00AH
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,008H
	DB	03BH,000H,000H,000H,00BH,03CH,03DH,000H
	DB	03EH,03FH,040H,015H,000H,000H,041H,042H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,000H,000H,00BH
	DB	043H,000H,000H,01BH,044H,045H,046H,047H
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,016H
	DB	04AH,007H,000H,000H,000H,000H,04BH,04CH
	DB	04DH,000H,000H,000H,000H,000H,000H,001H
	DB	000H,032H,000H,000H,04EH,04FH,00EH,000H
	
	DB	000H,000H,000H,000H,000H,000H,032H,000H
	DB	016H,050H,000H,000H,004H,000H,051H,052H
	DB	053H,000H,000H,000H,000H,000H,000H,054H
	DB	000H,01EH,055H,000H,056H,057H,00AH,000H
	
	DB	000H,000H,000H,000H,058H,059H,01EH,055H
	DB	000H,05AH,006H,000H,05BH,000H,05CH,05DH
	DB	05EH,000H,000H,000H,000H,05FH,000H,013H
	DB	007H,000H,060H,061H,062H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,063H,064H,065H
	DB	066H,067H,068H,069H,06AH,000H,033H,06BH
	DB	06CH,06DH,000H,000H,01BH,06EH,06FH,070H
	DB	071H,072H,073H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,074H,075H,076H,000H,077H
	DB	078H,079H,000H,000H,000H,000H,000H,000H
	DB	07AH,07BH,07CH,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,074H,07DH,07EH,07FH
	DB	080H,081H,082H,000H,000H,000H,000H,000H
	DB	000H,083H,084H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,085H,086H
	DB	087H,088H,089H,000H,000H,000H,000H,000H
	DB	08AH,05DH,08BH,000H,000H,000H,000H,000H
	
hf10:
	DB	000H,000H,000H,000H,001H,002H,003H,004H
	DB	000H,005H,006H,007H,008H,009H,00AH,00BH
	DB	00CH,00DH,000H,000H,000H,00EH,00FH,010H
	DB	011H,012H,013H,014H,015H,016H,000H,000H
	
	DB	000H,000H,000H,017H,014H,018H,019H,01AH
	DB	000H,000H,000H,000H,000H,01BH,000H,000H
	DB	01CH,01DH,000H,000H,01EH,01FH,000H,000H
	DB	000H,020H,021H,022H,023H,024H,000H,000H
	
	DB	000H,000H,025H,026H,027H,028H,01DH,00AH
	DB	000H,000H,000H,000H,000H,000H,000H,029H
	DB	02AH,02BH,000H,000H,014H,000H,000H,000H
	DB	02CH,02DH,02EH,013H,02FH,030H,031H,000H
	
	DB	000H,000H,032H,033H,014H,034H,035H,006H
	DB	000H,000H,000H,000H,000H,020H,036H,037H
	DB	038H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,039H,03AH,03BH,03CH,03DH,000H,000H
	
	
	
	DB	000H,000H,000H,03EH,039H,03FH,040H,041H
	DB	014H,000H,000H,000H,000H,042H,043H,044H
	DB	00FH,045H,000H,000H,000H,014H,01EH,046H
	DB	047H,048H,049H,04AH,04BH,04CH,04DH,000H
	
	DB	000H,000H,000H,04EH,04FH,050H,051H,052H
	DB	053H,054H,014H,000H,000H,000H,023H,055H
	DB	056H,057H,000H,000H,000H,058H,02BH,059H
	DB	006H,014H,05AH,05BH,05CH,05DH,05EH,05FH
	
	DB	000H,000H,060H,061H,062H,063H,064H,000H
	DB	065H,066H,067H,068H,000H,000H,014H,03DH
	DB	069H,000H,000H,000H,000H,000H,000H,000H
	DB	06AH,06BH,06CH,06DH,06EH,06FH,070H,071H
	
	DB	000H,000H,072H,073H,074H,075H,01BH,000H
	DB	000H,076H,077H,038H,000H,000H,000H,031H
	DB	000H,000H,000H,000H,078H,020H,000H,000H
	DB	079H,07AH,010H,07BH,07CH,07DH,07EH,07FH
	
	
	
	DB	000H,000H,080H,081H,020H,082H,020H,000H
	DB	000H,083H,082H,000H,000H,000H,000H,000H
	DB	000H,000H,05FH,014H,058H,084H,085H,086H
	DB	005H,087H,088H,089H,047H,03BH,046H,08AH
	
	DB	000H,000H,08BH,08CH,068H,08DH,08EH,000H
	DB	000H,000H,029H,08FH,090H,091H,000H,000H
	DB	000H,080H,092H,093H,00FH,010H,094H,000H
	DB	02BH,000H,085H,095H,000H,000H,000H,01BH
	
	DB	000H,096H,05FH,014H,038H,097H,000H,098H
	DB	000H,000H,099H,039H,000H,09AH,000H,000H
	DB	000H,09BH,079H,09CH,073H,06CH,07DH,000H
	DB	04AH,000H,000H,09DH,000H,000H,000H,020H
	
	DB	000H,09EH,09FH,00AH,000H,000H,000H,000H
	DB	0A0H,000H,000H,014H,000H,00FH,000H,000H
	DB	000H,0A1H,0A2H,020H,014H,000H,07BH,000H
	DB	000H,01BH,000H,000H,000H,0A3H,0A4H,0A4H
	
	
	
	DB	000H,08BH,0A5H,056H,020H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,014H,000H,000H
	DB	000H,000H,0A6H,01BH,000H,000H,000H,000H
	DB	000H,000H,000H,020H,014H,0A7H,0A8H,0A9H
	
	DB	000H,000H,0AAH,0ABH,055H,0ACH,0ADH,0AEH
	DB	000H,000H,000H,000H,000H,000H,0ACH,000H
	DB	000H,000H,0AFH,056H,014H,0B0H,0B1H,0A7H
	DB	000H,000H,000H,069H,0B2H,0B3H,000H,0B4H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,0B5H,0ABH,055H,0ACH,0ADH
	DB	0AEH,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
;------------------------------
;	íÜä‘ÉfÉÇÇ`(âEè„)
;	size)	32*16
;------------------------------
hf2:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,020H
	DB	08CH,000H,000H,000H,08DH,08EH,00AH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,001H,000H,000H,000H,000H,001H,000H
	DB	016H,034H,08FH,090H,091H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	058H,092H,008H,03BH,000H,093H,094H,006H
	DB	000H,095H,096H,097H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,098H,099H,09AH,000H,000H,09BH,09CH
	DB	09DH,09EH,09FH,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,000H,000H,01BH
	DB	006H,000H,0A0H,0A1H,0A2H,000H,01EH,0A3H
	DB	0A4H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	0A5H,0A6H,0A7H,0A8H,0A9H,0AAH,0ABH,0ACH
	DB	0ADH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,0AEH
	DB	0AFH,000H,000H,000H,016H,0B0H,0B1H,0B2H
	DB	0B3H,000H,000H,000H,000H,000H,001H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,0B4H,0B5H
	DB	0B6H,000H,000H,000H,0B7H,0B8H,0B9H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,0BAH,0BBH
	DB	0BCH,000H,000H,000H,017H,000H,0BDH,0BEH
	DB	0BFH,015H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,001H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,0C0H,0C1H
	DB	08BH,000H,000H,000H,0C2H,0C3H,0C4H,01AH
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,0B8H,0C5H,007H,000H,0B7H
	DB	0B8H,000H,000H,007H,000H,0C6H,0C7H,0C8H
	DB	000H,000H,000H,000H,0C9H,0CAH,09FH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,020H,0CBH,0CCH,09BH,0B6H,000H,0CDH
	DB	0CEH,0CFH,026H,0D0H,0D1H,0D2H,0D3H,0D4H
	DB	000H,000H,000H,000H,0D5H,0ADH,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,028H,0D6H,0D7H,0D8H,0D9H,000H,0DAH
	DB	01AH,028H,0DBH,035H,0DCH,0DDH,0DEH,0DFH
	DB	0E0H,0E1H,0E2H,0E3H,0E4H,0E5H,09FH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,0E6H,0E7H,0E8H,0E9H
	DB	000H,000H,0EAH,0EBH,0ECH,0EDH,0EEH,0EFH
	DB	0F0H,0F1H,0F2H,0F3H,0F4H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,0F5H,0F6H,000H
	DB	000H,000H,0F7H,0F8H,0D3H,0F9H,0FAH,0FBH
	DB	0DFH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,08AH,0ACH,08BH,000H
	DB	000H,08AH,0FCH,0DDH,0FDH,0DFH,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
hf20:
	DB	000H,000H,000H,000H,001H,002H,003H,004H
	DB	005H,006H,007H,008H,009H,00AH,00BH,000H
	DB	000H,00CH,00DH,00EH,000H,000H,000H,00FH
	DB	010H,011H,012H,013H,014H,015H,000H,000H
	
	DB	000H,000H,000H,016H,017H,018H,019H,01AH
	DB	01BH,000H,003H,01CH,01DH,019H,000H,01EH
	DB	000H,000H,000H,000H,000H,01FH,020H,021H
	DB	022H,023H,024H,025H,026H,000H,000H,000H
	
	DB	000H,000H,000H,027H,028H,029H,02AH,00CH
	DB	000H,000H,000H,000H,02BH,000H,000H,000H
	DB	02CH,000H,000H,000H,02DH,02EH,02FH,030H
	DB	031H,003H,032H,033H,000H,000H,000H,000H
	
	DB	000H,000H,000H,034H,035H,036H,037H,038H
	DB	01CH,000H,000H,000H,039H,01CH,000H,000H
	DB	000H,000H,000H,03AH,03BH,03CH,01CH,03DH
	DB	003H,03EH,03FH,000H,000H,000H,000H,000H
	
	
	
	DB	000H,000H,016H,040H,041H,042H,01BH,000H
	DB	000H,043H,000H,000H,000H,044H,000H,000H
	DB	000H,00DH,045H,046H,047H,048H,049H,04AH
	DB	04BH,04CH,04DH,04EH,000H,000H,000H,000H
	
	DB	04FH,050H,051H,052H,053H,054H,01CH,01CH
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,055H,056H,057H,058H,059H,054H,05AH
	DB	05BH,057H,058H,05CH,05DH,000H,000H,000H
	
	DB	05EH,05FH,060H,061H,062H,019H,00BH,000H
	DB	000H,01CH,04AH,063H,000H,000H,000H,000H
	DB	000H,044H,064H,065H,066H,01CH,000H,067H
	DB	068H,053H,02FH,00CH,032H,033H,000H,000H
	
	DB	069H,06AH,06BH,018H,06CH,06DH,06EH,069H
	DB	04AH,06FH,070H,071H,044H,003H,000H,000H
	DB	000H,072H,003H,073H,000H,000H,000H,030H
	DB	003H,01CH,003H,003H,074H,075H,076H,000H
	
	
	
	DB	077H,078H,079H,01CH,02AH,053H,07AH,01CH
	DB	057H,07BH,07CH,07DH,07EH,03EH,000H,000H
	DB	000H,07FH,080H,081H,000H,064H,000H,000H
	DB	000H,000H,082H,083H,084H,085H,086H,000H
	
	DB	087H,088H,089H,083H,000H,02EH,02CH,054H
	DB	08AH,08BH,08CH,00EH,08DH,075H,000H,000H
	DB	000H,000H,028H,08EH,000H,000H,000H,000H
	DB	04AH,04AH,08FH,090H,091H,092H,000H,000H
	
	DB	093H,094H,030H,000H,000H,000H,095H,000H
	DB	000H,089H,096H,000H,097H,000H,000H,000H
	DB	000H,034H,035H,036H,000H,000H,000H,020H
	DB	07BH,098H,099H,09AH,09BH,000H,000H,000H
	
	DB	09CH,000H,000H,000H,000H,000H,09DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,027H,028H,09EH,000H,000H,02EH,02FH
	DB	030H,044H,085H,086H,000H,000H,000H,000H
	
	
	
	DB	04BH,000H,000H,000H,000H,000H,09FH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,01CH
	DB	03DH,0A0H,075H,000H,000H,000H,000H,000H
	
	DB	0A1H,0A2H,003H,0A3H,000H,000H,000H,000H
	DB	0A4H,0A5H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,0A6H,0A5H,0A7H
	DB	0A8H,026H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,0A9H,0A7H,0AAH,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,0ABH,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	
;--------------------------
;	íÜä‘ÉfÉÇÇ`
;	size)	20*12
;--------------------------
hf3:
	DB	000H,000H,000H,000H,000H,08EH,08FH,090H
	DB	091H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,092H,093H,094H,095H
	DB	096H,097H,090H,091H,000H,000H,000H,000H
	DB	000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,098H,099H,09AH,09BH
	DB	09CH,09DH,09EH,09FH,0A0H,08EH,0A1H,090H
	DB	091H,000H,000H,000H
	
	DB	000H,000H,08EH,08FH,098H,0A2H,0A3H,0A4H
	DB	0A5H,0A6H,0A7H,0A8H,0A9H,098H,0AAH,09FH
	DB	0ABH,000H,000H,000H
	
	
	
	DB	000H,000H,0ACH,0ADH,0AEH,0AFH,0B0H,0B1H
	DB	0B2H,0B3H,0B4H,0B5H,0B6H,0B7H,0B8H,0B9H
	DB	0BAH,0BBH,000H,000H
	
	DB	000H,000H,0BCH,0BDH,0B6H,0BEH,0BFH,0C0H
	DB	0C1H,0C2H,0C3H,0C2H,0C4H,0C5H,0C6H,09EH
	DB	0C7H,000H,000H,000H
	
	DB	000H,092H,098H,0C8H,0C9H,0CAH,0CBH,0CCH
	DB	0CDH,0CEH,0CFH,0D0H,0D1H,0D2H,09BH,0D3H
	DB	0D4H,000H,000H,000H
	
	DB	000H,098H,0A7H,0BEH,0C2H,0D5H,0D6H,0C8H
	DB	0D7H,0D8H,0D9H,0DAH,0C3H,0A6H,0DBH,0DCH
	DB	0DDH,000H,000H,000H
	
	
	
	DB	000H,0DEH,0AAH,0DFH,0E0H,0E1H,0E2H,0E3H
	DB	0E4H,0E5H,0E6H,0E7H,0E8H,0E9H,0EAH,0EBH
	DB	0A0H,000H,000H,000H
	
	DB	000H,0BCH,0ECH,0EDH,0EEH,0EFH,0F0H,0F1H
	DB	0F2H,0F3H,000H,0F4H,0F5H,0F6H,0D8H,0F7H
	DB	000H,000H,000H,000H
	
	DB	000H,000H,0BCH,0F8H,0F9H,0F7H,000H,000H
	DB	0FAH,0FBH,0FCH,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,0FDH,0FEH,0FFH,000H,000H,000H,000H
	DB	000H,000H,000H,000H
	endif
	
;-------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇ`(ç∂è„)
;-------------------------------------
flame10:
	DB	005H,006H,013H,014H,015H,016H,017H,016H
	DB	01CH,005H,002H,00AH,001H,002H,003H,00FH
	DB	010H,002H,007H,008H,002H,006H,033H,034H
	DB	035H,03CH,005H,00FH,010H,00DH,00EH,003H
	
	DB	002H,006H,033H,034H,035H,036H,037H,036H
	DB	03CH,005H,001H,002H,006H,005H,003H,011H
	DB	012H,002H,004H,001H,002H,003H,004H,003H
	DB	004H,001H,002H,011H,012H,004H,003H,003H
	
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	DB	015H,016H,017H,016H,017H,018H,019H,01AH
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	DB	035H,036H,037H,036H,037H,038H,039H,03AH
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	010H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	012H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,001H
	DB	006H,005H,00FH,010H,00BH,00CH,004H,001H
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,001H
	DB	002H,003H,011H,012H,00DH,00EH,007H,008H
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	009H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	00AH,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
;-------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇ`(âEè„)
;-------------------------------------
flame11:
	DB	002H,004H,001H,002H,003H,004H,003H,006H
	DB	006H,005H,001H,002H,003H,006H,013H,014H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	DB	000H,000H,000H,000H,000H,000H,005H,001H
	
	DB	000H,000H,000H,000H,000H,000H,005H,009H
	DB	000H,000H,000H,000H,000H,000H,005H,00AH
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	
	DB	000H,000H,000H,000H,000H,000H,005H,006H
	DB	000H,000H,000H,000H,000H,000H,005H,006H
	DB	000H,000H,000H,000H,000H,000H,005H,001H
	DB	000H,000H,000H,000H,000H,000H,005H,00FH
	
	DB	000H,000H,000H,000H,000H,000H,005H,011H
	DB	000H,000H,000H,000H,000H,000H,005H,006H
	
;-------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇ`(ç∂â∫)
;-------------------------------------
flame12:
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,01DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,01DH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,00BH
	DB	00CH,009H,003H,006H,013H,014H,015H,01AH
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,00DH
	DB	00EH,00AH,002H,006H,033H,034H,035H,03AH
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	
	DB	010H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	DB	015H,016H,017H,018H,01BH,01CH,005H,002H
	DB	004H,006H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	012H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	DB	035H,036H,037H,038H,03BH,03CH,005H,007H
	DB	008H,006H,000H,000H,000H,000H,000H,000H
	
	DB	005H,006H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,004H
	DB	001H,003H,002H,004H,004H,004H,001H,00FH
	DB	010H,006H,000H,000H,000H,000H,000H,000H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,00BH
	DB	00CH,003H,002H,004H,004H,004H,001H,011H
	DB	012H,006H,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,005H,00DH
	DB	00EH,006H,005H,004H,001H,009H,002H,004H
	DB	002H,006H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	01BH,018H,015H,014H,015H,016H,017H,018H
	DB	019H,015H,016H,01AH,01BH,018H,015H,01AH
	DB	01BH,01CH,005H,00FH,010H,00AH,006H,013H
	DB	01BH,018H,015H,014H,015H,016H,017H,018H
	
	DB	03BH,038H,035H,034H,035H,036H,037H,038H
	DB	039H,035H,036H,03AH,03BH,038H,035H,034H
	DB	03BH,03CH,005H,011H,012H,004H,006H,033H
	DB	03BH,038H,035H,034H,035H,036H,037H,038H
	
;-------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇ`(âEâ∫)
;-------------------------------------
flame13:
	DB	000H,000H,000H,000H,000H,000H,005H,00FH
	DB	000H,000H,000H,000H,000H,000H,005H,011H
	DB	000H,000H,000H,000H,000H,000H,005H,006H
	DB	000H,000H,000H,000H,000H,000H,005H,002H
	
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	DB	000H,000H,000H,000H,000H,000H,005H,009H
	DB	000H,000H,000H,000H,000H,000H,005H,00AH
	
	DB	000H,000H,000H,000H,000H,000H,005H,002H
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	DB	000H,000H,000H,000H,000H,000H,005H,006H
	
	DB	019H,015H,016H,01AH,01BH,018H,015H,01AH
	DB	039H,035H,036H,03AH,03BH,038H,035H,034H
	
;------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇa(ç∂è„)
;------------------------------------
flame14:
	DB	052H,053H,054H,055H,056H,057H,058H,059H
	DB	05AH,055H,056H,057H,058H,059H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,055H,056H,057H,058H,059H
	
	DB	05CH,049H,04AH,04BH,04CH,04DH,04EH,04FH
	DB	050H,04BH,04CH,04DH,04EH,04FH,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,04BH,04CH,04DH,04EH,04FH
	
	DB	052H,053H,054H,055H,056H,057H,058H,059H
	DB	05AH,055H,056H,057H,058H,059H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,055H,056H,057H,058H,059H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,04FH,050H,04BH,042H,043H
	DB	044H,04FH,050H,041H,042H,043H,044H,045H
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	022H,023H,024H,059H,05AH,055H,022H,023H
	DB	024H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,04FH,050H,04BH,042H,043H
	DB	044H,04FH,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	022H,023H,024H,059H,05AH,055H,022H,023H
	DB	024H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,04FH,050H,04BH,042H,043H
	DB	044H,04FH,050H,041H,042H,043H,044H,045H
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,045H,046H,041H,042H,043H
	DB	044H,04FH,050H,041H,042H,043H,044H,045H
	
;------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇa(âEè„)
;------------------------------------
flame15:
	DB	05AH,055H,056H,057H,058H,059H,05AH,05BH
	DB	050H,04BH,04CH,04DH,04EH,04FH,050H,051H
	DB	05AH,055H,056H,057H,058H,059H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
;------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇa(ç∂â∫)
;------------------------------------
flame16:
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	022H,023H,024H,025H,026H,021H,022H,023H
	DB	024H,025H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,045H,046H,041H,042H,043H
	DB	044H,045H,050H,041H,042H,043H,044H,045H
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	022H,023H,024H,025H,026H,021H,022H,023H
	DB	024H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,045H,046H,041H,042H,043H
	DB	044H,045H,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	022H,023H,024H,025H,026H,021H,022H,023H
	DB	024H,025H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	042H,043H,044H,045H,046H,041H,042H,043H
	DB	044H,045H,050H,041H,042H,043H,044H,045H
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,041H,042H,043H,044H,045H
	
	DB	052H,053H,054H,021H,022H,023H,024H,025H
	DB	026H,021H,022H,023H,024H,025H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,021H,022H,023H,024H,025H
	
	DB	05CH,049H,04AH,041H,042H,043H,044H,045H
	DB	046H,041H,042H,043H,044H,045H,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,041H,042H,043H,044H,045H
	
	
	
	DB	052H,053H,054H,055H,056H,057H,058H,059H
	DB	05AH,055H,056H,057H,058H,059H,05AH,055H
	DB	056H,057H,058H,059H,05AH,055H,056H,057H
	DB	058H,059H,05AH,055H,056H,057H,058H,059H
	
	DB	05CH,049H,04AH,04BH,04CH,04DH,04EH,04FH
	DB	050H,04BH,04CH,04DH,04EH,04FH,050H,04BH
	DB	04CH,04DH,04EH,04FH,050H,04BH,04CH,04DH
	DB	04EH,04FH,050H,04BH,04CH,04DH,04EH,04FH
	
;------------------------------------
;	ëŒêÌÉÇÅ[ÉhÇÃògÇa(âEâ∫)
;------------------------------------
flame17:
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	DB	026H,021H,022H,023H,024H,025H,05AH,05BH
	DB	046H,041H,042H,043H,044H,045H,050H,051H
	
	DB	05AH,055H,056H,057H,058H,059H,05AH,05BH
	DB	050H,04BH,04CH,04DH,04EH,04FH,050H,051H
	
;---------------------------------
;	ÇºÇ§ëÂñÇâ§à»ç~ÇÃòg
;---------------------------------
flame20:
	DB	017H,018H,019H,01AH,01BH,01CH,01DH,01EH
	DB	0E7H,0E6H,0E5H,0E4H,0E3H,0E2H,01FH,020H
	DB	021H,022H,023H,024H,0ECH,0EBH,0EAH,0E9H
	DB	0E8H,025H,019H,01AH,01BH,01CH,01DH,01EH
	
	DB	026H,027H,028H,029H,02AH,02BH,02CH,02DH
	DB	0F4H,0F3H,0F2H,0F1H,0F0H,0EFH,02EH,02FH
	DB	030H,031H,032H,033H,0F9H,0F8H,0F7H,0F6H
	DB	0F5H,034H,028H,029H,02AH,02BH,02CH,02DH
	
	DB	035H,0DFH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,037H
	DB	038H,039H,000H,000H,000H,000H,0FCH,0FBH
	DB	0FAH,03AH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,03EH
	DB	03FH,040H,041H,041H,041H,041H,0FFH,0FEH
	DB	0FDH,042H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,045H,046H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,04AH,04BH,000H,000H,000H
	DB	000H,04CH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,045H,046H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,04AH,04BH,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,045H,046H,000H,000H,000H
	DB	000H,04CH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,04AH,04BH,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,04DH,04EH
	DB	04FH,04EH,04FH,04EH,04FH,04EH,04FH,04EH
	DB	04FH,050H,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,051H,052H
	DB	053H,052H,053H,052H,053H,052H,053H,052H
	DB	053H,054H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,04CH,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,04CH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,03DH,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,04CH,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,036H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,047H,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,057H,058H
	DB	05AH,05CH,05EH,05FH,060H,061H,062H,063H
	DB	064H,047H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,065H,066H
	DB	000H,000H,000H,000H,000H,067H,068H,069H
	DB	06AH,054H,000H,000H,000H,000H,000H,000H
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,06BH,06CH
	DB	000H,000H,000H,000H,000H,06DH,06EH,06FH
	DB	070H,071H,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,072H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,073H
	DB	074H,054H,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,075H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,076H
	DB	077H,078H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,079H,07AH
	DB	07BH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,07CH,000H,000H,000H,000H,000H,000H
	
	DB	043H,044H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,07DH,07EH
	DB	07FH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,080H,000H,000H,000H,000H,000H,000H
	
	DB	048H,049H,009H,00BH,009H,00BH,009H,00BH
	DB	009H,00BH,009H,00BH,009H,00BH,081H,082H
	DB	083H,084H,085H,086H,087H,088H,089H,08AH
	DB	08BH,08CH,009H,00BH,009H,00BH,009H,00BH
	
	DB	03BH,03CH,00AH,00CH,00AH,00CH,00AH,00CH
	DB	00AH,00CH,00AH,00CH,00AH,00CH,08DH,08EH
	DB	08FH,090H,091H,05DH,092H,05BH,059H,056H
	DB	055H,078H,00AH,00CH,00AH,00CH,00AH,00CH
	
flame21:
	DB	0E7H,0E6H,0E5H,0E4H,0E3H,0E2H,0E1H,0E0H
	DB	0F4H,0F3H,0F2H,0F1H,0F0H,0EFH,0EEH,0EDH
	DB	000H,000H,000H,000H,000H,000H,035H,0DFH
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	000H,000H,000H,000H,000H,000H,048H,049H
	
	DB	000H,000H,000H,000H,000H,000H,03BH,03CH
	DB	000H,000H,000H,000H,000H,000H,043H,044H
	DB	009H,00BH,009H,00BH,009H,00BH,048H,049H
	DB	00AH,00CH,00AH,00CH,00AH,00CH,03BH,03CH
flame22:
	DB	001H,003H,019H,01AH,01BH,01CH,01DH,01EH
	DB	0E7H,0E6H,0E5H,0E4H,0E3H,0E2H,001H,003H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,003H,019H,01AH,01BH,01CH,01DH,01EH
	
	DB	003H,003H,028H,029H,02AH,02BH,02CH,02DH
	DB	0F4H,0F3H,0F2H,0F1H,0F0H,0EFH,003H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,001H,028H,029H,02AH,02BH,02CH,02DH
	
	DB	001H,001H,001H,003H,001H,003H,001H,003H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,003H,003H,003H,001H,003H,001H,003H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,003H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,002H,001H,002H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	007H,005H,007H,001H,002H,001H,007H,005H
	DB	007H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,002H,001H,002H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	007H,005H,007H,001H,002H,001H,007H,005H
	DB	007H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,002H,001H,002H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,006H,008H,006H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	007H,005H,007H,005H,007H,005H,007H,005H
	DB	007H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,006H,008H,006H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	007H,005H,007H,005H,007H,005H,007H,005H
	DB	007H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	008H,006H,008H,006H,008H,006H,008H,006H
	DB	008H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	007H,005H,007H,005H,007H,005H,007H,005H
	DB	007H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,001H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,001H,002H,008H,006H,008H,006H,008H
	
	
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,001H,002H,008H,006H,008H,006H,008H
	
	DB	001H,002H,001H,007H,005H,007H,005H,007H
	DB	005H,007H,005H,007H,005H,007H,002H,001H
	DB	003H,001H,003H,001H,003H,001H,003H,001H
	DB	003H,002H,001H,007H,005H,007H,005H,007H
	
	DB	002H,001H,002H,008H,006H,008H,006H,008H
	DB	006H,008H,006H,008H,006H,008H,001H,002H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	001H,001H,002H,008H,006H,008H,006H,008H
	
flame23:
	DB	0E7H,0E6H,0E5H,0E4H,0E3H,0E2H,001H,003H
	DB	0F4H,0F3H,0F2H,0F1H,0F0H,0EFH,003H,001H
	DB	001H,003H,001H,003H,001H,003H,001H,003H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	DB	005H,007H,005H,007H,005H,007H,005H,007H
	DB	006H,008H,006H,008H,006H,008H,006H,008H
	
;------------------------------------------
;	É~ÉbÉVÉáÉìÉÇÅ[ÉhÇÃògÇ`(ç∂è„)
;------------------------------------------
flame30:
	DB	01DH,01EH,01FH,020H,015H,016H,025H,026H
	DB	027H,028H,005H,006H,01DH,01EH,01FH,020H
	DB	00DH,00EH,01DH,01EH,01FH,020H,015H,016H
	DB	01DH,01EH,01FH,020H,005H,006H,025H,026H
	
	DB	021H,022H,023H,024H,017H,018H,029H,02AH
	DB	02BH,02CH,007H,008H,021H,022H,023H,024H
	DB	00FH,010H,021H,022H,023H,024H,017H,018H
	DB	021H,022H,023H,024H,007H,008H,029H,02AH
	
	DB	009H,00AH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,011H,02EH
	DB	031H,032H,035H,036H,031H,032H,035H,036H
	DB	039H,01AH,000H,000H,000H,000H,000H,000H
	
	DB	00BH,00CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,02FH,030H
	DB	033H,034H,037H,030H,033H,034H,037H,030H
	DB	033H,03CH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	003H,003H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,003H,000H,000H,000H,000H,000H,000H
	
	DB	004H,004H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,000H
	DB	000H,000H,000H,007H,008H,000H,000H,000H
	DB	000H,004H,000H,000H,000H,000H,000H,000H
	
	DB	00DH,00EH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,001H,000H
	DB	000H,000H,000H,001H,001H,000H,000H,000H
	DB	000H,001H,000H,000H,000H,000H,000H,000H
	
	DB	00FH,010H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,002H,000H
	DB	000H,000H,000H,002H,002H,000H,000H,000H
	DB	000H,002H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,000H
	DB	000H,000H,000H,005H,006H,000H,000H,000H
	DB	000H,003H,000H,000H,000H,000H,000H,000H
	
	DB	013H,014H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,000H
	DB	000H,000H,000H,007H,008H,000H,000H,000H
	DB	000H,004H,000H,000H,000H,000H,000H,000H
	
	DB	015H,016H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,009H,00AH
	DB	00DH,00EH,015H,016H,00DH,00EH,015H,016H
	DB	009H,00AH,000H,000H,000H,000H,000H,000H
	
	DB	017H,018H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,00BH,00CH
	DB	00FH,010H,017H,018H,00FH,010H,017H,018H
	DB	00BH,00CH,000H,000H,000H,000H,000H,000H
	
	
	
	DB	019H,01AH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,003H,000H,000H,000H,000H,000H,000H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,004H,000H,000H,000H,000H,000H,000H
	
flame30c:
	col	2,	2,	2,	2,	0,	0,	1,	1
	col	1,	1,	0,	0,	1,	1,	1,	1
	col	2,	2,	1,	1,	1,	1,	2,	2
	col	1,	1,	1,	1,	0,	0,	1,	1
	
	col	2,	2,	2,	2,	0,	0,	1,	1
	col	1,	1,	0,	0,	1,	1,	1,	1
	col	2,	2,	1,	1,	1,	1,	2,	2
	col	1,	1,	1,	1,	0,	0,	1,	1
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	1,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	1,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	2,	2,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	2,	2,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	0
	col	0,	0,	0,	2,	2,	0,	0,	0
	col	0,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	0
	col	0,	0,	0,	2,	2,	0,	0,	0
	col	0,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	1
	col	0,	0,	2,	2,	2,	2,	0,	0
	col	1,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	1
	col	0,	0,	2,	2,	2,	2,	0,	0
	col	1,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
;------------------------------------------
;	É~ÉbÉVÉáÉìÉÇÅ[ÉhÇÃògÇ`(âEè„)
;------------------------------------------
flame31:
	DB	027H,028H,00DH,00EH,01DH,01EH,01FH,020H
	DB	02BH,02CH,00FH,010H,021H,022H,023H,024H
	DB	000H,000H,000H,000H,000H,000H,009H,00AH
	DB	000H,000H,000H,000H,000H,000H,00BH,00CH
	
	DB	000H,000H,000H,000H,000H,000H,003H,003H
	DB	000H,000H,000H,000H,000H,000H,004H,004H
	DB	000H,000H,000H,000H,000H,000H,015H,016H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	
	DB	000H,000H,000H,000H,000H,000H,019H,01AH
	DB	000H,000H,000H,000H,000H,000H,01BH,01CH
	DB	000H,000H,000H,000H,000H,000H,00DH,00EH
	DB	000H,000H,000H,000H,000H,000H,00FH,010H
	
	DB	000H,000H,000H,000H,000H,000H,011H,012H
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	
flame31c:
	col	1,	1,	0,	0,	2,	2,	2,	2
	col	1,	1,	0,	0,	2,	2,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	
	col	0,	0,	0,	0,	0,	0,	1,	2
	col	0,	0,	0,	0,	0,	0,	1,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	0,	0,	0,	0,	0,	0,	2,	2
	
;--------------------------------------------
;	É~ÉbÉVÉáÉìÉÇÅ[ÉhÇÃògÇ`(ç∂â∫)
;--------------------------------------------
flame32:
	DB	003H,003H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,002H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,002H,000H,000H,000H,000H,000H,000H
	
	DB	004H,004H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,004H,000H,000H,000H,000H,000H,000H
	
	DB	009H,00AH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,002H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,002H,000H,000H,000H,000H,000H,000H
	
	DB	00BH,00CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,003H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	00DH,00EH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,004H,000H,000H,000H,000H,000H,000H
	
	DB	00FH,010H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,002H,004H
	DB	002H,004H,002H,002H,002H,002H,004H,002H
	DB	004H,002H,000H,000H,000H,000H,000H,000H
	
	DB	011H,012H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,001H
	DB	025H,026H,027H,028H,01DH,01EH,01FH,020H
	DB	001H,003H,000H,000H,000H,000H,000H,000H
	
	DB	013H,014H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,002H
	DB	029H,02AH,02BH,02CH,021H,022H,023H,024H
	DB	002H,004H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	015H,016H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,001H,003H
	DB	005H,006H,005H,006H,009H,00AH,009H,00AH
	DB	003H,001H,000H,000H,000H,000H,000H,000H
	
	DB	017H,018H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,002H,004H
	DB	007H,008H,007H,008H,00BH,00CH,00BH,00CH
	DB	004H,002H,000H,000H,000H,000H,000H,000H
	
	DB	019H,01AH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,003H,001H
	DB	025H,026H,027H,028H,01DH,01EH,01FH,020H
	DB	001H,003H,000H,000H,000H,000H,000H,000H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,004H,002H
	DB	029H,02AH,02BH,02CH,021H,022H,023H,024H
	DB	002H,004H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	005H,006H,025H,026H,027H,028H,01DH,01EH
	DB	01FH,020H,025H,026H,027H,028H,005H,006H
	DB	02DH,02EH,031H,032H,035H,036H,039H,03AH
	DB	005H,006H,025H,026H,027H,028H,01DH,01EH
	
	DB	007H,008H,029H,02AH,02BH,02CH,021H,022H
	DB	023H,024H,029H,02AH,02BH,02CH,007H,008H
	DB	02FH,030H,033H,034H,037H,038H,03BH,03CH
	DB	007H,008H,029H,02AH,02BH,02CH,021H,022H
	
flame32c:
	col	2,	1,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	2,	1,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	2,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	2,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	1
	col	0,	0,	1,	0,	0,	1,	0,	0
	col	1,	1,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	2,	2,	2,	2,	1,	1,	1,	1
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	2,	2,	2,	2,	1,	1,	1,	1
	col	0,	0,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	1,	1,	0,	0,	0,	0,	1,	1
	col	2,	2,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	2,	2
	col	1,	1,	0,	0,	0,	0,	1,	1
	col	2,	2,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	1
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	1,	1,	0,	0,	0,	0,	0,	0
	
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	1,	1
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	1,	1,	0,	0,	0,	0,	0,	0
	
	col	2,	2,	2,	2,	2,	2,	1,	1
	col	1,	1,	1,	1,	1,	1,	0,	0
	col	2,	2,	2,	2,	2,	2,	2,	2
	col	0,	0,	1,	1,	1,	1,	1,	1
	
	col	2,	2,	2,	2,	2,	2,	1,	1
	col	1,	1,	1,	1,	1,	1,	0,	0
	col	2,	2,	2,	2,	2,	2,	2,	2
	col	0,	0,	1,	1,	1,	1,	1,	1
	
;------------------------------------------
;	É~ÉbÉVÉáÉìÉÇÅ[ÉhÇÃògÇ`(âEâ∫)
;------------------------------------------
flame33:
	DB	000H,000H,000H,000H,000H,000H,003H,003H
	DB	000H,000H,000H,000H,000H,000H,004H,004H
	DB	000H,000H,000H,000H,000H,000H,009H,00AH
	DB	000H,000H,000H,000H,000H,000H,00BH,00CH
	
	DB	000H,000H,000H,000H,000H,000H,015H,016H
	DB	000H,000H,000H,000H,000H,000H,017H,018H
	DB	000H,000H,000H,000H,000H,000H,019H,01AH
	DB	000H,000H,000H,000H,000H,000H,01BH,01CH
	
	DB	000H,000H,000H,000H,000H,000H,00DH,00EH
	DB	000H,000H,000H,000H,000H,000H,00FH,010H
	DB	000H,000H,000H,000H,000H,000H,011H,012H
	DB	000H,000H,000H,000H,000H,000H,013H,014H
	
	DB	01FH,020H,025H,026H,027H,028H,005H,006H
	DB	023H,024H,029H,02AH,02BH,02CH,007H,008H
	
flame33c:
	col	0,	0,	0,	0,	0,	0,	1,	2
	col	0,	0,	0,	0,	0,	0,	1,	2
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	0,	0,	0,	0,	0,	0,	0,	0
	col	1,	1,	2,	2,	2,	2,	2,	2
	col	1,	1,	2,	2,	2,	2,	2,	2
	
;------------------------------------------
;	É~ÉbÉVÉáÉìÉÇÅ[ÉhÇÃògÇ`(âEâ∫)
;------------------------------------------
flame34:
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,073H,072H,073H,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06CH,06DH,06CH,071H,070H,071H,06CH,06DH
	DB	06CH,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,073H,072H,073H,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06CH,06DH,06CH,071H,070H,071H,06CH,06DH
	DB	06CH,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,073H,072H,073H,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
;
;
;
flame35:
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
;
;
;
flame36:
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,06CH,06DH
	DB	06CH,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,06CH,06DH
	DB	06CH,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,06EH,06FH
	DB	06EH,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,06CH,06DH
	DB	06CH,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
	
	
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	070H,071H,070H,071H,070H,071H,070H,071H
	DB	070H,071H,070H,06DH,06CH,06DH,06CH,06DH
	
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	072H,073H,072H,073H,072H,073H,072H,073H
	DB	072H,073H,072H,06FH,06EH,06FH,06EH,06FH
	
;
;
;
flame37:
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
	DB	06CH,06DH,06CH,06DH,06CH,06DH,070H,071H
	DB	06EH,06FH,06EH,06FH,06EH,06FH,072H,073H
	
;----------------------------
;	ÇrÇdÇfÇ`ÉçÉS
;----------------------------
sega0:
	dc.b	$01,$02,$03,$04,$05,$06,$07,$08
	dc.b	$09,$0a,$0b,$00
	dc.b	$0c,$0d,$0e,$0f,$10,$11,$12,$13
	dc.b	$14,$15,$16,$17
	dc.b	$18,$19,$1a,$1b,$1c,$1d,$1e,$1f
	dc.b	$20,$21,$22,$23
	dc.b	$24,$25,$26,$27,$28,$29,$2a,$2b
	dc.b	$2c,$2d,$2e,$2f
	
;-------------------------------
;	ÉãÅ[Éãê‡ñæÉfÉÇ#0
;	size)	1*17
;-------------------------------
explain0:
	dc.b	$29,	$3b,	$4d,	$5f,	$71,	$83,	$95,	$a7
	dc.b	$18,	$29,	$3b,	$4d,	$5f,	$71,	$83,	$95
	dc.b	$a7
	
;-------------------------------
;	ÉãÅ[Éãê‡ñæÉfÉÇ#1
;	size)	23*7
;-------------------------------
explain1:
	dc.b	$18,$11,$12,$13,$14,$15,$16,$17,$18,$11,$12,$13
	dc.b	$14,$15,$16,$17,$18,$11,$12,$13,$14,$15,$16
	
	dc.b	$29,$22,$23,$24,$25,$26,$27,$28,$29,$22,$23,$24
	dc.b	$25,$26,$27,$28,$29,$22,$23,$24,$25,$26,$27
	
	dc.b	$3b,$34,$35,$36,$37,$38,$39,$3a,$3b,$34,$35,$36
	dc.b	$37,$38,$39,$3a,$3b,$34,$35,$36,$37,$38,$39
	
	dc.b	$4d,$46,$47,$48,$49,$4a,$4b,$4c,$4d,$46,$47,$48
	dc.b	$49,$4a,$4b,$4c,$4d,$46,$47,$48,$49,$4a,$4b
	
	dc.b	$5f,$58,$59,$5a,$5b,$5c,$5d,$5e,$5f,$58,$59,$5a
	dc.b	$5b,$5c,$5d,$5e,$5f,$58,$59,$5a,$5b,$5c,$5d
	
	dc.b	$71,$6a,$6b,$6c,$6d,$6e,$6f,$70,$71,$6a,$6b,$6c
	dc.b	$6d,$6e,$6f,$70,$71,$6a,$6b,$6c,$6d,$6e,$6f
	
	dc.b	$83,$7c,$7d,$7e,$7f,$80,$81,$82,$83,$7c,$7d,$7e
	dc.b	$7f,$80,$81,$82,$83,$7c,$7d,$7e,$7f,$80,$81
	
	dc.b	$95,$8e,$8f,$90,$91,$92,$93,$94,$95,$8e,$8f,$90
	dc.b	$91,$92,$93,$94,$95,$8e,$8f,$90,$91,$92,$93
	
;-----------------------------
;	ÉÅÉjÉÖÅ[#0
;	size)	30*22
;-----------------------------
menu00:
	DB	000H,000H,000H,000H,000H,000H,001H,002H
	DB	000H,000H,000H,000H,000H,000H,000H,003H
	DB	004H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H
	
	DB	000H,005H,006H,007H,008H,009H,00AH,00BH
	DB	00CH,007H,008H,009H,00DH,007H,008H,00EH
	DB	00FH,007H,008H,009H,00DH,010H,00CH,007H
	DB	008H,009H,00DH,011H,012H,000H
	
	DB	000H,013H,014H,015H,016H,017H,018H,019H
	DB	01AH,015H,016H,017H,018H,015H,016H,017H
	DB	018H,015H,016H,017H,018H,01BH,01CH,015H
	DB	016H,017H,018H,01DH,01EH,000H
	
	DB	000H,01FH,020H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,022H,023H,021H
	DB	021H,021H,021H,024H,025H,000H
	
	
	
	DB	000H,026H,027H,021H,080H,081H,082H,083H
	DB	084H,085H,086H,087H,088H,089H,08AH,08BH
	DB	08CH,08DH,08EH,08FH,090H,091H,092H,093H
	DB	094H,095H,096H,028H,027H,000H
	
	DB	000H,029H,02AH,02BH,0A0H,0A1H,0A2H,0A3H
	DB	0A4H,0A5H,0A6H,0A7H,0A8H,0A9H,0AAH,0ABH
	DB	0ACH,0ADH,0AEH,0AFH,0B0H,0B1H,0B2H,0B3H
	DB	0B4H,0B5H,0B6H,02CH,02DH,000H
	
	DB	000H,02EH,02FH,030H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,031H,032H,000H
	
	DB	033H,034H,035H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,036H,035H,000H
	
	
	
	DB	037H,038H,039H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,03AH,039H,000H
	
	DB	000H,029H,02DH,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,03BH,03CH,03DH,03EH
	
	DB	000H,02EH,032H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,03FH,040H,041H,042H
	
	DB	000H,043H,035H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,036H,035H,000H
	
	
	
	DB	000H,044H,039H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,03AH,039H,000H
	
	DB	000H,045H,046H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,047H,046H,000H
	
	DB	000H,048H,025H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,049H,04AH,04BH
	
	DB	000H,043H,035H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,036H,04CH,04DH
	
	
	
	DB	000H,044H,039H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,03AH,039H,000H
	
	DB	000H,04EH,04FH,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,050H,04FH,000H
	
	DB	000H,051H,052H,021H,021H,021H,021H,021H
	DB	021H,021H,053H,054H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,055H,056H,000H
	
	DB	000H,057H,058H,007H,008H,009H,00DH,007H
	DB	008H,009H,059H,05AH,00CH,007H,008H,009H
	DB	00DH,007H,008H,009H,00DH,010H,00CH,009H
	DB	00DH,010H,00CH,05BH,05CH,000H
	
	
	
	DB	000H,05DH,05EH,05FH,060H,061H,062H,063H
	DB	064H,061H,062H,065H,066H,05FH,061H,062H
	DB	062H,05FH,060H,061H,062H,065H,063H,064H
	DB	062H,065H,066H,067H,068H,000H
	
	DB	000H,000H,000H,000H,000H,000H,000H,069H
	DB	06AH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,069H,06AH
	DB	000H,000H,000H,000H,000H,000H
	
;-----------------------------
;	ÉÇÅ[ÉhëIë
;	size)	24x02
;-----------------------------
mode00:
	include	.\INC\msg_0.map
mode01:
	include	.\INC\msg_1.map
mode02:
	include	.\INC\msg_2.map
mode03:
	include	.\INC\msg_3.map
mode04:
	include	.\INC\msg_4.map
mode05:
	include	.\INC\msg_5.map
	
;----------------------------
;	ÉåÉxÉãëIë(ç∂)
;	size)	32*23
;----------------------------
	if 0
menu01:
	DB	000H,000H,000H,000H,000H,000H,001H,002H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,003H,004H,000H,000H,000H,000H,000H
	
	DB	000H,005H,006H,007H,008H,009H,00AH,00BH
	DB	00CH,007H,00CH,008H,00CH,008H,008H,009H
	DB	00CH,008H,009H,010H,010H,00DH,008H,009H
	DB	008H,00EH,00FH,007H,008H,009H,00DH,010H
	
	DB	000H,013H,014H,015H,016H,017H,018H,019H
	DB	01AH,015H,018H,016H,018H,016H,016H,017H
	DB	018H,016H,017H,016H,017H,018H,016H,017H
	DB	016H,017H,018H,015H,016H,017H,018H,01BH
	
	DB	000H,01FH,020H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,022H
	
	
	
	DB	000H,026H,027H,021H,021H,021H,021H,021H
	DB	097H,098H,099H,09AH,09BH,09CH,086H,087H
	DB	088H,089H,08AH,08BH,08CH,08DH,08EH,08FH
	DB	090H,091H,092H,093H,094H,095H,096H,021H
	
	DB	000H,029H,02AH,02BH,021H,021H,021H,021H
	DB	0B7H,0B8H,0B9H,0BAH,0BBH,0BCH,0A6H,0A7H
	DB	0A8H,0A9H,0AAH,0ABH,0ACH,0ADH,0AEH,0AFH
	DB	0B0H,0B1H,0B2H,0B3H,0B4H,0B5H,0B6H,021H
	
	DB	000H,02EH,02FH,030H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	
	DB	033H,034H,035H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,06BH,06CH,06DH,06EH,06FH,070H,021H
	DB	021H,021H,021H,021H,06BH,06CH,06DH,06EH
	
	
	
	DB	037H,038H,039H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,029H,02DH,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,02EH,032H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,043H,035H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,072H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,073H,000H,000H,000H,000H,000H,000H
	
	
	
	DB	000H,044H,039H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,045H,046H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,048H,025H,021H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,021H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	000H,021H,000H,000H,000H,000H,000H,000H
	
	DB	000H,043H,035H,021H,021H,0C0H,0C1H,0C2H
	DB	0C3H,0C4H,0C5H,0C6H,0C7H,021H,021H,021H
	DB	021H,0C8H,0C9H,0CAH,0CBH,0CCH,0CDH,021H
	DB	021H,021H,021H,021H,0CEH,0CFH,0D0H,0D1H
	
	
	
	DB	000H,044H,039H,021H,021H,0E0H,0E1H,0E2H
	DB	0E3H,0E4H,0E5H,0E6H,0E7H,021H,021H,021H
	DB	021H,0E8H,0E9H,0EAH,0EBH,0ECH,0EDH,021H
	DB	021H,021H,021H,021H,0EEH,0EFH,0F0H,0F1H
	
	DB	000H,04EH,04FH,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	
	DB	000H,026H,027H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	
	DB	000H,051H,052H,021H,021H,021H,021H,021H
	DB	021H,021H,053H,054H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	DB	021H,021H,021H,021H,021H,021H,021H,021H
	
	
	
	DB	000H,057H,058H,007H,008H,009H,00DH,007H
	DB	008H,009H,059H,05AH,00CH,007H,008H,009H
	DB	008H,009H,00DH,010H,05BH,059H,05AH,008H
	DB	007H,008H,00DH,007H,008H,009H,00DH,010H
	
	DB	000H,05DH,05EH,05FH,060H,061H,062H,063H
	DB	064H,061H,062H,065H,066H,05FH,060H,061H
	DB	060H,061H,062H,065H,060H,061H,062H,060H
	DB	063H,064H,062H,05FH,060H,061H,062H,065H
	
	DB	000H,000H,000H,000H,000H,000H,000H,069H
	DB	06AH,000H,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	069H,06AH,000H,000H,000H,000H,000H,000H
	
;----------------------------
;	ÉåÉxÉãëIë(âE)
;	size)	8*23
;----------------------------
menu02:
	DB	000H,000H,000H,000H,000H,000H,000H,000H
	DB	00CH,007H,008H,009H,00DH,011H,012H,000H
	DB	01CH,015H,016H,017H,018H,01DH,01EH,000H
	DB	023H,021H,021H,021H,021H,024H,025H,000H
	
	DB	021H,021H,021H,021H,021H,028H,027H,000H
	DB	021H,021H,021H,021H,021H,02CH,02DH,000H
	DB	021H,021H,021H,021H,021H,031H,032H,000H
	DB	06FH,071H,021H,021H,021H,036H,035H,000H
	
	DB	000H,000H,000H,000H,021H,03AH,039H,000H
	DB	000H,000H,000H,000H,03BH,03CH,03DH,03EH
	DB	000H,000H,000H,000H,03FH,040H,041H,042H
	DB	000H,000H,000H,000H,021H,036H,035H,000H
	
	DB	000H,000H,000H,000H,021H,03AH,039H,000H
	DB	000H,000H,000H,000H,021H,047H,046H,000H
	DB	000H,000H,000H,000H,021H,049H,04AH,04BH
	DB	0C6H,0C7H,021H,021H,021H,036H,04CH,04DH
	
	DB	0E6H,0E7H,021H,021H,021H,03AH,039H,000H
	DB	021H,021H,021H,021H,021H,02CH,02DH,000H
	DB	021H,021H,021H,021H,021H,031H,032H,000H
	DB	021H,021H,021H,021H,021H,055H,056H,000H
	
	DB	00CH,009H,00DH,010H,00CH,05BH,05CH,000H
	DB	063H,064H,062H,065H,066H,067H,068H,000H
	DB	069H,06AH,000H,000H,000H,000H,000H,000H
	endif	
;-------------------------------------------------------------------- ;
	
