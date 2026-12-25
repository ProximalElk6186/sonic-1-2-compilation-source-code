;;;	addsym

*** yama ************************************************************************
;;;	nolist
	include	y_equ.lib
;;;	list
*********************************************************************************

	xdef	divdevtbl,mapinittbl

	xref	zone0dcg,zone0dmap,zone0dblk,zone0dpccg
	xref	zone00cg,zone00map,zone00blk,zonec00blk,zonec00cg,zone00pccg
*	xref	zone02cg,zone02map,zone02blk,zone02pccg
	xref	zone04cg,zone04map,zone04blk,zone04pccg
	xref	zone08cg,zone08map,zone08blk,zone08pccg
	xref	zone0acg,zone0amap,zone0ablk,zone0apccg
	xref	zone0bcg,zone0bmap,zone0bblk,zone0bpccg
	xref	zone0ccg,zone0cmap,zone0cblk,zone0cpccg
	xref	zone0fcg,zone0fmap,zone0fblk,zone0fpccg
	xref	zone10cg,zone10map,zone10blk,zone10pccg,zone101cg

;------------------------------------------------------------------------------
;player
	xref	bariacg,mutekicg,ssfxcg
;etc
	xref	zonecg,bigringcg,ebigringcg,btencg
	xref	swichcg,banevcg,banehcg,bane45cg
	xref	scorecg,playnocg,ringcg,itemcg,togecg,tencg
	xref	savecg,golecg,bjumpcg,togehcg,awacg,awapcg,awanocg
	xref	overcg,bakuhatucg,playnocg2,cagecg,playnocg3,sdmilescg
	xref	ham_cg_zone_figure,cg_stclear,cg_special_stage,cg_gems,sdsoniccg
	xref	perfectcg
;enemy
	xref	waspcg,bbatcg,octcg,stegocg
	xref	redzcg,seahorsecg,bfishcg
;boss
	xref	bossbacg,zdbcg,bossbmcg
	xref	bossafbcg,bosssmcg
	xref	boss00cg,bosshcg,boss0fcg,bossfcg
	xref	boss0bcg,boss0ccg,boss0acg,boss04cg

*** yama ************************************************************************
	xref	fly_cg,mole_cg,pirania_cg,prosio_cg,yado_cg,cup_cg,gamera_cg
	xref	saru_cg,mukade_cg,kani_cg,kamakiri_cg,hotal_cg
	xref	hitode_cg,tubo_cg,kumo_cg,valkrie_cg,coock_cg,msonic_cg
	xref	airplan_cg
	xref	cannon_cg
	xref	chean_cg
	xref	hagare_cg
	xref	itacan_cg
	xref	roll_cg
	xref	dai_cg
	xref	fire_cg
	xref	sorakumo_cg
	xref	beem_cg
	xref	catapalt_cg
	xref	elevator_cg
	xref	haner_cg
	xref	propera_cg
	xref	block_cg
	xref	fan_cg
	xref	ita_cg
	xref	b_fire_cg
	xref	boss10_cg
	xref	eggrun_cg
	xref	egghead_cg
	xref	eggstnd_cg
	xref	eggwdow_cg
	xref	lastboss_cg
	xref	sandcrab_cg
	xref	buster_cg
*********************************************************************************

;zone00
	xref	fire00cg,taki00cg,fball00cg,hashi00cg,cablecarcg
	xref	door00cg,cso00cg,moekasu00cg,stone00cg,csoballcg
;zone04
	xref	grteethcg,grspotcg,spikeblkcg,steamcg,hspikecg
	xref	nutcg,lavabubcg,pullcarcg,ropecg,wheelcg,flash04cg
;zone06
	xref	futa06cg,hagarecg
;zone08
	xref	brig08cg,falls08cg,gem08cg,pltfrm08cg,frntlite08cg,cork08cg
;zone0a
	xref	spikrngcg,padjetcg,corkcg,oilfallcg,feetcg
	xref	balprtscg,pivotcg,colapscg,springcg,swingcg
	xref	corkvcg,platcg,propcg,flamecg
;zone0b
	xref	mawaru0bcg,ochidai0bcg,tutasw0bcg,tuta0bcg,yuka0bcg
;zone0c
	xref	hasi0ccg,toge0ccg,box0ccg,ele0ccg,tubo0ccg
	xref	bampercg,bobincg,banebcg,bane1cg,ita0ccg,flippercg
;zone0d
	xref	dai0dcg,nami0dcg,hasira0dcg,bfutacg
	xref	dash0dcg,door0dcg,kaitencg,megacg,mdai0dcg,afutacg
;zone0f
	xref	suimencg,leafcg,sikakeyacg,door0fcg	;,fallcg

