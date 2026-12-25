
	.public	divdevtbl,mapinittbl

	.extern	zone1cg,zone1map,zone1blk,enkeicg
	.extern	zone2cg,zone2map,zone2blk
	.extern	zone3cg,zone3map,zone3blk
	.extern	zone4cg,zone4map,zone4blk
	.extern	zone5cg,zone5map,zone5blk
	.extern	zone6cg,zone6map,zone6blk
	.extern	zone7cg,zone7map,zone7blk
;init
	.extern	scorecg,playnocg,ringcg,itemcg,yararecg
;etc
	.extern	golecg,tencg,zonecg,overcg,bigringcg,savecg,ebigringcg,btencg
	.extern	usagicg,niwacg,pengcg,azarcg,fbutacg,fliccg,risucg
;player
	.extern	kemuricg,bariacg,mutekicg
	.extern	mogakicg,diefirecg,backtocg,akuacg,kiraricg	*,mizuhanecg
;enemy
	.extern	butacg,kanicg,hachicg,bakuhacg,moguracg,fishcg,fish2cg
	.extern	musicg,kamerecg,yadocg,arumacg,batcg,usacg,brobocg,unicg,imocg
	.extern	boss1cg,boss2cg,masincg
;zone 1
	.extern	greencg,burankocg,hashicg,movecg,tamacg,togecg,togehcg,togehcg2
	.extern	jyamacg,brkabecg,kagebcg,jumpcg,jump2cg
;zone 2
	.extern	suimencg,mizucg,tetsukyucg,bencg,awacg,ugokudaicg,tobiracg
	.extern	yacg,boucg,yukabcg,kassyacg,kazaricg,sekichyucg,ukabuiwacg
	.extern	ukuishicg,iwacg
;zone 3
	.extern	fecg,swichcg,ochicg,kusacg,firecg,yogancg,blockcg
;zone 4
	.extern	sisoocg,senpukicg,kowarecg,hashiracg,burancocg,zone4sp,break4
	.extern	sballcg,hassyacg
;zone 5
	.extern	bobincg,tekyucg,switchcg
;zone 6
	.extern	fetamacg,rkagecg,mawaricg,nokocg,spcg,yukafcg,pyukacg
	.extern	dai6cg,elecg,yukaecg,fire6cg,door6cg,yukagcg,yukahcg,yukaicg
;special
	.extern	tilecg,spawacg,metalcg
	.extern	spgolecg,sprevcg,sp1upcg,spefeccg,sphashcg,derucg,warpcg
	.extern	spzon1cg,spzon2cg,spzon3cg,spzon4cg,spzon5cg,spzon6cg,spupcg
	.extern	sphouscg,breakcg,chaoscg,sdsoniccg
;ending
	.extern	edchaoscg,endplaycg,endbosscg,lbosscg,endblkcg,staffcg,rogocg
;last piston
	.extern pistoncg,boss7cg,b7legcg
;back fire
	.extern	bfirecg

dco	macro	x,y
	dc.l	x
	dc.w	y
	endm

dcn	macro	a,b,c,d,e,f,g,aa,bb,cc
	dc.l	a*$1000000+aa
	dc.l	b*$1000000+bb
	dc.l	c*$1000000+cc
	dc.w	d*$100+g
	dc.w	f*$100+e
	endm

mapinittbl:
;		init set cg no			stage area 1 init
;		!  game set cg no		stage area 1 start
;		!  !  init set cg no		stage area 2 init
;		!  !  !  game set cg no		stage area 2 start
;		!  !  !  !  color no		area 1
;		!  !  !  !  !  color no		area 2
;		!  !  !  !  !  !  sound no (kyflag)
	dcn	04,05,00,00,04,04,$81,zone1cg,zone1blk,zone1map
	dcn	06,07,00,00,05,05,$82,zone2cg,zone2blk,zone2map
	dcn	08,09,00,00,06,06,$83,zone3cg,zone3blk,zone3map
	dcn	10,11,00,00,07,07,$84,zone4cg,zone4blk,zone4map
	dcn	12,13,00,00,08,08,$85,zone5cg,zone5blk,zone5map
	dcn	14,15,00,00,09,09,$86,zone6cg,zone6blk,zone6map
	dcn	00,00,00,00,19,19,$86,zone1cg,zone1blk,zone1map

