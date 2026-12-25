;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef sync,random,sinset,atan		*,sqr
;	xdef sync,random,sinset,cosset,sinset2,cosset2,sinset3,cosset3

;-------------------------------------------------------
;	syncro for interrupt
;-------------------------------------------------------
sync:
	ei
.loop0:
	tst.b	int_flg
	bne	.loop0
	rts

;-------------------------------------------------------
;	Generate Random Number
;		rts		d0 <--- Random No.
;		dest	d0,d1
;-------------------------------------------------------
random:
		move.l	ranum,d1
		bne.s	rando

		move.l	#$2a6d365a,d1

rando:
		move.l	d1,d0
		asl.l	#2,d1
		add.l	d0,d1
		asl.l	#3,d1
		add.l	d0,d1
		move.w	d1,d0
		swap	d1
		add.w	d1,d0
		move.w	d0,d1
		swap	d1
		move.l	d1,ranum
		rts

;-------------------------------------------------------
;	sin data calculate program
;
;		input	(byte)	d0 = kakudo ($00~$ff)
;		output	(word)	d0 = sin data ($ff00~$0~$0100)
;				d1 = cos data ($ff00~$0~$0100)
;-------------------------------------------------------
sinset:
	andi.w	#$ff,d0
	add.w	d0,d0
	addi.w	#$80,d0
	move.w	sintable(pc,d0.w),d1
	subi.w	#$80,d0
	move.w	sintable(pc,d0.w),d0
	rts
;
;	sin table
;
sintable:
;		  0     1     2     3     4     5     6     7
	dc.w	$0000,$0006,$000C,$0012,$0019,$001F,$0025,$002B
;		  8     9     A     B     C     D     E     F
	dc.w	$0031,$0038,$003E,$0044,$004A,$0050,$0056,$005C
	dc.w	$0061,$0067,$006D,$0073,$0078,$007E,$0083,$0088
	dc.w	$008E,$0093,$0098,$009D,$00A2,$00A7,$00AB,$00B0
	dc.w	$00B5,$00B9,$00BD,$00C1,$00C5,$00C9,$00CD,$00D1
	dc.w	$00D4,$00D8,$00DB,$00DE,$00E1,$00E4,$00E7,$00EA
	dc.w	$00EC,$00EE,$00F1,$00F3,$00F4,$00F6,$00F8,$00F9
	dc.w	$00FB,$00FC,$00FD,$00FE,$00FE,$00FF,$00FF,$00FF
costable:
	dc.w	$0100,$00FF,$00FF,$00FF,$00FE,$00FE,$00FD,$00FC
	dc.w	$00FB,$00F9,$00F8,$00F6,$00F4,$00F3,$00F1,$00EE
	dc.w	$00EC,$00EA,$00E7,$00E4,$00E1,$00DE,$00DB,$00D8
	dc.w	$00D4,$00D1,$00CD,$00C9,$00C5,$00C1,$00BD,$00B9
	dc.w	$00B5,$00B0,$00AB,$00A7,$00A2,$009D,$0098,$0093
	dc.w	$008E,$0088,$0083,$007E,$0078,$0073,$006D,$0067
	dc.w	$0061,$005C,$0056,$0050,$004A,$0044,$003E,$0038
	dc.w	$0031,$002B,$0025,$001F,$0019,$0012,$000C,$0006

	dc.w	$0000,$FFFA,$FFF4,$FFEE,$FFE7,$FFE1,$FFDB,$FFD5
	dc.w	$FFCF,$FFC8,$FFC2,$FFBC,$FFB6,$FFB0,$FFAA,$FFA4
	dc.w	$FF9F,$FF99,$FF93,$FF8B,$FF88,$FF82,$FF7D,$FF78
	dc.w	$FF72,$FF6D,$FF68,$FF63,$FF5E,$FF59,$FF55,$FF50
	dc.w	$FF4B,$FF47,$FF43,$FF3F,$FF3B,$FF37,$FF33,$FF2F
	dc.w	$FF2C,$FF28,$FF25,$FF22,$FF1F,$FF1C,$FF19,$FF16
	dc.w	$FF14,$FF12,$FF0F,$FF0D,$FF0C,$FF0A,$FF08,$FF07
	dc.w	$FF05,$FF04,$FF03,$FF02,$FF02,$FF01,$FF01,$FF01
	dc.w	$FF00,$FF01,$FF01,$FF01,$FF02,$FF02,$FF03,$FF04
	dc.w	$FF05,$FF07,$FF08,$FF0A,$FF0C,$FF0D,$FF0F,$FF12
	dc.w	$FF14,$FF16,$FF19,$FF1C,$FF1F,$FF22,$FF25,$FF28
	dc.w	$FF2C,$FF2F,$FF33,$FF37,$FF3B,$FF3F,$FF43,$FF47
	dc.w	$FF4B,$FF50,$FF55,$FF59,$FF5E,$FF63,$FF68,$FF6D
	dc.w	$FF72,$FF78,$FF7D,$FF82,$FF88,$FF8B,$FF93,$FF99
	dc.w	$FF9F,$FFA4,$FFAA,$FFB0,$FFB6,$FFBC,$FFC2,$FFC8
	dc.w	$FFCF,$FFD5,$FFDB,$FFE1,$FFE7,$FFEE,$FFF4,$FFFA

	dc.w	$0000,$0006,$000C,$0012,$0019,$001F,$0025,$002B
	dc.w	$0031,$0038,$003E,$0044,$004A,$0050,$0056,$005C
	dc.w	$0061,$0067,$006D,$0073,$0078,$007E,$0083,$0088
	dc.w	$008E,$0093,$0098,$009D,$00A2,$00A7,$00AB,$00B0
	dc.w	$00B5,$00B9,$00BD,$00C1,$00C5,$00C9,$00CD,$00D1
	dc.w	$00D4,$00D8,$00DB,$00DE,$00E1,$00E4,$00E7,$00EA
	dc.w	$00EC,$00EE,$00F1,$00F3,$00F4,$00F6,$00F8,$00F9
	dc.w	$00FB,$00FC,$00FD,$00FE,$00FE,$00FF,$00FF,$00FF

	ifne	0
	comment				@