;special
	xref	bgcellscg,bomcg		;splightcg,startcg,
	xref	bspringcg,bangcg,shadowcg,shadow45cg,shadow90cg
	xref	emeraldcg,checkpointcg
	xref	nsplcg,nstrtcg,glintcg,charscg,tailscg

;friend
	xref	f_flickycg,f_risucg,f_nezumicg,f_niwatoricg,f_sarucg
	xref	f_washicg,f_butacg,f_azarashicg,f_pengincg,f_kamecg
	xref	f_kumacg,f_usagicg
;------------------------------------------------------------------------------


dco	macro	dco1,dco2
	dc.l	(dco1)
	dc.w	(dco2).and.$ffff
	endm

dcn	macro	dcn1,dcn2,dcn3,dcn4,dcn5,dcn6
	dc.l	(dcn1)*$1000000+(dcn4)
	dc.l	(dcn2)*$1000000+(dcn5)
	dc.l	(dcn3)*$1000000+(dcn6)
	endm

mapinittbl:
;		init set cg no
;		!  game set cg no
;		!  !  color no
;		!  !  !
	dcn	04,05,04,zone00cg,zone00blk,zone00map	;zone00
	dcn	06,07,05,zone00cg,zone00blk,zone00map	;zone01
	dcn	08,09,06,zone00cg,zone00blk,zone00map	;zone02
	dcn	10,11,07,zone00cg,zone00blk,zone00map	;zone03
	dcn	12,13,08,zone04cg,zone04blk,zone04map	;zone04
	dcn	12,13,08,zone04cg,zone04blk,zone04map	;zone05
	dcn	16,17,10,zone10cg,zone10blk,zone10map	;zone06
	dcn	18,19,11,zone00cg,zone00blk,zone00map	;zone07
	dcn	20,21,12,zone08cg,zone08blk,zone08map	;zone08
	dcn	22,23,13,zone00cg,zone00blk,zone00map	;zone09
	dcn	24,25,14,zone0acg,zone0ablk,zone0amap	;zone0a
	dcn	26,27,15,zone0bcg,zone0bblk,zone0bmap	;zone0b
	dcn	28,29,16,zone0ccg,zone0cblk,zone0cmap	;zone0c
	dcn	30,31,17,zone0dcg,zone0dblk,zone0dmap	;zone0d
	dcn	32,33,18,zone0dcg,zone0dblk,zone0dmap	;zone0e
	dcn	34,35,19,zone0fcg,zone0fblk,zone0fmap	;zone0f
	dcn	36,37,20,zone10cg,zone10blk,zone10map	;zone10

divdevtbl:
	dc.w	ddev00-divdevtbl	; game start init
	dc.w	ddev01-divdevtbl	; game start
	dc.w	ddev02-divdevtbl	; bakuhatu cg
	dc.w	ddev03-divdevtbl	; game over cg
	dc.w	ddev04-divdevtbl	; zone 00 init
	dc.w	ddev05-divdevtbl	; zone 00 start
	dc.w	ddev06-divdevtbl	; zone 01 init
	dc.w	ddev07-divdevtbl	; zone 01 start
	dc.w	ddev08-divdevtbl	; zone 02 init
	dc.w	ddev09-divdevtbl	; zone 02 start
	dc.w	ddev10-divdevtbl	; zone 03 init
	dc.w	ddev11-divdevtbl	; zone 03 start
	dc.w	ddev12-divdevtbl	; zone 04 init
	dc.w	ddev13-divdevtbl	; zone 04 start
	dc.w	ddev14-divdevtbl	; zone 05 init
	dc.w	ddev15-divdevtbl	; zone 05 start
	dc.w	ddev16-divdevtbl	; zone 06 init
	dc.w	ddev17-divdevtbl	; zone 06 start
	dc.w	ddev18-divdevtbl	; zone 07 init
	dc.w	ddev19-divdevtbl	; zone 07 start
	dc.w	ddev20-divdevtbl	; zone 08 init
	dc.w	ddev21-divdevtbl	; zone 08 start
	dc.w	ddev22-divdevtbl	; zone 09 init
	dc.w	ddev23-divdevtbl	; zone 09 start
	dc.w	ddev24-divdevtbl	; zone 0a init
	dc.w	ddev25-divdevtbl	; zone 0a start
	dc.w	ddev26-divdevtbl	; zone 0b init
	dc.w	ddev27-divdevtbl	; zone 0b start
	dc.w	ddev28-divdevtbl	; zone 0c init
	dc.w	ddev29-divdevtbl	; zone 0c start
	dc.w	ddev30-divdevtbl	; zone 0d init
	dc.w	ddev31-divdevtbl	; zone 0d start
	dc.w	ddev32-divdevtbl	; zone 0e init
	dc.w	ddev33-divdevtbl	; zone 0e start
	dc.w	ddev34-divdevtbl	; zone 0f init
	dc.w	ddev35-divdevtbl	; zone 0f start
	dc.w	ddev36-divdevtbl	; zone 10 init
	dc.w	ddev37-divdevtbl	; zone 10 start

	dc.w	ddev38-divdevtbl	; zone cg
	dc.w	ddev39-divdevtbl	; gole cg

	dc.w	ddev40-divdevtbl	; zone00 boss cg
	dc.w	ddev41-divdevtbl	; zone00 boss cg
	dc.w	ddev42-divdevtbl	; zone00 boss cg
	dc.w	ddev43-divdevtbl	; zone00 boss cg
	dc.w	ddev44-divdevtbl	; zone00 boss cg
	dc.w	ddev45-divdevtbl	; zone00 boss cg
	dc.w	ddev46-divdevtbl	; zone00 boss cg
	dc.w	ddev47-divdevtbl	; zone00 boss cg
	dc.w	ddev48-divdevtbl	; zone00 boss cg
	dc.w	ddev49-divdevtbl	; zone00 boss cg

	dc.w	ddev50-divdevtbl	; friend cg
	dc.w	ddev51-divdevtbl	; friend cg
	dc.w	ddev52-divdevtbl	; friend cg
	dc.w	ddev53-divdevtbl	; friend cg
	dc.w	ddev54-divdevtbl	; friend cg
	dc.w	ddev55-divdevtbl	; friend cg
	dc.w	ddev56-divdevtbl	; friend cg
	dc.w	ddev57-divdevtbl	; friend cg
	dc.w	ddev58-divdevtbl	; friend cg
	dc.w	ddev59-divdevtbl	; friend cg

	dc.w	ddev60-divdevtbl	; bonus init
	dc.w	ddev61-divdevtbl	; bonus start