divdevtbl:
	dc.w	ddev00-divdevtbl	; game start init
	dc.w	ddev01-divdevtbl	; game start
	dc.w	ddev02-divdevtbl	; 
	dc.w	ddev03-divdevtbl	; 
	dc.w	ddev04-divdevtbl	; zone 1 stage 1 init
	dc.w	ddev05-divdevtbl	; zone 1 stage 1 start
	dc.w	ddev06-divdevtbl	; zone 2 stage 1 init
	dc.w	ddev07-divdevtbl	; zone 2 stage 1 start
	dc.w	ddev08-divdevtbl	; zone 3 stage 1 init
	dc.w	ddev09-divdevtbl	; zone 3 stage 1 start
	dc.w	ddev10-divdevtbl	; zone 4 stage 1 init
	dc.w	ddev11-divdevtbl	; zone 4 stage 1 start
	dc.w	ddev12-divdevtbl	; zone 5 stage 1 init
	dc.w	ddev13-divdevtbl	; zone 5 stage 1 start
	dc.w	ddev14-divdevtbl	; zone 6 stage 1 init
	dc.w	ddev15-divdevtbl	; zone 6 stage 1 start
	dc.w	ddev16-divdevtbl	; zone cg
	dc.w	ddev17-divdevtbl	; boss cg
	dc.w	ddev18-divdevtbl	; gole cg
	dc.w	ddev19-divdevtbl	; backto cg
	dc.w	ddev20-divdevtbl	; special stage init
	dc.w	ddev21-divdevtbl	; zone 1 friend cg
	dc.w	ddev22-divdevtbl	; zone 2 friend cg
	dc.w	ddev23-divdevtbl	; zone 3 friend cg
	dc.w	ddev24-divdevtbl	; zone 4 friend cg
	dc.w	ddev25-divdevtbl	; zone 5 friend cg
	dc.w	ddev26-divdevtbl	; zone 6 friend cg
	dc.w	ddev27-divdevtbl	; chaos emeralds cg
	dc.w	ddev28-divdevtbl	; ending cg
	dc.w	ddev29-divdevtbl	; ending cg
	dc.w	ddev30-divdevtbl	; zone6 act2 Boss.
	dc.w	ddev31-divdevtbl	; zone6 act3 LAST Boss.

;***************************************************************
;	game start init cg set table
;***************************************************************
ddev00	equ	$	; game start init
	dc.w	05-1		; counter

	dco	savecg   ,$7a0*$20	;$0a
*	dco	kemuricg ,$7a0*$20	;$10
	dco	scorecg  ,$6ca*$20	;$36
	dco	playnocg ,$7d4*$20	;$0c
	dco	ringcg   ,$7b2*$20	;$0e
	dco	tencg    ,$797*$20	;$09

ddev01	equ	$	; game start
	dc.w	03-1		; counter

	dco	itemcg   ,$680*$20	;$40
	dco	bariacg  ,$541*$20	;$1b
	dco	mutekicg ,$55c*$20	;$24
*	dco	golecg   ,$680*$20	;$3a

ddev02	equ	$	; 
	dc.w	01-1		; counter

	dco	yararecg ,$5a0*$20	;$60
*	dco	usagicg  ,$580*$20	;$12
*	dco	niwacg   ,$592*$20	;$0e

ddev03	equ	$	; 
	dc.w	01-1		; counter

	dco	overcg   ,$55e*$20	;$22

;***************************************************************
;	zone 1 cg set table
;***************************************************************
ddev04	equ	$	; zone 1 stage 1 init
	dc.w	12-1		; counter
	dco	enkeicg  ,$000*$20	;$1cd
	dco	zone1cg  ,$1cd*$20	;$171
	dco	greencg  ,$358*$20	;$04
*efect	$35c~$37f
	dco	jyamacg  ,$3d0*$20	;$20

	dco	kanicg   ,$400*$20	;$44
	dco	hachicg  ,$444*$20	;$37
	dco	fishcg   ,$47b*$20	;$20
	dco	kamerecg ,$49b*$20	;$55
	dco	musicg   ,$4f0*$20	;$1d
*50d
	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e

ddev05	equ	$	; zone 1 stage 1 start
	dc.w	06-1		; counter
	dco	burankocg,$380*$20	;$0e
	dco	hashicg  ,$38e*$20	;$0a
	dco	togehcg2 ,$398*$20	;$12
	dco	tamacg   ,$3aa*$20	;$26