cosset2:
	addi.w	#$40,d0
sinset2:
	andi.w	#$ff,d0
	add.w	d0,d0
	move.w	sintable2(pc,d0.w),d0
	rts
;
;	sin table
;
sintable2:
	DC.W	$0000,$0192,$0324,$04B5,$0646,$07D5,$0964,$0AF1
	DC.W	$0C7C,$0E06,$0F8D,$1112,$1294,$1413,$1590,$1708
	DC.W	$187E,$19EF,$1B5D,$1CC6,$1E2B,$1F8C,$20E7,$223D
	DC.W	$238E,$24DA,$2620,$2760,$289A,$29CD,$2AFB,$2C21

	DC.W	$2D41,$2E5A,$2F6C,$3076,$3179,$3274,$3368,$3453
	DC.W	$3537,$3612,$36E5,$37AF,$3871,$392A,$39DB,$3A82
	DC.W	$3B21,$3BB6,$3C42,$3CC5,$3D3E,$3DAE,$3E15,$3E72
	DC.W	$3EC5,$3F0F,$3F4F,$3F85,$3FB1,$3FD4,$3FEC,$3FFB
;
	DC.W	$4000,$3FFB,$3FEC,$3FD4,$3FB1,$3F85,$3F4F,$3F0F
	DC.W	$3EC5,$3E72,$3E15,$3DAE,$3D3E,$3CC5,$3C42,$3BB6
	DC.W	$3B21,$3A82,$39DB,$392A,$3871,$37AF,$36E5,$3612
	DC.W	$3537,$3453,$3368,$3274,$3179,$3076,$2F6C,$2E5A

	DC.W	$2D41,$2C21,$2AFB,$29CD,$289A,$2760,$2620,$24DA
	DC.W	$238E,$223D,$20E7,$1F8C,$1E2B,$1CC6,$1B5D,$19EF
	DC.W	$187E,$1708,$1590,$1413,$1294,$1112,$0F8D,$0E06
	DC.W	$0C7C,$0AF1,$0964,$07D5,$0646,$04B5,$0324,$0192
;
	DC.W	$0000,$FE6E,$FCDC,$FB4B,$F9BA,$F82A,$F69C,$F50F
	DC.W	$F384,$F1FA,$F073,$EEEE,$ED6C,$EBED,$EA70,$E8F7
	DC.W	$E782,$E610,$E4A3,$E339,$E1D5,$E074,$DF19,$DDC2
	DC.W	$DC71,$DB26,$D9E0,$D8A0,$D766,$D632,$D505,$D3DE

	DC.W	$D2BF,$D1A6,$D094,$CF8A,$CE87,$CD8C,$CC98,$CBAD
	DC.W	$CAC9,$C9EE,$C91B,$C850,$C78F,$C6D5,$C625,$C57D
	DC.W	$C4DF,$C44A,$C3BE,$C33B,$C2C1,$C251,$C1EB,$C18E
	DC.W	$C13B,$C0F1,$C0B1,$C07B,$C04F,$C02C,$C014,$C005
