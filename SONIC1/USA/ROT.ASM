	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.public	rot,mode256,m256sub,rotinit

;------------------------------------------------------------------------------
rotinit:
		clr.w	rotdir
		move.w	#$100,rotspd
		move.w	#256,zoomsize
		move.l	#$00000000,screenx
		move.l	#$00000000,screeny
		bsr.w	vraminit

		lea	rotcgdt+$100,a1
		lea	rottbl,a0
		move.w	#16*31-1,d0
	?loop:
		move.l	(a0),(a1)+
		move.l	4(a0),(a1)+
		move.l	8(a0),(a1)+
		move.l	12(a0),(a1)+
		dbra	d0,?loop

		lea	rotmapwk,a1
		lea	rotmap,a0
		move.w	#16-1,d0
	?loop2:
		move.l	(a0)+,(a1)
		move.l	(a0)+,4(a1)
		move.l	(a0)+,8(a1)
		move.l	(a0)+,12(a1)
		adda.w	#$100,a1
		dbra	d0,?loop2

		rts
rottbl:
	dc.w	$0011,$2233,$4455,$6677,$8899,$aabb,$ccdd,$eeff
rotmap:
	dc.b	01,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	00,01,00,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	00,00,01,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	00,00,00,01,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,01,00,00,00,00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,01,00,00,00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,01,00,00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,01,00,00,00,00,00,00,00,00
	dc.b	01,01,01,01,01,01,01,01,01,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00,00,01,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00,00,00,01,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00,00,00,00,01,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00,00,00,00,00,01,00,00,00
	dc.b	00,00,00,00,00,00,00,00,00,00,00,00,00,01,00,00
	dc.b	00,00,00,00,00,00,00,00,00,00,00,00,00,00,01,00
	dc.b	01,01,01,01,01,01,01,01,01,01,01,01,01,01,01,01

vraminit:
	svram	$c000
	bsr.w	?sub
	svram	$e000
?sub:
	lea	vdp_data,a6
	moveq	#0,d0
	move.w	#28-1,d2
?loop:
	move.w	#32-1,d1
?loop2:
	move.w	d0,(a6)
	addi.w	#28,d0
	dbra	d1,?loop2
	move.w	#32-1,d1
?loop3:
	move.w	#0,(a6)
	dbra	d1,?loop3
	subi.w	#28*32-1,d0
	dbra	d2,?loop
	rts

;------------------------------------------------------------------------------
rot:
;
; 256 dot mode
;
mode256:
		move.w	rotdir,d0
		add.w	rotspd,d0
		move.w	d0,rotdir
		bsr	sin
		move.w	zoomsize,d4
		muls	d4,d4
		asr.l	#8,d4
		move.w	d4,d5
		move.w	d4,d6

		muls	d4,d0
		asr.l	#6,d0
		muls	d5,d1
		asr.l	#6,d1
		muls	d6,d2
		asr.l	#6,d2
		muls	d4,d3
		asr.l	#6,d3

		movem.l	d2-d3,-(sp)

		lea	rotbuf,a0
		moveq.l	#0,d2
		moveq.l	#0,d3
		moveq.l	#0,d4
		moveq.l	#0,d5
		move.w	#254,d7
m256setbufl:
		add.l	d0,d2		;$0081_0000
		add.l	d1,d3		;$0100_0000
		move.l	d5,d6
		move.l	d2,d4		;$0081_0000
		move.l	d3,d5		;$0100_0000
		swap	d4		;$0000_0081
		move.w	d4,d5		;$0100_0081
		asl.w	#8,d5		;$0100_8100
		asr.l	#8,d5		;$0001_0081
		sub.l	d5,d6		;$0000_0000
		move.w	d6,(a0)+
		dbra	d7,m256setbufl

		movem.l	(sp)+,d2-d3

		add.l	d2,d0
		add.l	d3,d1
		asl.l	#7,d0
		asl.l	#7,d1
		neg.l	d0
		neg.l	d1
		add.l	screenx,d0
		add.l	screeny,d1
		addi.l	#$00800000,d1

		movea.l	d2,a5
		movea.l	d3,a6
		move.b	#$f0,d2
		move.b	#$0f,d3
		lea	vdp_data,a4
		lea	rotmapwk+$800,a2
		lea	$000*$20,a1
		lea	rotcgdt,a0
		move.w	#224-1,d7
m256loop:
		move.w	d7,-(sp)
		move.l	d0,d4
		move.l	d1,d5
		swap	d4
		move.w	d4,d5
		lsl.w	#8,d5
		lsr.l	#8,d5
		lea	rotbuf,a3

		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub

		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub
		bsr.w	m256sub

		add.l	a5,d0
		add.l	a6,d1
		sub.l	#$7000-4,a1
		move.w	(sp)+,d7
		dbra	d7,m256loop

		rts

		moveq	#0,d4
		move.w	a1,d4
		lsl.l	#2,d4
		lsr.w	#2,d4
		ori.w	#$4000,d4
		swap	d4
		di
		move.l	d4,4(a4)
		move.l	d7,(a4)
		ei
		adda.w	#$0380,a1