*** yama ************************************************************************
	dc.w	ddev62-divdevtbl	; zone 06 ( kyodai senkan's boss)
	dc.w	ddev63-divdevtbl	; zone 06 ( kyodai senkan's boss)
*********************************************************************************
	dc.w	ddev64-divdevtbl	; cage cg set
*** shimada ************************************************************************
	dc.w	ddev65-divdevtbl	; bomb cg set
	dc.w	ddev66-divdevtbl	; hamano s?s clear


;***************************************************************
;	game start init cg set table
;***************************************************************
ddev00:	; game start init
	dc.w	04-1		; counter

	dco	scorecg,$6ca*$20	;$36
	dco	playnocg,$7d4*$20	;$0c
	dco	ringcg,$6bc*$20		;$0e
	dco	tencg,$4ac*$20		;$12
*	dco	playnocg3,$6f4*$20	;$0c

ddev01:	; game start
	dc.w	04-1		; counter

	dco	savecg,$47c*$20		;$10
	dco	itemcg,$680*$20		;$3c
	dco	bariacg,$4be*$20	;$20
	dco	mutekicg,$4de*$20	;$22
*	dco	golecg,$680*$20		;$3a
*	dco	cagecg,$680*$20			; $31

ddev02:	; 
	dc.w	03-1		; counter

	dco	bakuhatucg,$5a4*$20	;$44
*	dco	f_risucg,$580*$20	;$14
*	dco	f_flickycg,$594*$20	;$10
	dco	ssfxcg,$5f2*$20		;$0e
	dco	awapcg,$5e8*$20		;$0a

ddev03:	; 
	dc.w	01-1		; counter

	dco	overcg,$4de*$20		;$22

;***************************************************************
;	zone cg set table
;***************************************************************
;------------------------------------------------------------------------------
ddev04:	; zone 00 init
	dc.w	6-1		; counter
*	dco	zone00cg,$000*$20	;$392
*free  $392-$393 $02
*efect $394-$39d $0a
	dco	taki00cg,$39e*$20	;$18
	dco	hashi00cg,$3b6*$20	;$08
	dco	fire00cg,$3be*$20	;$14

	dco	waspcg,$3d2*$20		;$1c
*** yama ************************************************************************
	dco	saru_cg,saru_vram*$20	;$26
*********************************************************************************
	dco	bfishcg,$414*$20	;$16
*free  $42a-$433 $0a
*	dco	snailcg,$402*$20	;$1a

ddev05:	; zone 00 start
	dc.w	04-1		; counter

	dco	togecg,$434*$20		;$08
	dco	bane45cg,$43c*$20	;$20
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

;------------------------------------------------------------------------------
ddev06:	; sonic & miles
	dc.w	01-1		; counter

*	dco	playnocg,$7d4*$20	;$0c
	dco	playnocg2,$6f4*$20	;$0c

ddev07:	; miles & sonic
	dc.w	01-1		; counter

	dco	playnocg2,$7d4*$20	;$0c

ddev08:	; sonic & tails
	dc.w	01-1		; counter

*	dco	playnocg,$7d4*$20	;$0c
	dco	playnocg3,$6f4*$20	;$0c

ddev09:	; tails & sonic
	dc.w	01-1		; counter

	dco	playnocg3,$7d4*$20	;$0c

;------------------------------------------------------------------------------
ddev10:	; zone 03 init
ddev11:	; zone 03 start
;------------------------------------------------------------------------------
ddev12:	; zone 04 init
	dc.w	09-1		; counter
*	dco	zone04cg,$000*$20	;$30f
*free $30f-$33f $31 (49)
*efect $340-$35b $1c
*efect $35c-$367 $0c piston
*free $368-$377 $10
	dco	grteethcg,$378*$20	;$78
	dco	grspotcg,$3f0*$20	;$09
	dco	pullcarcg,$3f9*$20	;$04
	dco	ropecg,$3fd*$20		;$08
	dco	steamcg,$405*$20	;$0f
	dco	spikeblkcg,$414*$20	;$08
	dco	hspikecg,$41c*$20	;$08
*** yama ************************************************************************
	dco	kani_cg,kani_vram*$20		;$24
	dco	hitode_cg,hitode_vram*$20	;$0f
*********************************************************************************

ddev13:	; zone 04 start
	dc.w	09-1		; counter

	dco	swichcg,$424*$20	;$10
	dco	togecg,$434*$20		;$08
*** yama ************************************************************************
	dco	kamakiri_cg,kamakiri_vram*$20	;$20
*********************************************************************************
*	dco	bane45cg,$43c*$20	;$20
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

	dco	nutcg,$500*$20		;$36
	dco	lavabubcg,$536*$20	;$09
*	dco	rhombuscg,$53f*$20	;$20		take out
	dco	wheelcg,$55f*$20	;$0c
	dco	flash04cg,$56b*$20	;$04

*free $56f-$571 $03

*Super Sonic Efect $572-$57f

;------------------------------------------------------------------------------
ddev14:	; zone 05 init
ddev15:	; zone 05 start
;------------------------------------------------------------------------------
ddev16:	; zone 06 init
	dc.w	10-1		; counter

*	dco	zone10cg,$000*$20	;$36d
*	dco	zone101cg,$307*$20	;$072

;------------------------------------------------------------------------------
*** yama ************************************************************************
	dco	airplan_cg,airplan_vram*$20	;$4f
	dco	sorakumo_cg,sorakumo_vram*$20	;$12
	dco	propera_cg,propera_vram*$20	;$04
	dco	fan_cg,fan_vram*$20		;$1d

	dco	valkrie_cg,valkrie_vram*$20	;$19
	dco	hagarecg,hagare_vram*$20	;$0e

	dco	coock_cg,coock_vram*$20		;$1a
	dco	ita_cg,ita_vram*$20		;$0c
	dco	airplan_cg,airplan_vram*$20	;$4f
	dco	sorakumo_cg,sorakumo_vram*$20	;$12

ddev17:	; zone 06 start
	dc.w	14-1		; counter

	dco	propera_cg,propera_vram*$20	;$04
	dco	fan_cg,fan_vram*$20		;$1d
	dco	fire_cg,fire_vram*$20		;$0c
	dco	cannon_cg,cannon_vram*$20	;$18
	dco	beem_cg,beem_vram*$20		;$0a
	dco	roll_cg,roll_vram*$20		;$10
	dco	chean_cg,chain_vram*$20		;$14
	dco	b_fire_cg,b_fire_vram*$20	;$08
	dco	elevator_cg,elevator_vram*$20	;$0c
	dco	itacan_cg,itacan_vram*$20	;$36
	dco	haner_cg,haner_vram*$20		;$0c
	dco	catapalt_cg,catapalt_vram*$20	;$05
	dco	futa06cg,block_vram*$20		;$04
	dco	dai_cg,dai_vram*$20		;$0c
*********************************************************************************
;------------------------------------------------------------------------------
ddev18:	; zone 07 init
* hilltop
	dc.w	10-1		; counter
*	dco	zone00cg,$000*$20	;$394
*	dco	zonec00cg,$1fc*$20	;$182
*	dco	zone00pccg,$500*$20	;$02e
*free $37e-$394 $16(22)
*efect $394-$39d $0a
*efect $500-$51f $20
	dco	fire00cg,$39e*$20	;$14
	dco	stone00cg,$3b2*$20	;$14
	dco	cso00cg,$3c6*$20	;$18
	dco	csoballcg,$3de*$20	;$04
*** yama ************************************************************************
	dco	prosio_cg,prosio_vram*$20	;$13
	dco	yado_cg,yado_vram*$20		;$14
*********************************************************************************
*free  $3e2-$3e5 $04(04)

	dco	togecg,$434*$20		;$08
	dco	bane45cg,$43c*$20	;$20
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

ddev19:	; zone 07 start
	dc.w	03-1		; counter

	dco	cablecarcg,$3e6*$20	;$30
	dco	fball00cg,$416*$20	;$10
	dco	door00cg,$426*$20	;$04
*free $42a-$433 $0a(10)
*free $520-$571 $52(82)


*	dco	waspcg,$3e6*$20		;$1c
*	dco	snailcg,$402*$20	;$1a
*	dco	bfishcg,$41c*$20	;$16
*$432-$433 $02

*	dco	swichcg,$000*$20	;$10


;------------------------------------------------------------------------------
ddev20:	; zone 08 init
	ifnz	0
	dc.w	7-1		; counter
*	dco	zone08cg,$000*$20	;$2d5
*	dco	zone08pccg,$2e0*$20	;$015
*free $2d5-$2e7 $13(19)
*efect $2e8-$2ff

	dco	brig08cg,$300*$20	;$15
	dco	falls08cg,$315*$20	;$35 ***
	dco	pltfrm08cg,$34a*$20	;$10
	dco	frntlite08cg,$35a*$20	;$22
	dco	cork08cg,$37c*$20	;$16
	dco	gem08cg,$392*$20	;$20
*free $3b2-$3ff $4e(78)
	dco	nami0dcg,$400*$20	;$18
*free $418-$47b $64(100)

*	dco	collps08cg,$442*$20	;$13	kuzureru yuka
	endif

ddev21:	; zone 08 start
	ifnz	0
	dc.w	03-1		; counter

	dco	stegocg,$3b2*$20	;$32
	dco	redzcg,$500*$20		;$30
	dco	bbatcg,$530*$20		;$3a
*free $56a-$57f $12(22)
*	dco	awapcg,$5e8*$20		;$0a


*	dco	gatorcg,$300*$20	;$2c
*	dco	waspcg,$32c*$20		;$24
*	dco	bbatcg,$350*$20		;$3a
*	dco	octcg,$38a*$20		;$3a
*	dco	stegocg,$3c4*$20	;$32
*$3f6
*	dco	redzcg,$500*$20		;$30
*	dco	billfishcg,$530*$20	;$40


*	dco	gatorcg,$400*$20	;$2c
*	dco	waspcg,$400*$20		;$1c
*	dco	bbatcg,$400*$20		;$3a
*	dco	octcg,$400*$20		;$3a
*	dco	stegocg,$400*$20	;$32
*	dco	redzcg,$400*$20		;$30
*	dco	billfishcg,$400*$20	;$40
*	dco	seahorsecg,$400*$20	;$38
*	dco	bballcg,$400*$20	;$1b
*	dco	mamabubcg,$400*$20	;$18
*	dco	bubblercg,$400*$20	;$18
*	dco	snailcg,$400*$20	;$1a
*	dco	sandcrabcg,$400*$20	;$25
*	dco	bfishcg,$400*$20	;$16
	endif
;------------------------------------------------------------------------------
ddev22:	; zone 09 init
ddev23:	; zone 09 start
;------------------------------------------------------------------------------
ddev24:	; zone 0a init
	dc.w	09-1		; counter
*	dco	zone0acg,$000*$20	;$2b5
*free 2b5-2b5 $01(01)
*efect $2b6-$2e1 $2c
	dco	flamecg,$2e2*$20	;$12
	dco	platcg,$2f4*$20		;$18
	dco	spikrngcg,$30c*$20	;$20
	dco	padjetcg,$32c*$20	;$06
	dco	corkcg,$332*$20		;$04
	dco	oilfallcg,$336*$20	;$10
	dco	feetcg,$346*$20		;$0e
	dco	balprtscg,$354*$20	;$14
	dco	pivotcg,$368*$20	;$35

ddev25:	; zone 0a start
	dc.w	12-1		; counter
	dco	colapscg,$39d*$20	;$28
	dco	springcg,$3c5*$20	;$1e
	dco	swingcg,$3e3*$20	;$1c
	dco	corkvcg,$3ff*$20	;$04
	dco	propcg,$403*$20		;$1e
*free $421-$423 $03(03)
	dco	swichcg,$424*$20	;$10
	dco	togecg,$434*$20		;$08
	dco	bane45cg,$43c*$20	;$20
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

	dco	seahorsecg,$500*$20	;$38
	dco	octcg,$538*$20		;$3a

;------------------------------------------------------------------------------
ddev26:	; zone 0b init
	dc.w	06-1		; counter
*	dco	zone0bcg,$000*$20	;$3a8
*free $3a8-$3d3 $2c(44)

	dco	mawaru0bcg,$3d4*$20	;$20
	dco	ochidai0bcg,$3f4*$20	;$1a
	dco	tutasw0bcg,$40e*$20	;$10
	dco	tuta0bcg,$41e*$20	;$0a

*** yama ************************************************************************
	dco	hotal_cg,hotal_vram*$20		;$18
	dco	mukade_cg,mukade_vram*$20	;$0a
*********************************************************************************

*free $428-$42b $04(04)

ddev27:	; zone 0b start
	dc.w	06-1		; counter
	dco	togehcg,$42c*$20	;$08
	dco	togecg,$434*$20		;$08
	dco	yuka0bcg,$43c*$20	;$04
	dco	bjumpcg,$440*$20	;$1c
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

;------------------------------------------------------------------------------
ddev28:	; zone 0c init
	dc.w	10-1		; counter
*	dco	zone0ccg,$000*$20	;$330
*	dco	zone0cpccg,$3d0*$20	;$02c
*efect $330-$33f $10(16)
*free  $340-$346 $07(07)
*efect $540-$57f $40(64)	dual mode efect $740-$77f $40(64)

*	dco	sandcrabcg,$347*$20	;$25
	dco	sandcrab_cg,sandcrab_vram*$20	;$28
	dco	box0ccg,$36c*$20	;$10
	dco	hasi0ccg,$37c*$20	;$04
	dco	toge0ccg,$380*$20	;$04
	dco	ele0ccg,$384*$20	;$04
	dco	tubo0ccg,$388*$20	;$0c
	dco	bampercg,$394*$20	;$06	*
	dco	bobincg,$39a*$20	;$18	*
	dco	flippercg,$3b2*$20	;$34	*
	dco	ita0ccg,$3e6*$20	;$1c

ddev29:	; zone 0c start
	dc.w	06-1		; counter

	dco	banebcg,$402*$20	;$20
	dco	bane1cg,$422*$20	;$12
	dco	togecg,$434*$20		;$08
	dco	bane45cg,$43c*$20	;$20
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c


;------------------------------------------------------------------------------
ddev30:	; zone 0d init
	dc.w	09-1		; counter
*	dco	zone0dcg,$000*$20	;$363
*free  $363-$36f $0d
*efect $370-$371 $02

	dco	hasira0dcg,$373*$20	;$21
	dco	door0dcg,$394*$20	;$08
	dco	dash0dcg,$39c*$20	;$04
	dco	dai0dcg,$3a0*$20	;$10
	dco	kaitencg,$3b0*$20	;$30
	dco	afutacg,$3e0*$20	;$20

	dco	nami0dcg,$400*$20	;$18
	dco	mdai0dcg,$418*$20	;$18
	dco	bfutacg,$430*$20	;$04

ddev31:	; zone 0d start
	dc.w	07-1		; counter

*** yama ************************************************************************
	dco	kumo_cg,kumo_vram*$20	;$2d
	dco	tubo_cg,tubo_vram*$20	;$20
*********************************************************************************
	dco	togecg,$434*$20		;$08
	dco	megacg,$43c*$20		;$04
	dco	bjumpcg,$440*$20	;$1c
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c
*	dco	awapcg,$5e8*$20		;$0a

;------------------------------------------------------------------------------
ddev32:	; zone 0e init
	dc.w	01-1		; counter
*	dco	zone0dcg,$000*$20	;$363
*free  $363-$47b $119(281)
*free  $500-$57f $80(128)
	dco	door0dcg,$328*$20	;$08

ddev33:	; zone 0e start
*** yama ************************************************************************
	dc.w	05-1		; counter
	dco	msonic_cg,msonic_vram*$20	;$d9
	dco	eggwdow_cg,eggwdow_vram*$20	;$08
	dco	eggrun_cg,eggrun_vram*$20	;$4c
	dco	egghead_cg,egghead_vram*$20	;$18
	dco	eggstnd_cg,eggstnd_vram*$20	;$1c
*********************************************************************************


;------------------------------------------------------------------------------
ddev34:	; zone 0f init
	dc.w	04-1		; counter
*	dco	zone0fcg,$000*$20	;$3f5	$3ea
*	dco	zone0fpccg,$3e0*$20	;$011
*free  $3f5-$3f7 $03
	dco	door0fcg,$3f8*$20	;$08
	dco	suimencg,$400*$20	;$10
	dco	leafcg,$410*$20		;$07
	dco	sikakeyacg,$417*$20	;$11

ddev35:	; zone 0f start
	dc.w	08-1		; counter

*** yama ************************************************************************
	dco	pirania_cg,pirania_vram*$20	;$18
	dco	fly_cg,fly_vram*$20		;$09
	dco	mole_cg,mole_vram*$20		;$32
*********************************************************************************
*free  $553-$556 $04
*efect $557-$55a $04
	dco	awacg,$55b*$20		;$25

*	dco	awapcg,$5e8*$20		;$0a

*efect $428-$433 $0c
	dco	togecg,$434*$20		;$08
*free  $43c-$43f $04
	dco	bjumpcg,$440*$20	;$1c
	dco	banevcg,$45c*$20	;$14
	dco	banehcg,$470*$20	;$0c

*	dco	fallcg,$428*$20		;$04

;------------------------------------------------------------------------------
ddev36:	; zone 10 init
	dc.w	01-1		; counter
*	dco	zone10cg,$000*$20	;$36d
*free  $3c3-$47b $b9(185)
	dco	airplan_cg,airplan_vram*$20	;$4f

ddev37:	; zone 10 start
	dc.w	06-1		; counter
*** yama ************************************************************************
	dco	sorakumo_cg,sorakumo_vram*$20	;$12
	dco	propera_cg,propera_vram*$20	;$04
	dco	fan_cg,fan_vram*$20		;$1d
	dco	valkrie_cg,valkrie_vram*$20	;$19
	dco	gamera_cg,gamera_vram*$20	;$39
	dco	cup_cg,cup_vram*$20		;$1c
*********************************************************************************

;------------------------------------------------------------------------------
ddev38:						; hamano stage clear
	dc.w	04-1		; counter
	dco	ham_cg_zone_figure,$580*$20	;$5e
	dco	cg_stclear,$5b0*$20		;$44
	dco	sdsoniccg,$5f4*$20		;$0c
	dco	perfectcg,$540*$20		;$0e

;------------------------------------------------------------------------------
ddev39:	; gole cg set
	dc.w	01-1		; counter

	dco	golecg,$434*$20		;$4e
*	dco	golecg,$680*$20		;$3a	$52

*	dco	bigringcg,$400*$20	;$62
*	dco	btencg,$4b6*$20		;$24
*	dco	ebigringcg,$462*$20	;$54

;------------------------------------------------------------------------------
; Boss CG
;------------------------------------------------------------------------------
ddev40:	; zone00 boss cg set	chem. boss	boss1 (vacume)
	dc.w	05-1
	dco	bossbacg,$420*$20	;$60	$383 $373 $400
	dco	zdbcg,$500*$20		;$70	$3d3 $460
	dco	bossafbcg,$418*$20	;$08	$443 $4d0
	dco	bosssmcg,$570*$20	;$10	$44b $4d8
	dco	bossbmcg,$580*$20	;$64

ddev41:	; zone00 boss cg set	drill/car boss	boss2 (boss drill)
	dc.w	04-1

	dco	bossbacg,$3a0*$20	;$60	used to be $400*$20
	dco	boss00cg,$400*$20	;$80
	dco	bosshcg,$56c*$20	;$14
	dco	bossbmcg,$580*$20	;$64

ddev42:	; zone00 boss cg set	hill top boss	boss 3
	dc.w	04-1
	dco	bossbacg,$3c1*$20		;$60
	dco	bossfcg,$421*$20		;$6b
	dco	bossbmcg,$580*$20		;$64
	dco	bosssmcg,$5e4*$20		;$10

ddev43:	; zone00 boss cg set	hammer boss	boss4
	dc.w	03-1
	dco	bossbacg,$500*$20		;$60	
	dco	boss0fcg,$3e0*$20		;$a9	400
	dco	bossbmcg,$580*$20	;$64

ddev44:	; zone00 boss cg set	dust hill boss	boss 5
	dc.w	03-1
	dco	bossbacg,$500*$20		;$60	310
	dco	boss0bcg,$3c0*$20		;$cc	370
	dco	bossbmcg,$580*$20	;$64

ddev45: ; zone00 boss cg set	casino boss	boss 6
	dc.w	03-1
	dco	bossbacg,$500*$20		;$60	3a7
	dco	boss0ccg,$407*$20		;$85
	dco	bossbmcg,$580*$20	;$64
ddev46: ; zone00 boss cg set	metropolis boss	boss 7
	dc.w	04-1
	dco	bossbacg,$500*$20		;$60
	dco	boss04cg,$37c*$20		;$7c
	dco	bossafbcg,$560*$20		;$08
	dco	bossbmcg,$580*$20	;$64
ddev47: ; zone00 boss cg set	oil ocean boss	boss 8
	dc.w	02-1
	dco	boss0acg,$38c*$20		;$ad
	dco	bossbmcg,$580*$20	;$64
*** yama ************************************************************************
ddev48:	; zone0e boss cg set
	dc.w	01-1
	dco	bossbmcg,$580*$20	;$64
ddev49:	; zone00 boss cg set
	dc.w	01-1
	dco	lastboss_cg,lastboss_vram*$20	;$147
*********************************************************************************

 IFNZ 0


*	dc.w	06-1		; counter
	dc.w	03-1

	dco	bossbacg,$460*$20	;$60	used to be $400*$20
	dco	boss00cg,$4c0*$20	;$80
	dco	bosshcg,$540*$20	;$0c

	dco	bossbacg,$400*$20	;$60	used to be $400*$20
	dco	zdbcg,$460*$20		;$70
	dco	bossafbcg,$4d0*$20	;$08
	dco	bosssmcg,$4d8*$20	;$10
	
	dco	boss00cg,$4e8*$20	;$80
	dco	bosshcg,$568*$20	;$0c

*	dco	boss1cg,$400*$20	;$6c
*	dco	boss2cg,$46c*$20	;$2a
*$7
*	dco	masincg,$49d*$20	;$75
*$512
*	dco	brobocg,$518*$20	;$29	27 28
*	dco	sballcg,$518*$20	;$12
*	dco	bfirecg,$52a*$20	;$11
 ENDIF

;------------------------------------------------------------------------------
;	friend cg set
;------------------------------------------------------------------------------
ddev50:	; zone00
	dc.w	02-1		; counter
	dco	f_risucg,$580*$20	;$14
	dco	f_flickycg,$594*$20	;$10

ddev51:	; zone0b
	dc.w	02-1		; counter
	dco	f_nezumicg,$580*$20	;$14
	dco	f_niwatoricg,$594*$20	;$10

ddev52:	; zone04 & zone07
	dc.w	02-1		; counter
	dco	f_sarucg,$580*$20	;$14
	dco	f_washicg,$594*$20	;$10

ddev53:	; zone0e
	dc.w	02-1		; counter
	dco	f_butacg,$580*$20	;$12
	dco	f_niwatoricg,$594*$20	;$10

ddev54:	; zone08
	dc.w	02-1		; counter
	dco	f_nezumicg,$580*$20	;$14
	dco	f_azarashicg,$594*$20	;$0e

ddev55:	; zone0a
	dc.w	02-1		; counter
	dco	f_pengincg,$580*$20	;$12
	dco	f_azarashicg,$594*$20	;$0e

ddev56:	; zone10
	dc.w	02-1		; counter
	dco	f_kamecg,$580*$20	;$14
	dco	f_niwatoricg,$594*$20	;$10

ddev57:	; zone0c
	dc.w	02-1		; counter
	dco	f_kumacg,$580*$20	;$14
	dco	f_flickycg,$594*$20	;$10

ddev58:	; zone0d
	dc.w	02-1		; counter
	dco	f_usagicg,$580*$20	;$12
	dco	f_washicg,$594*$20	;$10

ddev59:	; zone0f
	dc.w	02-1		; counter
	dco	f_pengincg,$580*$20	;$12
	dco	f_flickycg,$594*$20	;$10

;------------------------------------------------------------------------------
ddev60:
	dc.w	13-1
; Foreground Cells $000 - $173
	dco	emeraldcg,$0174*$20		; $2e
	dco	checkpointcg,$01a2*$20		; $58
	dco	nsplcg,$01fa*$20		; $3e		$42
	dco	shadowcg,$023c*$20		; $26
	dco	shadow45cg,$0262*$20		; $3a
	dco	shadow90cg,$029c*$20		; $19
	dco	bangcg,$2b5*$20			; $30
; Sonic DMA buffer $2e5 - $2ff
; Miles DMA buffer $300 - $315
; Tail  DMA buffer $316 - $321
	dco	bspringcg,$322*$20		; $68
	dco	nstrtcg,$38a*$20		; $30		$50 
; 6 cells here
	dco	charscg,$3df*$20		; $0d
	dco	bgcellscg,$0700*$20		; $7f
	dco	glintcg,$77f*$20		; $25
	dco	tailscg,$7a4*$20		; $05	NEW

ddev61:
	dc.w	1-1

	dco	bomcg,$38a*$20			; $50

*** yama ************************************************************************
ddev62:
	dc.w	5-1
	dco	boss10_cg,boss10_vram*$20	; $75
	dco	eggrun_cg,eggrun_vram*$20	;$4c
	dco	egghead_cg,egghead_vram*$20	;$18
	dco	eggstnd_cg,eggstnd_vram*$20	;$1c
	dco	bossbmcg,$580*$20	;$64

ddev63:
	dc.w	3-1
	dco	airplan_cg,airplan_vram*$20	;$4f
	dco	buster_cg,buster_vram*$20	;$4f
	dco	sorakumo_cg,sorakumo_vram*$20	;$12
*********************************************************************************

ddev64:
	dc.w	1-1
	dco	cagecg,$680*$20			; $31

***shimada ******************************************************************************

ddev65:
	dc.w	1-1
	dco	bakuhatucg,$5a4*$20		;$44	Sep 14th shimada

ddev66:						; hamano s?s clear
	dc.w	04-1		; counter
	dco	ham_cg_zone_figure,$580*$20	;$5e
	dco	cg_stclear,$5b0*$20		;$44
	dco	sdmilescg,$5f4*$20		;$0c
	dco	perfectcg,$540*$20		;$0e

;------------------------------------------------------------------------------
;;;;	align
;------------------------------------------------------------------------------
	end