;
	DC.W	$C000,$C005,$C014,$C02C,$C04F,$C07B,$C0B1,$C0F1
	DC.W	$C13B,$C18E,$C1EB,$C251,$C2C1,$C33B,$C3BE,$C44A
	DC.W	$C4DF,$C57D,$C625,$C6D5,$C78F,$C850,$C91B,$C9EE
	DC.W	$CAC9,$CBAD,$CC98,$CD8C,$CE87,$CF8A,$D094,$D1A6

	DC.W	$D2BF,$D3DE,$D505,$D632,$D766,$D8A0,$D9E0,$DB26
	DC.W	$DC71,$DDC2,$DF19,$E074,$E1D5,$E339,$E4A3,$E610
	DC.W	$E782,$E8F7,$EA70,$EBED,$ED6C,$EEEE,$F073,$F1FA
	DC.W	$F384,$F50F,$F69C,$F82A,$F9BA,$FB4B,$FCDC,$FE6E
					@
	endc
	ifne	0
	comment				@
cosset3:
	addi.w	#$100,d0
sinset3:
	andi.w	#$3ff,d0
	cmpi.w	#$200,d0
	bcc.s	.jump
	add.w	d0,d0
	move.w	sintable3(pc,d0.w),d0
	rts
.jump:
	andi.w	#$1ff,d0
	add.w	d0,d0
	move.w	sintable3(pc,d0.w),d0
	neg.w	d0
	rts