m256sub:
		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d7
		and.b	d2,d7
		sub.w	(a3)+,d5

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d4
		and.b	d3,d4
		sub.w	(a3)+,d5
		or.b	d4,d7
		lsl.l	#8,d7

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d7
		and.b	d2,d7
		sub.w	(a3)+,d5

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d4
		and.b	d3,d4
		sub.w	(a3)+,d5
		or.b	d4,d7
		lsl.l	#8,d7

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d7
		and.b	d2,d7
		sub.w	(a3)+,d5

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d4
		and.b	d3,d4
		sub.w	(a3)+,d5
		or.b	d4,d7
		lsl.l	#8,d7

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d7
		and.b	d2,d7
		sub.w	(a3)+,d5

		move.w	d5,d4
		asr.w	#4,d4
		move.w	d4,d6
		andi.w	#$ff0f,d4
		move.b	(a2,d4.w),d4	;read block no
		lsl.w	#8,d4		;block no*$100
		andi.w	#$00f0,d6
		add.w	d6,d4		;block yposi add
		move.w	d5,d6
		andi.w	#$000f,d6
		add.w	d6,d4		;block xposi add
		move.b	(a0,d4.w),d4
		and.b	d3,d4
		sub.w	(a3)+,d5
		or.b	d4,d7

		moveq	#0,d4
		move.w	a1,d4
		lsl.l	#2,d4
		lsr.w	#2,d4
		ori.w	#$4000,d4
		swap	d4
		di
		move.l	d4,4(a4)
		move.l	d7,(a4)
		ei
		adda.w	#$0380,a1
		rts

;-------------------------------------------------------
;	sin data calculate program
;
;		input	(word)	d0 = kakudo ($000~$fff)
;		output	(word)	d0 = sin data ($c000~$0~$4000)
;-------------------------------------------------------
sin:
		lsr.w	#4,d0
		btst	#11,d0
		bne	sin2
		btst	#10,d0
		bne	sin1
		and.w	#$3FE,d0
		move.w	sintbl(pc,d0.w),d1
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d0
		move.w	d0,d3
		move.w	d1,d2
		neg.w	d2
		rts
sin1:
		and.w	#$3FE,d0
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d1
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d0
		neg.w	d0
		move.w	d0,d3
		move.w	d1,d2
		neg.w	d2
		rts
sin2:
		btst	#10,d0
		bne	sin3
		and.w	#$3FE,d0
		move.w	sintbl(pc,d0.w),d1
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d0
		move.w	d1,d2
		neg.w	d0
		neg.w	d1
		move.w	d0,d3
		rts
sin3:
		and.w	#$3FE,d0
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d1
		neg.w	d0
		add.w	#$400,d0
		move.w	sintbl(pc,d0.w),d0
		move.w	d0,d3
		move.w	d1,d2
		neg.w	d1
		rts

