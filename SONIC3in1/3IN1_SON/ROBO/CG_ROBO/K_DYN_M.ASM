
	.global	k_dyn_00
	.global	k_dyn_01
	.global	k_dyn_02
	.global	k_dyn_03
	.global	k_dyn_04
	.global	k_dyn_05
	.global	k_dyn_06
	.global	k_dyn_07
	.global	k_dyn_08
	.global	k_dyn_09
	.global	k_dyn_10

k_dyn_00:
	dc.b	$06,$00
	dc.w	$0000,$0000

	dc.b	$01,$01,$54,$0D,$41,$54,$11,$40,$D5,$0D,$50,$D2,$FE
k_dyn_01:
	dc.b	$06,$00
	dc.w	$0000,$0000

	dc.b	$01,$01,$54,$0D,$41,$54,$11,$40,$68,$C4,$AD,$39,$15,$A7,$42,$5F
	dc.b	$C0
k_dyn_02:
	dc.b	$07,$00
	dc.w	$002C,$0000

	dc.b	$4C,$44,$C6,$48,$54,$C4,$4C,$55,$04,$50,$34,$BF,$80
k_dyn_03:
	dc.b	$07,$00
	dc.w	$002C,$0000

	dc.b	$4C,$44,$C4,$A3,$49,$2A,$AE,$13,$A8,$F9,$3A,$B0,$D4,$A9,$25,$4A
	dc.b	$73,$92,$FE
k_dyn_04:
	dc.b	$07,$00
	dc.w	$002C,$0000

	dc.b	$4C,$0A,$75,$13,$A6,$C7,$85,$85,$2A,$B8,$4E,$A3,$E4,$EA,$C3,$52
	dc.b	$A4,$95,$29,$CE,$4B,$F8
k_dyn_05:
	include	k_dyn_05.mac
k_dyn_06:
	include	k_dyn_06.mac
k_dyn_07:
	include	k_dyn_07.mac
k_dyn_08:
	include	k_dyn_08.mac
k_dyn_09:
	include	k_dyn_09.mac
k_dyn_10:
	include	k_dyn_10.mac