;
;	sin table
;
sintable3:
	dc.w	$0000,$0065,$00C9,$012E,$0192,$01F7,$025B,$02C0
	dc.w	$0324,$0388,$03ED,$0451,$04B5,$051A,$057E,$05E2
	dc.w	$0646,$06AA,$070E,$0772,$07D6,$0839,$089D,$0901
	dc.w	$0964,$09C7,$0A2B,$0A8E,$0AF1,$0B54,$0BB7,$0C1A
	dc.w	$0C7C,$0CDF,$0D41,$0DA4,$0E06,$0E68,$0ECA,$0F2B
	dc.w	$0F8D,$0FEE,$1050,$10B1,$1112,$1173,$11D3,$1234
	dc.w	$1294,$12F4,$1354,$13B4,$1413,$1473,$14D2,$1531
	dc.w	$1590,$15EE,$164C,$16AB,$1709,$1766,$17C4,$1821
	dc.w	$187E,$18DB,$1937,$1993,$19EF,$1A4B,$1AA7,$1B02
	dc.w	$1B5D,$1BB8,$1C12,$1C6C,$1CC6,$1D20,$1D79,$1DD3
	dc.w	$1E2B,$1E84,$1EDC,$1F34,$1F8C,$1FE3,$203A,$2091
	dc.w	$20E7,$213D,$2193,$21E8,$223D,$2292,$22E7,$233B
	dc.w	$238E,$23E2,$2435,$2488,$24DA,$252C,$257E,$25CF
	dc.w	$2620,$2671,$26C1,$2711,$2760,$27AF,$27FE,$284C
	dc.w	$289A,$28E7,$2935,$2981,$29CE,$2A1A,$2A65,$2AB0
	dc.w	$2AFB,$2B45,$2B8F,$2BD8,$2C21,$2C6A,$2CB2,$2CFA
	dc.w	$2D41,$2D88,$2DCF,$2E15,$2E5A,$2E9F,$2EE4,$2F28
	dc.w	$2F6C,$2FAF,$2FF2,$3034,$3076,$30B8,$30F9,$3139
	dc.w	$3179,$31B9,$31F8,$3236,$3274,$32B2,$32EF,$332C
	dc.w	$3368,$33A3,$33DF,$3419,$3453,$348D,$34C6,$34FF
	dc.w	$3537,$356E,$35A5,$35DC,$3612,$3648,$367D,$36B1
	dc.w	$36E5,$3718,$374B,$377E,$37B0,$37E1,$3812,$3842
	dc.w	$3871,$38A1,$38CF,$38FD,$392B,$3958,$3984,$39B0
	dc.w	$39DB,$3A06,$3A30,$3A59,$3A82,$3AAB,$3AD3,$3AFA
	dc.w	$3B21,$3B47,$3B6D,$3B92,$3BB6,$3BDA,$3BFD,$3C20
	dc.w	$3C42,$3C64,$3C85,$3CA5,$3CC5,$3CE4,$3D03,$3D21
	dc.w	$3D3F,$3D5B,$3D78,$3D93,$3DAF,$3DC9,$3DE3,$3DFC
	dc.w	$3E15,$3E2D,$3E45,$3E5C,$3E72,$3E88,$3E9D,$3EB1
	dc.w	$3EC5,$3ED8,$3EEB,$3EFD,$3F0F,$3F20,$3F30,$3F40
	dc.w	$3F4F,$3F5D,$3F6B,$3F78,$3F85,$3F91,$3F9C,$3FA7
	dc.w	$3FB1,$3FBB,$3FC4,$3FCC,$3FD4,$3FDB,$3FE1,$3FE7
	dc.w	$3FEC,$3FF1,$3FF5,$3FF8,$3FFB,$3FFD,$3FFF,$4000
	dc.w	$4000,$4000,$3FFF,$3FFD,$3FFB,$3FF8,$3FF5,$3FF1
	dc.w	$3FEC,$3FE7,$3FE1,$3FDB,$3FD4,$3FCC,$3FC4,$3FBB
	dc.w	$3FB1,$3FA7,$3F9C,$3F91,$3F85,$3F78,$3F6B,$3F5D
	dc.w	$3F4F,$3F40,$3F30,$3F20,$3F0F,$3EFD,$3EEB,$3ED8
	dc.w	$3EC5,$3EB1,$3E9D,$3E88,$3E72,$3E5C,$3E45,$3E2D
	dc.w	$3E15,$3DFC,$3DE3,$3DC9,$3DAF,$3D93,$3D78,$3D5B
	dc.w	$3D3F,$3D21,$3D03,$3CE4,$3CC5,$3CA5,$3C85,$3C64
	dc.w	$3C42,$3C20,$3BFD,$3BDA,$3BB6,$3B92,$3B6D,$3B47
	dc.w	$3B21,$3AFA,$3AD3,$3AAB,$3A82,$3A59,$3A30,$3A06
	dc.w	$39DB,$39B0,$3984,$3958,$392B,$38FD,$38CF,$38A1
	dc.w	$3871,$3842,$3812,$37E1,$37B0,$377E,$374B,$3718
	dc.w	$36E5,$36B1,$367D,$3648,$3612,$35DC,$35A5,$356E
	dc.w	$3537,$34FF,$34C6,$348D,$3453,$3419,$33DF,$33A3
	dc.w	$3368,$332C,$32EF,$32B2,$3274,$3236,$31F8,$31B9
	dc.w	$3179,$3139,$30F9,$30B8,$3076,$3034,$2FF2,$2FAF
	dc.w	$2F6C,$2F28,$2EE4,$2E9F,$2E5A,$2E15,$2DCF,$2D88
	dc.w	$2D41,$2CFA,$2CB2,$2C6A,$2C21,$2BD8,$2B8F,$2B45
	dc.w	$2AFB,$2AB0,$2A65,$2A1A,$29CE,$2981,$2935,$28E7
	dc.w	$289A,$284C,$27FE,$27AF,$2760,$2711,$26C1,$2670
	dc.w	$2620,$25CF,$257E,$252C,$24DA,$2488,$2435,$23E2
	dc.w	$238E,$233B,$22E7,$2292,$223D,$21E8,$2193,$213D
	dc.w	$20E7,$2091,$203A,$1FE3,$1F8C,$1F34,$1EDC,$1E84
	dc.w	$1E2B,$1DD3,$1D79,$1D20,$1CC6,$1C6C,$1C12,$1BB8
	dc.w	$1B5D,$1B02,$1AA7,$1A4B,$19EF,$1993,$1937,$18DB
	dc.w	$187E,$1821,$17C4,$1766,$1709,$16AB,$164C,$15EE
	dc.w	$1590,$1531,$14D2,$1473,$1413,$13B4,$1354,$12F4
	dc.w	$1294,$1234,$11D3,$1173,$1112,$10B1,$1050,$0FEE
	dc.w	$0F8D,$0F2B,$0ECA,$0E68,$0E06,$0DA4,$0D41,$0CDF
	dc.w	$0C7C,$0C1A,$0BB7,$0B54,$0AF1,$0A8E,$0A2B,$09C7
	dc.w	$0964,$0901,$089D,$0839,$07D6,$0772,$070E,$06AA
	dc.w	$0646,$05E2,$057E,$051A,$04B5,$0451,$03ED,$0388
	dc.w	$0324,$02BF,$025B,$01F7,$0192,$012E,$00C9,$0065
					@
	endc
	ifne	0
	comment				@
