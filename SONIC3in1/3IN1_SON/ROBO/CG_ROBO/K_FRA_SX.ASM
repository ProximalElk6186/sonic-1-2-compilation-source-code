
	.global	k_fra_00
	.global	k_fra_01
	.global	k_fra_02
	.global	k_fra_03
	.global	k_fra_04
	.global	k_fra_05

k_fra_00:
	dc.b	$06,$00
	dc.w	$0000,$0000

	dc.b	$01,$80,$10,$11,$02,$D0,$19,$23,$CC,$FE
k_fra_01:
	dc.b	$06,$00
	dc.w	$0002,$0000

	dc.b	$67,$8E,$E0,$08,$8D,$2E,$2A,$17,$4B,$B4,$38,$7D,$55,$44,$AF,$B5
	dc.b	$72,$AF,$E0
k_fra_02:
	dc.b	$07,$00
	dc.w	$003F,$0000

	dc.b	$4C,$14,$CF,$0D,$01,$91,$3C,$DF,$E0
k_fra_03:
	dc.b	$08,$00
	dc.w	$007A,$0000

	dc.b	$6C,$45,$06,$40,$F3,$C7,$FE
k_fra_04:
	dc.b	$08,$00
	dc.w	$007A,$0000

	dc.b	$6C,$45,$06,$40,$1A,$95,$D5,$23,$6A,$59,$D4,$97,$A9,$71,$72,$87
	dc.b	$F8
k_fra_05:
	dc.b	$08,$00
	dc.w	$00BD,$0000

	dc.b	$0D,$23,$CF,$3C,$EF,$E0

