	org	$6b000

	include	actequ.lib

	.public	asettbl
asettbl:
	dc.w	asettbl10-asettbl,asettbl10z-asettbl
	dc.w	asettbl11-asettbl,asettbl10z-asettbl
	dc.w	asettbl12-asettbl,asettbl10z-asettbl
	dc.w	asettbl10-asettbl,asettbl10z-asettbl
	dc.w	asettbl20-asettbl,asettbl20z-asettbl
	dc.w	asettbl21-asettbl,asettbl20z-asettbl
	dc.w	asettbl22-asettbl,asettbl20z-asettbl
	dc.w	asettbl23-asettbl,asettbl20z-asettbl
	dc.w	asettbl30-asettbl,asettbl30z-asettbl
	dc.w	asettbl31-asettbl,asettbl30z-asettbl
	dc.w	asettbl32-asettbl,asettbl30z-asettbl
	dc.w	asettbl30-asettbl,asettbl30z-asettbl
	dc.w	asettbl40-asettbl,asettbl40z-asettbl
	dc.w	asettbl41-asettbl,asettbl40z-asettbl
	dc.w	asettbl42-asettbl,asettbl40z-asettbl
	dc.w	asettbl40-asettbl,asettbl40z-asettbl
	dc.w	asettbl50-asettbl,asettbl50z-asettbl
	dc.w	asettbl51-asettbl,asettbl50z-asettbl
	dc.w	asettbl52-asettbl,asettbl50z-asettbl
	dc.w	asettbl50-asettbl,asettbl50z-asettbl
	dc.w	asettbl60-asettbl,asettbl60z-asettbl
	dc.w	asettbl61-asettbl,asettbl60z-asettbl
	dc.w	asettbl62-asettbl,asettbl60z-asettbl
	dc.w	asettbl60-asettbl,asettbl60z-asettbl
	dc.w	asettbl70-asettbl,asettbl70z-asettbl
	dc.w	asettbl70-asettbl,asettbl70z-asettbl
	dc.w	asettbl70-asettbl,asettbl70z-asettbl
	dc.w	asettbl70-asettbl,asettbl70z-asettbl
	dc.w	kassya10-asettbl
	dc.w	kassya11-asettbl
	dc.w	kassya20-asettbl
	dc.w	kassya21-asettbl
	dc.w	kassya30-asettbl
	dc.w	kassya31-asettbl
	dc.w	kassya10-asettbl
	dc.w	kassya11-asettbl
	dc.w	beltc10-asettbl
	dc.w	beltc11-asettbl
	dc.w	beltc12-asettbl
	dc.w	beltc13-asettbl
	dc.w	beltc14-asettbl
	dc.w	beltc15-asettbl
	dc.w	beltc10-asettbl
	dc.w	beltc11-asettbl

;------------------------------------------------------------------------------
*	dc.w	xposi,yposi			$3fff,$07ff
*	dc.b	actno+setflag,userflag+hanten	$7f+$80,$3f+$c0
* setflag	$00 = nomal	$80 = flag check
* hanten	$00 = nomal	$40 = lr revers	$80 = ud revers	$c0 = allrevers
asetsize	equ	6

nflag		equ	$00		* no flag
sflag		equ	$80		* set flag
norv		equ	$0000		* no revers
lrrv		equ	$4000		* left&right revers
udrv		equ	$8000		* up&down revers
alrv		equ	$c000		* all revers

ring_10_00	equ	$00		;0:
ring_18_00	equ	$10		;1:
ring_20_00	equ	$20		;2:
ring_00_10	equ	$30		;3:
ring_00_18	equ	$40		;4:
ring_00_20	equ	$50		;5:
ring_10_10	equ	$60		;6:
ring_18_18	equ	$70		;7:
ring_20_20	equ	$80		;8:
ring_m10_10	equ	$90		;9:
ring_m18_18	equ	$a0		;a:
ring_m20_20	equ	$b0		;b:
ring_10_08	equ	$c0		;c:
ring_18_10	equ	$d0		;d:
ring_m10_08	equ	$e0		;e:
ring_m18_10	equ	$f0		;f:

;------------------------------------------------------------------------------
	include	zone1act.lib
	include	zone2act.lib
	include	zone3act.lib
	include	zone4act.lib
	include	zone5act.lib
	include	zone6act.lib
;------------------------------------------------------------------------------
asettbl70:
;fl 2
	dc.w	$0010,$0170+norv
	dc.b	usagi_act,$0c

;bu 7
	dc.w	$0014,$01b2+norv
	dc.b	usagi_act,$12

;fl 2
	dc.w	$0028,$01b0+norv
	dc.b	usagi_act,$0c

;bu 7
	dc.w	$0030,$01b2+norv
	dc.b	usagi_act,$12

;pe 5
	dc.w	$0040,$0170+norv
	dc.b	usagi_act,$0f

;az 8
	dc.w	$005b,$01b1+norv
	dc.b	usagi_act,$11

;az 8
	dc.w	$0064,$01b1+norv
	dc.b	usagi_act,$11

;fl 2
	dc.w	$0068,$01b1+norv
	dc.b	usagi_act,$0c

;ni 9
	dc.w	$00d8,$01b0+norv
	dc.b	usagi_act,$13