*3f0
	dco	brkabecg ,$50f*$20	;$0c
	dco	kagebcg  ,$34c*$20	;$0c

ddev06	equ	$	; zone 2 stage 1 init
	dc.w	12-1		; counter
	dco	zone2cg  ,$000*$20	;$1c6

	dco	iwacg    ,$1e0*$20	;$10
	dco	sekichyucg,$1f0*$20	;$68
	dco	mizucg   ,$259*$20	;$90
*$17-$11
	dco	suimencg ,$300*$20	;$10
	dco	tetsukyucg,$310*$20	;$18
	dco	bencg    ,$328*$20	;$20
	dco	awacg    ,$348*$20	;$74
	dco	ugokudaicg,$3bc*$20	;$08
	dco	tobiracg ,$3c4*$20	;$08
	dco	yacg     ,$3cc*$20	;$12

	dco	moguracg ,$4a6*$20	;$5a

*	dco	ugokudaicg,$36e*$20	;$08
*	dco	tobiracg ,$376*$20	;$08
*	dco	yacg     ,$37e*$20	;$12
*	dco	boucg    ,$390*$20	;$08
*	dco	yukabcg  ,$398*$20	;$10
ddev07	equ	$	; zone 2 stage 1 start
	dc.w	13-1		; counter

	dco	boucg    ,$3de*$20	;$08
	dco	yukabcg  ,$3e6*$20	;$10
	dco	kassyacg ,$3f6*$20	;$48
	dco	kazaricg ,$2e9*$20	;$11
*$02
	dco	mogakicg ,$440*$20	;$0f
	dco	ukabuiwacg,$44f*$20	;$18
	dco	unicg    ,$467*$20	;$1f
	dco	fish2cg  ,$486*$20	;$20

	dco	switchcg ,$50f*$20	;$0c
	dco	ukuishicg,$500*$20	;$10

	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e

ddev08	equ	$	; zone 3 stage 1 init
	dc.w	10-1		; counter
	dco	zone3cg  ,$000*$20	;$2a6
*efect	$2d2~$2f7
	dco	fecg     ,$300*$20	;$45
	dco	firecg   ,$345*$20	;$2c
*0f
	dco	burankocg,$380*$20	;$0e
	dco	ochicg   ,$38e*$20	;$1a
	dco	yogancg  ,$3a8*$20	;$9c
	dco	hachicg  ,$444*$20	;$37
	dco	yadocg   ,$47b*$20	;$3d
	dco	batcg    ,$4b8*$20	;$2c
*$501
	dco	imocg    ,$4ff*$20	;$10

ddev09	equ	$	; zone 3 stage 1 start
	dc.w	05-1		; counter

	dco	swichcg  ,$513*$20	;$08
	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e
	dco	blockcg  ,$2b8*$20	;$18

ddev10	equ	$	; zone 4 stage 1 init
	dc.w	09-1		; counter
	dco	zone4cg  ,$000*$20	;$36a

	dco	brobocg  ,$400*$20	;$29
	dco	unicg    ,$429*$20	;$1f
*$448 $38
	dco	firecg   ,$480*$20	;$2c
*$4ac $2c
	dco	break4   ,$4e0*$20	;$10

	dco	kowarecg ,$513*$20	;$08
	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e

ddev11	equ	$	; zone 4 stage 1 start
	dc.w	06-1		; counter

	dco	sisoocg  ,$374*$20	;$2c
	dco	senpukicg,$3a0*$20	;$2c
	dco	hashiracg,$3cc*$20	;$10
	dco	burancocg,$3dc*$20	;$20
*$3fc $04
	dco	hassyacg ,$4d8*$20	;$08
	dco	sballcg  ,$4f0*$20	;$12

ddev12	equ	$	; zone 5 stage 1 init
	dc.w	05-1		; counter
	dco	zone5cg  ,$000*$20	;$372

	dco	kanicg   ,$400*$20	;$44
	dco	hachicg  ,$444*$20	;$37
	dco	yadocg   ,$47b*$20	;$3d
	dco	arumacg  ,$4b8*$20	;$50
*$07

ddev13	equ	$	; zone 5 stage 1 start
	dc.w	08-1		; counter

	dco	bobincg  ,$380*$20	;$16
	dco	fetamacg ,$396*$20	;$24
	dco	tekyucg  ,$3ba*$20	;$04