sintbl:
		dc.w	$0000,$0032,$0065,$0097,$00C9,$00FB,$012E,$0160
		dc.w	$0192,$01C4,$01F7,$0229,$025B,$028D,$02C0,$02F2
		dc.w	$0324,$0356,$0388,$03BB,$03ED,$041F,$0451,$0483
		dc.w	$04B5,$04E7,$051A,$054C,$057E,$05B0,$05E2,$0614
		dc.w	$0646,$0678,$06AA,$06DC,$070E,$0740,$0772,$07A4
		dc.w	$07D6,$0807,$0839,$086B,$089D,$08CF,$0901,$0932
		dc.w	$0964,$0996,$09C7,$09F9,$0A2B,$0A5C,$0A8E,$0AC0
		dc.w	$0AF1,$0B23,$0B54,$0B85,$0BB7,$0BE8,$0C1A,$0C4B
		dc.w	$0C7C,$0CAE,$0CDF,$0D10,$0D41,$0D72,$0DA4,$0DD5
		dc.w	$0E06,$0E37,$0E68,$0E99,$0ECA,$0EFB,$0F2B,$0F5C
		dc.w	$0F8D,$0FBE,$0FEE,$101F,$1050,$1080,$10B1,$10E1
		dc.w	$1112,$1142,$1173,$11A3,$11D3,$1204,$1234,$1264
		dc.w	$1294,$12C4,$12F4,$1324,$1354,$1384,$13B4,$13E4
		dc.w	$1413,$1443,$1473,$14A2,$14D2,$1501,$1531,$1560
		dc.w	$1590,$15BF,$15EE,$161D,$164C,$167C,$16AB,$16DA
		dc.w	$1709,$1737,$1766,$1795,$17C4,$17F2,$1821,$184F
		dc.w	$187E,$18AC,$18DB,$1909,$1937,$1965,$1993,$19C1
		dc.w	$19EF,$1A1D,$1A4B,$1A79,$1AA7,$1AD4,$1B02,$1B30
		dc.w	$1B5D,$1B8A,$1BB8,$1BE5,$1C12,$1C3F,$1C6C,$1C99
		dc.w	$1CC6,$1CF3,$1D20,$1D4D,$1D79,$1DA6,$1DD3,$1DFF
		dc.w	$1E2B,$1E58,$1E84,$1EB0,$1EDC,$1F08,$1F34,$1F60
		dc.w	$1F8C,$1FB7,$1FE3,$200F,$203A,$2065,$2091,$20BC
		dc.w	$20E7,$2112,$213D,$2168,$2193,$21BE,$21E8,$2213
		dc.w	$223D,$2268,$2292,$22BC,$22E7,$2311,$233B,$2365
		dc.w	$238E,$23B8,$23E2,$240B,$2435,$245E,$2488,$24B1
		dc.w	$24DA,$2503,$252C,$2555,$257E,$25A6,$25CF,$25F8
		dc.w	$2620,$2648,$2671,$2699,$26C1,$26E9,$2711,$2738
		dc.w	$2760,$2788,$27AF,$27D6,$27FE,$2825,$284C,$2873
		dc.w	$289A,$28C1,$28E7,$290E,$2935,$295B,$2981,$29A7
		dc.w	$29CE,$29F4,$2A1A,$2A3F,$2A65,$2A8B,$2AB0,$2AD6
		dc.w	$2AFB,$2B20,$2B45,$2B6A,$2B8F,$2BB4,$2BD8,$2BFD
		dc.w	$2C21,$2C46,$2C6A,$2C8E,$2CB2,$2CD6,$2CFA,$2D1E
		dc.w	$2D41,$2D65,$2D88,$2DAB,$2DCF,$2DF2,$2E15,$2E37
		dc.w	$2E5A,$2E7D,$2E9F,$2EC2,$2EE4,$2F06,$2F28,$2F4A
		dc.w	$2F6C,$2F8D,$2FAF,$2FD0,$2FF2,$3013,$3034,$3055
		dc.w	$3076,$3097,$30B8,$30D8,$30F9,$3119,$3139,$3159
		dc.w	$3179,$3199,$31B9,$31D8,$31F8,$3217,$3236,$3255
		dc.w	$3274,$3293,$32B2,$32D0,$32EF,$330D,$332C,$334A
		dc.w	$3368,$3386,$33A3,$33C1,$33DF,$33FC,$3419,$3436
		dc.w	$3453,$3470,$348D,$34AA,$34C6,$34E2,$34FF,$351B
		dc.w	$3537,$3553,$356E,$358A,$35A5,$35C1,$35DC,$35F7
		dc.w	$3612,$362D,$3648,$3662,$367D,$3697,$36B1,$36CB
		dc.w	$36E5,$36FF,$3718,$3732,$374B,$3765,$377E,$3797
		dc.w	$37B0,$37C8,$37E1,$37F9,$3812,$382A,$3842,$385A
		dc.w	$3871,$3889,$38A1,$38B8,$38CF,$38E6,$38FD,$3914
		dc.w	$392B,$3941,$3958,$396E,$3984,$399A,$39B0,$39C5
		dc.w	$39DB,$39F0,$3A06,$3A1B,$3A30,$3A45,$3A59,$3A6E
		dc.w	$3A82,$3A97,$3AAB,$3ABF,$3AD3,$3AE6,$3AFA,$3B0E
		dc.w	$3B21,$3B34,$3B47,$3B5A,$3B6D,$3B7F,$3B92,$3BA4
		dc.w	$3BB6,$3BC8,$3BDA,$3BEC,$3BFD,$3C0F,$3C20,$3C31
		dc.w	$3C42,$3C53,$3C64,$3C74,$3C85,$3C95,$3CA5,$3CB5
		dc.w	$3CC5,$3CD5,$3CE4,$3CF4,$3D03,$3D12,$3D21,$3D30
		dc.w	$3D3F,$3D4D,$3D5B,$3D6A,$3D78,$3D86,$3D93,$3DA1
		dc.w	$3DAF,$3DBC,$3DC9,$3DD6,$3DE3,$3DF0,$3DFC,$3E09
		dc.w	$3E15,$3E21,$3E2D,$3E39,$3E45,$3E50,$3E5C,$3E67
		dc.w	$3E72,$3E7D,$3E88,$3E92,$3E9D,$3EA7,$3EB1,$3EBB
		dc.w	$3EC5,$3ECF,$3ED8,$3EE2,$3EEB,$3EF4,$3EFD,$3F06
		dc.w	$3F0F,$3F17,$3F20,$3F28,$3F30,$3F38,$3F40,$3F47
		dc.w	$3F4F,$3F56,$3F5D,$3F64,$3F6B,$3F72,$3F78,$3F7F
		dc.w	$3F85,$3F8B,$3F91,$3F97,$3F9C,$3FA2,$3FA7,$3FAC
		dc.w	$3FB1,$3FB6,$3FBB,$3FBF,$3FC4,$3FC8,$3FCC,$3FD0
		dc.w	$3FD4,$3FD7,$3FDB,$3FDE,$3FE1,$3FE4,$3FE7,$3FEA
		dc.w	$3FEC,$3FEF,$3FF1,$3FF3,$3FF5,$3FF7,$3FF8,$3FFA
		dc.w	$3FFB,$3FFC,$3FFD,$3FFE,$3FFF,$3FFF,$4000,$4000
		dc.w	$4000