;fl 2
	dc.w	$00e4,$01b1+norv
	dc.b	usagi_act,$0c

;pe 5
	dc.w	$00e8,$01b0+norv
	dc.b	usagi_act,$0f

;pe 6
	dc.w	$00f4,$01b0+norv
	dc.b	usagi_act,$10

;re a
	dc.w	$00f8,$01af+norv
	dc.b	usagi_act,$14

;us 4
	dc.w	$0108,$01b0+norv
	dc.b	usagi_act,$0e

;ni 9
	dc.w	$0108,$01b4+norv
	dc.b	usagi_act,$13

;fl 2
	dc.w	$0110,$0173+norv
	dc.b	usagi_act,$0c

;pe 6
	dc.w	$0114,$01b0+norv
	dc.b	usagi_act,$10

;us 4
	dc.w	$0128,$0174+norv
	dc.b	usagi_act,$0e

;re a
	dc.w	$0128,$01b0+norv
	dc.b	usagi_act,$14

;ni 9
	dc.w	$0128,$01b2+norv
	dc.b	usagi_act,$13

;fl 2
	dc.w	$0130,$01b8+norv
	dc.b	usagi_act,$0c

;fl 0
	dc.w	$0210,$01b0+norv
	dc.b	usagi_act,$0a

;ni 9
	dc.w	$0230,$01b2+norv
	dc.b	usagi_act,$13

;us 3
	dc.w	$0260,$01b0+norv
	dc.b	usagi_act,$0d

;ni 9
	dc.w	$0290,$01b6+norv
	dc.b	usagi_act,$13

;fl 0
	dc.w	$02b0,$0150+norv
	dc.b	usagi_act,$0a

;fl 0
	dc.w	$02b0,$0180+norv
	dc.b	usagi_act,$0a

;fl 0
	dc.w	$02b0,$01b0+norv
	dc.b	usagi_act,$0a

;ni 9
	dc.w	$02f0,$01b2+norv
	dc.b	usagi_act,$13

;fl 0
	dc.w	$0300,$01b0+norv
	dc.b	usagi_act,$0a

;us 3
	dc.w	$0384,$01b0+norv
	dc.b	usagi_act,$0d

;us 3
	dc.w	$0434,$01b8+norv
	dc.b	usagi_act,$0d

;ni 9
	dc.w	$0478,$01a4+norv
	dc.b	usagi_act,$13

;ni 9
	dc.w	$04d8,$0176+norv
	dc.b	usagi_act,$13

;fl 0
	dc.w	$04f8,$0170+norv
	dc.b	usagi_act,$0a

;pe 6
	dc.w	$0530,$0170+norv
	dc.b	usagi_act,$10

;pe 6
	dc.w	$0560,$0170+norv
	dc.b	usagi_act,$10

;pe 6
	dc.w	$0590,$0170+norv
	dc.b	usagi_act,$10

;pe 6
	dc.w	$05c0,$0170+norv
	dc.b	usagi_act,$10

;pe 6
	dc.w	$05d8,$0170+norv
	dc.b	usagi_act,$10

;fl 0
	dc.w	$0624,$0170+norv
	dc.b	usagi_act,$0a

;us 3
	dc.w	$06c4,$01a4+norv
	dc.b	usagi_act,$0d

;fl 0
	dc.w	$0734,$01b8+norv
	dc.b	usagi_act,$0a

;fl 0
	dc.w	$07f8,$0174+norv
	dc.b	usagi_act,$0a

;us 3
	dc.w	$0878,$0178+norv
	dc.b	usagi_act,$0d

;fl 0
	dc.w	$09b8,$0158+norv
	dc.b	usagi_act,$0a

;us 3
	dc.w	$0a00,$01b4+norv
	dc.b	usagi_act,$0d

;bu 7
	dc.w	$0a48,$0152+norv
	dc.b	usagi_act,$12

;bu 7
	dc.w	$0a78,$0152+norv
	dc.b	usagi_act,$12

;bu 7
	dc.w	$0aa8,$0152+norv
	dc.b	usagi_act,$12

;ri a
	dc.w	$0ad4,$0154+norv
	dc.b	usagi_act,$14

;fl 0
	dc.w	$0b34,$0138+norv
	dc.b	usagi_act,$0a

;fl 0
	dc.w	$0bf8,$0174+norv
	dc.b	usagi_act,$0a

;us 0
	dc.w	$0cc4,$01ab+norv
	dc.b	usagi_act,$0d

;fl 0
	dc.w	$0cc8,$0148+norv
	dc.b	usagi_act,$0a

;us 3
	dc.w	$0d34,$01ba+norv
	dc.b	usagi_act,$0d

;fl 0
	dc.w	$0df8,$0174+norv
	dc.b	usagi_act,$0a


;end mark & next start mark
	dc.w	$ffff,$0000
	dc.b	$00,$00

;------------------------------------------------------------------------------
asettbl10z:
asettbl20z:
asettbl30z:
asettbl40z:
asettbl50z:
asettbl60z
asettbl70z

;end mark & next start mark
	dc.w	$ffff,$0000
	dc.b	$00,$00
;------------------------------------------------------------------------------