*$3be-$3ff $42
	dco	imocg    ,$4ff*$20	;$10
	dco	switchcg ,$50f*$20	;$0c
	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e

ddev14	equ	$	; zone 6 stage 1 init
	dc.w	12-1		; counter
	dco	zone6cg  ,$000*$20	;$2a9
*$2a9 $17-$10
	dco	spcg     ,$2c0*$20	;$28
	dco	door6cg  ,$2e8*$20	;$08
	dco	yukaicg  ,$2f0*$20	;$12
	dco	butacg   ,$302*$20	;$2f
*$331 $13
	dco	rkagecg  ,$344*$20	;$04
	dco	mawaricg ,$348*$20	;$49
	dco	fetamacg ,$391*$20	;$24
	dco	nokocg   ,$3b5*$20	;$24
	dco	fire6cg  ,$3d9*$20	;$1c
	dco	dai6cg   ,$3f5*$20	;$04
*	dco	dai6cg   ,$3f9*$20	;$04
	dco	yukaecg  ,$4c3*$20	;$1c
*$3fd $03

ddev15	equ	$	; zone 6 stage 1 start
	dc.w	13-1		; counter

	dco	imocg    ,$2b0*$20	;$10
	dco	brobocg  ,$400*$20	;$29
	dco	unicg    ,$429*$20	;$1f
*$448 $18  efect
	dco	yukagcg  ,$460*$20	;$0f
	dco	yukahcg  ,$46f*$20	;$0f
	dco	elecg    ,$47e*$20	;$14
	dco	pyukacg  ,$492*$20	;$31
*	dco	yukaecg  ,$4c3*$20	;$1c
	dco	dai6cg   ,$3f9*$20	;$04
	dco	yukafcg  ,$4df*$20	;$30

	dco	switchcg ,$50f*$20	;$0c
	dco	togecg   ,$51b*$20	;$08
	dco	jumpcg   ,$523*$20	;$10
	dco	jump2cg  ,$533*$20	;$0e

ddev16	equ	$	; zone cg set
	dc.w	01-1		; counter

	dco	zonecg   ,$580*$20	;$80

ddev17	equ	$	; boss cg set
	dc.w	06-1		; counter

	dco	boss1cg  ,$400*$20	;$6c
	dco	boss2cg  ,$46c*$20	;$2a
*$7
	dco	masincg  ,$49d*$20	;$75
*$512
	dco	brobocg  ,$518*$20	;$29	27 28
	dco	sballcg  ,$518*$20	;$12
	dco	bfirecg  ,$52a*$20	;$11

ddev18	equ	$	; gole cg set
	dc.w	03-1		; counter

	dco	golecg   ,$680*$20	;$3a
*	dco	bigringcg,$400*$20	;$62
	dco	btencg   ,$4b6*$20	;$24
	dco	ebigringcg,$462*$20	;$54

ddev19	equ	$	; back to cg set
	dc.w	01-1		; counter

	dco	backtocg ,$541*$20	;$3b

;***************************************************************
;	special stage init cg set table
;***************************************************************
ddev20	equ	$	; game start init
	dc.w	17-1		; counter

	dco	spawacg  ,$000*$20	;$51
	dco	tilecg   ,$051*$20	;$f1
	dco	metalcg  ,$142*$20	;$f9
	dco	bobincg  ,$23b*$20	;$16

	dco	spgolecg ,$251*$20	;$12
	dco	spupcg   ,$263*$20	;$1b
*$27e
*$280~$2ef tile
	dco	sprevcg  ,$2f0*$20	;$09
*$300~$36f fish_1
	dco	sp1upcg  ,$370*$20	;$09
*$380~$3ef fish_2
	dco	spefeccg ,$3f0*$20	;$09
*$400~$46f fish_3
	dco	sphashcg ,$470*$20	;$09
*$480~$4ef bird_1
	dco	derucg   ,$4f0*$20	;$09
*$500~$56f bird_2
	dco	warpcg   ,$570*$20	;$09
*$580~$5ef bird_3
	dco	breakcg  ,$5f0*$20	;$09