;-------------------------------------------------------------
;	sqr
;-------------------------------------------------------------
;	in	d0.w = source data
;	out	d0.l = sqr data
;	break	nothing
;-------------------------------------------------------------
; do s2=s,s=(x/s+s)/2; while(s!=s2);return s;
sqr:
	movem.l	d1-d2,-(sp)
	moveq	#1,d1
.loop:
	move.l	d1,d2
	move.w	d0,d1
	divu	d2,d1
	add.l	d2,d1
	asr.l	#1,d1
	cmp.l	d1,d2
	bne.s	.loop
	move.l	d1,d0
	movem.l	(sp)+,d1-d2
	rts
					@
	endc
	ifne	0
	comment				@
;-------------------------------------------------------------
;	sqr
;-------------------------------------------------------------
;	in	d0.w = source data
;	out	d0.w = sqr data
;	break	nothing
;-------------------------------------------------------------
sqr:
	movem.l	d1-d2,-(sp)
	move.w	d0,d1
	swap	d1
	moveq	#0,d0
	move.w	d0,d1
	moveq	#8-1,d2
.loop:
	rol.l	#2,d1
	add.w	d0,d0
	addq.w	#1,d0
	sub.w	d0,d1
	bcc.s	.jump
	add.w	d0,d1
	subq.w	#1,d0
	dbra	d2,.loop
	lsr.w	#1,d0
	movem.l	(sp)+,d1-d2
	rts
.jump:
	addq.w	#1,d0
	dbra	d2,.loop
	lsr.w	#1,d0
	movem.l	(sp)+,d1-d2
	rts
					@
	endc
;-------------------------------------------------------------
;	atan
;-------------------------------------------------------------
;	in	d1.w = x length
;		d2.w = y length
;	out	d0.w = atan data
;	break	nothing
;-------------------------------------------------------------
atan:
	movem.l	d3-d4,-(sp)
	moveq	#0,d3
	moveq	#0,d4
	move.w	d1,d3
	move.w	d2,d4
	or.w	d3,d4			; ‚wC‚x‹¤‚É‚O‚©H
	beq.s	.err
	move.w	d2,d4
	tst.w	d3
	bpl	.jump0
	neg.w	d3
.jump0:
	tst.w	d4
	bpl	.jump1
	neg.w	d4
.jump1:
	cmp.w	d3,d4
	bcc	.jump2
	lsl.l	#8,d4
	divu	d3,d4
	moveq	#0,d0
	move.b	atantbl(pc,d4),d0
	bra.s	.jump3
.jump2:
	lsl.l	#8,d3
	divu	d4,d3
	moveq	#64,d0
	sub.b	atantbl(pc,d3),d0
.jump3:
	tst.w	d1
	bpl	.jump4
	neg.w	d0
	addi.w	#128,d0
.jump4:
	tst.w	d2
	bpl	.jump5
	neg.w	d0
	addi.w	#256,d0
.jump5:
	movem.l	(sp)+,d3-d4
	rts
.err:
*	moveq	#-1,d0
	move.w	#$40,d0
	movem.l	(sp)+,d3-d4
	rts

atantbl:
	dc.b	 0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2
	dc.b	 3,3,3,3,3,3,3,4,4,4,4,4,4,5,5,5
	dc.b	 5,5,5,6,6,6,6,6,6,6,7,7,7,7,7,7
	dc.b	 8,8,8,8,8,8,8,9,9,9,9,9,9,10,10,10
	dc.b	 10,10,10,10,11,11,11,11,11,11,11,12,12,12,12,12
	dc.b	 12,12,13,13,13,13,13,13,13,14,14,14,14,14,14,14
	dc.b	 15,15,15,15,15,15,15,16,16,16,16,16,16,16,17,17
	dc.b	 17,17,17,17,17,17,18,18,18,18,18,18,18,19,19,19
	dc.b	 19,19,19,19,19,20,20,20,20,20,20,20,20,21,21,21
	dc.b	 21,21,21,21,21,21,22,22,22,22,22,22,22,22,23,23
	dc.b	 23,23,23,23,23,23,23,24,24,24,24,24,24,24,24,24
	dc.b	 25,25,25,25,25,25,25,25,25,25,26,26,26,26,26,26
	dc.b	 26,26,26,27,27,27,27,27,27,27,27,27,27,28,28,28
	dc.b	 28,28,28,28,28,28,28,28,29,29,29,29,29,29,29,29
	dc.b	 29,29,29,30,30,30,30,30,30,30,30,30,30,30,31,31
	dc.b	 31,31,31,31,31,31,31,31,31,31,32,32,32,32,32,32,32

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------

	end