*$600~$6ff awa
*$700~$76f kumo
	dco	sphouscg ,$770*$20	;$10

	dco	spzon1cg ,$797*$20	;$09
	dco	spzon2cg ,$7a0*$20	;$09
	dco	spzon3cg ,$7a9*$20	;$09
	dco	spzon4cg ,$797*$20	;$09
	dco	spzon5cg ,$7a0*$20	;$09
	dco	spzon6cg ,$7a9*$20	;$09

;***************************************************************
;	friend cg set table
;***************************************************************
ddev21	equ	$	; zone1
	dc.w	02-1		; counter

	dco	usagicg  ,$580*$20	;$12
	dco	fliccg   ,$592*$20	;$0e

ddev22	equ	$	; zone2
	dc.w	02-1		; counter

	dco	pengcg   ,$580*$20	;$12
	dco	azarcg   ,$592*$20	;$0e

ddev23	equ	$	; zone3
	dc.w	02-1		; counter

	dco	risucg   ,$580*$20	;$12
	dco	azarcg   ,$592*$20	;$0e

ddev24	equ	$	; zone4
	dc.w	02-1		; counter

	dco	fbutacg  ,$580*$20	;$12
	dco	fliccg   ,$592*$20	;$0e

ddev25	equ	$	; zone5
	dc.w	02-1		; counter

	dco	fbutacg  ,$580*$20	;$12
	dco	niwacg   ,$592*$20	;$0e

ddev26	equ	$	; zone6
	dc.w	02-1		; counter

	dco	usagicg  ,$580*$20	;$12
	dco	niwacg   ,$592*$20	;$0e

ddev27	equ	$	; chaos emeralds cg
	dc.w	02-1		; counter

	dco	chaoscg  ,$541*$20	;$10
	dco	sdsoniccg,$551*$20	;$1e

ddev28	equ	$	; ending cg
	dc.w	15-1		; counter

	dco	enkeicg  ,$000*$20	;$1cd
	dco	zone1cg  ,$1cd*$20	;$171
*$33e $1a
*efect	$340~$34f
	dco	greencg  ,$358*$20	;$04
*efect	$35c~$37f
*efect	$380~$39f
	dco	endblkcg ,$3a0*$20	;$25

	dco	edchaoscg,$3c5*$20	;$1c
	dco	endplaycg,$3e1*$20	;$143
	dco	lbosscg  ,$524*$20	;$2f

	dco	usagicg  ,$553*$20	;$12
	dco	niwacg   ,$565*$20	;$0e
	dco	pengcg   ,$573*$20	;$12
	dco	azarcg   ,$585*$20	;$0e
	dco	fbutacg  ,$593*$20	;$12
	dco	fliccg   ,$5a5*$20	;$0e
	dco	risucg   ,$5b3*$20	;$12
	dco	rogocg   ,$5c5*$20	;$30
*$5f5

ddev29	equ	$	; ending cg
	dc.w	03-1		; counter

	dco	edchaoscg,$3c5*$20	;$1c
	dco	endbosscg,$3e1*$20	;$8b
	dco	staffcg  ,$5a0*$20	;$60

ddev30	equ	$	;最後の一歩手前の中ボスだ！！
	dc.w	03-1		; counter

	dco	yukaecg  ,$518*$20	;$1c
	dco	boss7cg  ,$400*$20	;$90
	dco	switchcg ,$4a0*$20	;$0c

ddev31	equ	$	; 最後の決戦だ！！
	dc.w	05-1		; counter

	dco	b7legcg  ,$3a0*$20	;$1f
	dco	pistoncg ,$300*$20	;$9c
	dco	boss1cg  ,$400*$20	;$6c
	dco	boss7cg  ,$470*$20	;$90
	dco	bfirecg  ,$52a*$20	;$11

	end

*	dco	boss1cg  ,$400*$20	;$6c
*	dco	boss2cg  ,$46c*$20	;$31
*	dco	masincg  ,$49d*$20	;$75

*	dco	butacg   ,$400*$20	;$18
*	dco	bbombcg  ,$418*$20	;$04
*	dco	bakuhacg ,$41c*$20	;$24

*	dco	arumacg  ,$4f1*$20	;$50
*	dco	yadocg   ,$400*$20	;$3d

	dco	fish2cg  ,$49b*$20	;$20

	dco	bigringcg,$4ec*$20	;$62

*	dco	bomcg    ,$300*$20	;$3a
*	dco	futacg   ,$33a*$20	;$0a
