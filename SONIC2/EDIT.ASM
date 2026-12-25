	addsym
	nolist
	include	"equ.lib"
*** yama ************************************************************************
	include	"y_equ.lib"
*********************************************************************************
	include	"macro.lib"
	list

	xref	colichgpat
	xref	ringpat,itempat,butapat,kanipat,hachipat,togepat
	xref	fishpat,fish2pat,mogurapat,shimapat2,jyamapat
	xref	musipat,kamerepat,arumapat,kagebpat,ballpat
	xref	firepat,fblockpat,signalpat,yoganpat,yogan2pat
	xref	usapat,yadopat,daipat,break2pat
	xref	batpat,z5daipat,dai2pat,switchpat,z4daipat
	xref	elevpat,pedalpat,steppat,funpat,sisoopat,hassyapat
	xref	brobopat,unipat,yaripat,udaipat,kazaripat,kassyapat
	xref	awapat,mizupat,boupat,benpat,fetamapat,mawarupat,hagurumapat
	xref	patapat,yukafpat,nokopat,dai4pat,yukaepat,fire6pat
	xref	elepat,yukaipat,scolipat,imopat,savepat,bigringpat,btenpat
	xref	actionsub,actwkchk,frameout,playpat,dualmodesub
	xref	flicpat,usagipat,pengpat,azarpat,fbutapat,niwapat,risupat

*** yama ************************************************************************
	xref	fly_pt
	xref	mole_pt
	xref	pirania_pt
	xref	yado_pt
	xref	fball_pt
	xref	prosio_pt
	xref	cup_pt
	xref	gamera_pt
	xref	saru_pt
	xref	mukade_pt
	xref	kani_pt
	xref	kamakiri_pt
	xref	hotal_pt
	xref	hitode_pt
	xref	tubo_pt
	xref	kumo_pt
	xref	coock_pt
	xref	valkrie_pt
	xref	sorakumo_pt
	xref	propera_pt
	xref	fan_pt
	xref	ita_pt
	xref	fire_pt
	xref	cannon_pt
	xref	beem_pt
	xref	roll_pt
	xref	chean_pt
	xref	b_fire_pt
	xref	elevator_pt
	xref	itacan_pt
	xref	haner_pt
	xref	catapalt_pt
	xref	hagare_pt
	xref	block_pt
	xref	dai_pt
	xref	boss10_pt
	xref	sandcrab_pt
*********************************************************************************

	xref	kaitenpat,prodaipat,dash0dpat,door0dpat,megapat
	xref	frntlitpat,gempat,wfallpat,pltfrmpat
	xref	takipat,banepat,dai00pat,cablecarpat,golepat
	xref	ytamapat,door07pat,bryukapat,scopecpat,nemotopat,stonepat
	xref	padjetpat,spikringpat,springpat,spballpat,buranko0apat,corkpat
	xref	pivotpat,colapspat,feetpat,buranko0fpat,dai0fpat,sikakeyapat
	xref	fall0fpat,ochipat,nobipat,bjumppat,feetpat2
	xref	steampat,hammarpat,tobirapat,bwallpat,spikeblkpat,nutpat,crankpat
	xref	rhombuspat,rope04pat,lavabubpat
	xref	spintpat,buranko0bpat,ochidaipat,mawarupat,door0bpat,tekyupat
	xref	ldaipat,bfutapat,kdaipat,rdaipat,fjumppat
	xref	tswitchpat,tutapat,sdoorpat,kuzurepat,dai3pat,proppat
	xref	bobinpat,bane1pat,banebpat,flipperpat,hasi0cpat
	xref	toge0cpat,box0cpat,ele0cpat,tubo0cpat,bamperpat,ita0cpat
	xref	chainpat,masinpat

	xref	redzpat,bfishpat,seahorsepat,horsepat
	xref	stegopat,wasppat,gatorpat,bbatpat,octpat,wfish2pat,snailpat

	xdef	edit

playerflag	equ	$2a		;1: playerflag
dashmode	equ	$39		;1: dash mode
auto_move	equ	3*2
;------------------------------------------------------------------------------
edit:
	moveq	#0,d0
	move.b	editmode,d0
	move.w	edit_move_tbl(pc,d0.w),d1
	jmp	edit_move_tbl(pc,d1.w)
edit_move_tbl:
	dc.w	editinit-edit_move_tbl
	dc.w	editmove-edit_move_tbl
editinit:
	addq.b	#word,editmode
	move.w	scralim_up,editstack
	move.w	scralim_n_down,editstack2
*	move.w	#$0000,scralim_up
*	move.w	#$0720,scralim_n_down
	cmpi.b	#$10,stageno
	bne.b	.jump00
	move.w	#$0000,scralim_left
	move.w	#$3fff,scralim_right
.jump00:
	andi.w	#$07ff,playerwk+yposi
	andi.w	#$07ff,scra_v_posit
	andi.w	#$07ff,scrb_v_posit
	clr.b	scrollstop
	move.b	#0,patno(a0)
	move.b	#0,mstno(a0)
	cmpi.b	#spgamemd,gmmode
	bne.b	.jump0
*	move.w	#$000,rotspd
*	move.w	#$000,rotdir
	moveq	#7-1,d0
	bra.b	.jump1
.jump0:
	moveq	#0,d0
	move.b	stageno,d0
.jump1:
	lea	edittbl,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d6
	cmp.b	editno,d6
	bhi.b	.jump
	move.b	#0,editno
.jump:
	bsr.w	editpatchg
	move.b	#12,edittimer
	move.b	#1,edittimer+1
editmove:
	moveq	#7-1,d0
	cmpi.b	#spgamemd,gmmode
	beq.b	.jump
	moveq	#0,d0
	move.b	stageno,d0
.jump:
	lea	edittbl,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d6
	bsr.w	editwalk
*	bsr.w	dirsprset
	jmp	actionsub
editwalk:
	moveq	#0,d4
	move.w	#1,d1
	move.b	swdata1+1,d4
	andi.w	#$0f,d4
	bne.b	.jump0
	move.b	swdata1,d0
	andi.w	#$0f,d0
	bne.b	.jump
	move.b	#12,edittimer
	move.b	#$0f,edittimer+1
	bra.w	.lend
.jump:
	subq.b	#1,edittimer
	bne.b	.jump1
	move.b	#1,edittimer
	addq.b	#1,edittimer+1
*	cmpi.b	#255,edittimer+1
	bne.b	.jump0
	move.b	#255,edittimer+1
.jump0:
	move.b	swdata1,d4
.jump1:
	moveq	#0,d1
	move.b	edittimer+1,d1
	addq.w	#1,d1

	swap	d1
	asr.l	#4,d1
	move.l	yposi(a0),d2
	move.l	xposi(a0),d3
	btst.l	#0,d4			*swdata+0
	beq.b	.jump2
	sub.l	d1,d2			*yposi
	moveq	#0,d0
	move.w	scralim_up,d0
	swap	d0
	cmp.l	d0,d2
	bge.b	.jump2
	move.l	d0,d2
.jump2:
	btst.l	#1,d4			*swdata+0
	beq.b	.jump3
	add.l	d1,d2			*yposi
	moveq	#0,d0
	move.w	scralim_n_down,d0
	addi.w	#$e0-1,d0
	swap	d0
	cmp.l	d0,d2
	blt.b	.jump3
	move.l	d0,d2
.jump3:
	btst.l	#2,d4			*swdata+0
	beq.b	.jump4
	sub.l	d1,d3			*xposi
	bcc.b	.jump4
	moveq	#0,d3
.jump4:
	btst.l	#3,d4			*swdata+0
	beq.b	.jump5
	add.l	d1,d3			*xposi
.jump5:
	move.l	d2,yposi(a0)
	move.l	d3,xposi(a0)
.lend:
	btst.b	#6,swdata1+0		* a button check
	beq.b	.jump7
	btst.b	#5,swdata1+1		* c button check
	beq.b	.jump77
	subq.b	#1,editno
	bcc.b	.jump6
	add.b	d6,editno
	bra.b	.jump6
.jump77:
	btst.b	#6,swdata1+1
	beq.b	.jump7
	addq.b	#1,editno
	cmp.b	editno,d6
	bhi.b	.jump6
	move.b	#0,editno
.jump6:
	bra.w	editpatchg
.jump7:
	btst.b	#5,swdata1+1		* c button check
	beq.b	.jump8
	jsr	actwkchk
	bne.b	.worknai		;z=0:ok	z=1:no
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	patbase(a0),actno(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	actflg(a0),cddat(a1)
	andi.b	#$7f,cddat(a1)
	moveq	#0,d0
	move.b	editno,d0
	lsl.w	#3,d0
	move.b	4(a2,d0.w),userflag(a1)
	rts
.worknai:
.jump8:
	btst.b	#4,swdata1+1		* b button check
	beq.b	.jump9
	moveq	#0,d0
	move.w	d0,editmode
	lea	playerwk,a1
	move.l	#playpat,patbase(a1)
	move.w	#$0780,sproffset(a1)
	tst.w	dualmode		; dual mode check
	beq.b	.end
	move.w	#$0780/2,sproffset(a1)
.end:
	bsr.b	.sub
	move.b	#19,sprvs(a1)
	move.b	#09,sprhs(a1)
*	lea	playerwk2,a1
*	move.w	#auto_move,automode
*	bsr.b	.sub
*	move.b	#15,sprvs(a1)
*	move.b	#09,sprhs(a1)
*	move.w	xposi(a0),xposi(a1)
*	move.w	yposi(a0),yposi(a1)

	move.w	editstack,scralim_up
	move.w	editstack2,scralim_n_down
	cmpi.b	#spgamemd,gmmode
	bne.b	.jump9
*	clr.w	rotdir
*	move.w	#$040,rotspd
*	move.l	#playpat,playerwk+patbase
*	move.w	#$0780,playerwk+sproffset
	move.b	#02,playerwk+mstno
	bset.b	#cd_ball,playerwk+cddat
	bset.b	#cd_jump,playerwk+cddat
.jump9:
	rts
.sub:
	move.b	d0,mstno(a1)
	move.w	d0,xposi+2(a1)
	move.w	d0,yposi+2(a1)
	move.b	d0,playerflag(a1)
	move.b	d0,dashmode(a1)
	move.w	d0,xspeed(a1)
	move.w	d0,yspeed(a1)
	move.w	d0,mspeed(a1)
	move.b	#$02,cddat(a1)
	move.b	#word,r_no0(a1)
	move.b	#0,r_no1(a1)
	rts

editpatchg:
	moveq	#0,d0
	move.b	editno,d0
	lsl.w	#3,d0
	move.l	0(a2,d0.w),patbase(a0)
	move.w	6(a2,d0.w),sproffset(a0)
	move.b	5(a2,d0.w),patno(a0)
*	move.b	4(a2,d0.w),userflag(a0)
	bsr.w	dualmodesub
	rts

dcblw	macro	\1,\2,\3,\4,\5
	dc.l	(\1)*$1000000+(\2)
	dc.w	(\4)+(\5)*$100
	dc.w	(\3)
	endm

edittbl:
	dc.w	edit00tbl-edittbl
	dc.w	edit01tbl-edittbl
	dc.w	edit02tbl-edittbl
	dc.w	edit03tbl-edittbl
	dc.w	edit04tbl-edittbl
	dc.w	edit05tbl-edittbl
	dc.w	edit06tbl-edittbl
	dc.w	edit07tbl-edittbl
	dc.w	edit08tbl-edittbl
	dc.w	edit09tbl-edittbl
	dc.w	edit0atbl-edittbl
	dc.w	edit0btbl-edittbl
	dc.w	edit0ctbl-edittbl
	dc.w	edit0dtbl-edittbl
	dc.w	edit0etbl-edittbl
	dc.w	edit0ftbl-edittbl
	dc.w	edit10tbl-edittbl
edit01tbl:
edit02tbl:
edit03tbl:
edit09tbl:
edit0etbl:
	dc.w	02
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:



edit00tbl:
;zone00
	dc.w	19
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:
	dcblw	taki_act,takipat,$239e,0,$00		;7:
	dcblw	taki_act,takipat,$239e,3,$02		;7:
	dcblw	taki_act,takipat,$239e,5,$04		;7:
	dcblw	shima_act,dai00pat,$4000,0,$01		;8:
	dcblw	shima_act,dai00pat,$4000,1,$9a		;8:
	dcblw	toge_act,togepat,$2434,0,$00		;10:

	dcblw	sjump_act,banepat,$045c,0,$81		;3: banev
	dcblw	sjump_act,banepat,$0470,3,$90		;3: baneh
	dcblw	sjump_act,banepat,$045c,6,$a0		;3: banevr
	dcblw	sjump_act,banepat,$043c,7,$30		;3: bane45
	dcblw	sjump_act,banepat,$043c,10,$40		;3: bane45r

	dcblw	wasp_act,wasppat,$03d2,0,$00		;25   ""    ""
*	dcblw	snail_act,snailpat,$0402,0,$00		;25   ""    ""
	dcblw	wfish2_act,wfish2pat,$0414,0,$00	;21   ""    ""
*** yama ************************************************************************
	dcblw	y_saru_act,saru_pt,saru_vram,0,saru_ia	;3:
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1



*	dcblw	gole_act,golepat,$0680,0,$00		;21   ""    ""


*	dcblw	redz_act,redzpat,$0500,0,$00		;20: will change
*	dcblw	bfish_act,bfishpat,$2530,0,$00		;21   ""    ""
*	dcblw	seahorse_act,horsepat,$2570,0,$00	;22   ""    ""
*	dcblw	skyhorse_act,horsepat,$2570,0,$00	;23   ""    ""
*	dcblw	stego_act,stegopat,$23c4,0,$00		;24   ""    ""
*	dcblw	wasp_act,wasppat,$032c,0,$00		;25   ""    ""
*	dcblw	gator_act,gatorpat,$2300,0,$00		;26   ""    ""
*	dcblw	bbat_act,bbatpat,$2350,0,$00		;27   ""    ""
*	dcblw	oct_act,octpat,$238a,0,$00		;28   ""    ""

edit04tbl:
edit05tbl:
;zone04 metropolis
	dc.w	34

	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:
	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;4:

	dcblw	steam_act,steampat,$6000,7,$01		;5:
	dcblw	hammar_act,hammarpat,$2000,0,$01	;6:
	dcblw	hammar_act,hammarpat,$2000,1,$11	;7:
	dcblw	tobira_act,tobirapat,$6000,0,$80	;8:
	dcblw	tobira_act,tobirapat,$6000,1,$13	;9:
	dcblw	switch_act,switchpat,$0424,2,$00	;10:
	dcblw	door07_act,door07pat,$6000,1,$01	;11:
	dcblw	bwall_act,bwallpat,$8680,0,$01		;12:
	dcblw	bwall_act,bwallpat,$8680,1,$11		;13:
	dcblw	spikeblk_act,spikeblkpat,$6414,4,$00	;14:
	dcblw	nut_act,nutpat,$2500,0,$04		;15:
	dcblw	movedai_act,tobirapat,$6000,1,$00	;16:
	dcblw	dai2_act,tobirapat,$6000,1,$07		;17:
*	dcblw	kassya_act,kassyapat,$63f9,0,$00	;18:
	dcblw	spike_act,spikeblkpat,$241c,0,$00	;19:
	dcblw	crank_act,crankpat,$6000,0,$00		;20:
	dcblw	crank_act,crankpat,$6000,1,$10		;21:
	dcblw	crank_act,crankpat,$6000,2,$20		;22:
*	dcblw	rhombus_act,rhombuspat,$653f,0,$00	;23:
	dcblw	haguruma_act,hagurumapat,$e378,0,$10	;24:
	dcblw	bgsprp_act,lavabubpat,$4536,5,$22	;25:
	dcblw	bgspr_act,rope04pat,$43fd,0,$00		;26:
	dcblw	bgspr_act,rope04pat,$43fd,1,$01		;27:
	dcblw	bgspr_act,rope04pat,$23fd,2,$03		;28:
	dcblw	tobira_act,tobirapat,$6000,0,$b0	;8:
*** yama ************************************************************************
	dcblw	y_kani_act,kani_pt,kani_vram,0,kani_ia
	dcblw	y_hitode_act,hitode_pt,hitode_vram,0,hitode_ia
	dcblw	y_kamakiri_act,kamakiri_pt,kamakiri_vram,0,kamakiri_ia
*********************************************************************************
	dcblw	scopec_act,scopecpat,$8680,0,$00	;15:
	dcblw	scopec_act,scopecpat,$8680,1,$01	;15:
	dcblw	scopec_act,scopecpat,$8680,2,$02	;15:
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit06tbl:
;zone06
	dc.w	32
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	clselect_act,colichgpat,$06bc,0,$00	;3:
	dcblw	save_act,savepat,$047c,0,$01		;3:

*** yama ************************************************************************
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,0,sorakumo1_ia
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,1,sorakumo2_ia
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,2,sorakumo3_ia
	dcblw	y_propera_act,propera_pt,propera_vram,0,propera_ia
	dcblw	y_fan_act,fan_pt,fan_vram,0,fan0_ia
	dcblw	y_fan_act,fan_pt,fan_vram,0,fan1_ia
	dcblw	y_coockdai_act,coock_pt,coock_vram,12,coockdai_ia
	dcblw	y_coock_act,coock_pt,coock_vram,11,coock_ia
	dcblw	y_ita_act,ita_pt,ita_vram,0,ita0_ia
	dcblw	y_ita_act,ita_pt,ita_vram,0,ita1_ia
	dcblw	y_ita_act,ita_pt,ita_vram,0,ita2_ia
	dcblw	y_ita_act,ita_pt,ita_vram,0,ita3_ia
	dcblw	y_fire_act,fire_pt,fire_vram,0,fire_ia
	dcblw	y_cannon_act,cannon_pt,cannon_vram,0,cannon_ia
	dcblw	y_beem_act,beem_pt,beem_vram,0,beem_ia
	dcblw	y_roll_act,roll_pt,roll_vram,0,roll_ia
*	dcblw	y_chean_act,chean_pt,chean_vram,0,chean_ia
	dcblw	y_b_fire_act,b_fire_pt,b_fire_vram,0,b_fire_ia
	dcblw	y_elevator_act,elevator_pt,elevator_vram,0,elevatoru_ia
	dcblw	y_elevator_act,elevator_pt,elevator_vram,0,elevatord_ia
	dcblw	y_itacan_act,itacan_pt,itacan_vram,0,itacan_ia
	dcblw	y_haner_act,haner_pt,haner_vram,0,haner_ia
	dcblw	y_catapalt_act,catapalt_pt,catapalt_vram,0,$08
	dcblw	y_hagare_act,hagare_pt,hagare_vram,0,hagare_ia
	dcblw	y_block_act,block_pt,block_vram,0,block_ia
*	dcblw	y_dai_act,dai_pt,dai_vram,0,dai_ia
*********************************************************************************
	dcblw	dai_act,daipat,dai_vram,3,$38		;5:
	dcblw	fixpole_act,ringpat,$26bc,0,$00		;1:
	dcblw	tuta_act,chainpat,chain_vram+4,0,$00	;1:
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit07tbl:
;zone07 hilltop
	dc.w	31
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:
	dcblw	rollc_act,colichgpat,$06bc,0,$00	;3:
	dcblw	rollc_act,colichgpat,$06bc,4,$04	;3:

	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:
	dcblw	shima_act,dai00pat,$4000,0,$01		;8:
	dcblw	shima_act,dai00pat,$4000,1,$9a		;8:
	dcblw	toge_act,togepat,$2434,0,$00		;10:
	dcblw	sisoo_act,sisoopat,$03c6,0,$00		;9:
	dcblw	door07_act,door07pat,$2426,0,$00	;16:
	dcblw	bryuka_act,bryukapat,$c000,0,$00	;12:

*	dcblw	ytama_act,ytamapat,$8416,2,$84		;6:
*	dcblw	ytama_act,ytamapat,$8416,2,$64		;6:
	dcblw	ytama_act,ytamapat,$8416,2,$44		;6:
*	dcblw	ytama_act,ytamapat,$8416,2,$40		;6:

	dcblw	sjump_act,banepat,$045c,0,$81		;3: banev
	dcblw	sjump_act,banepat,$0470,3,$90		;3: baneh
	dcblw	sjump_act,banepat,$045c,6,$a0		;3: banevr
	dcblw	sjump_act,banepat,$043c,7,$30		;3: bane45
	dcblw	sjump_act,banepat,$043c,10,$40		;3: bane45r

	dcblw	cablecar_act,cablecarpat,$43e6,0,$00	;25   ""    ""
	dcblw	bgspr_act,cablecarpat,$43e6,3,$04	;3:
	dcblw	bgspr_act,cablecarpat,$43e6,4,$05	;3:
	dcblw	bgspr_act,nemotopat,$4000,0,$07		;3:
	dcblw	bgspr_act,nemotopat,$4000,1,$08		;3:

	dcblw	stone_act,stonepat,$43b2,0,$00		;0:

	dcblw	scopec_act,scopecpat,$8680,0,$00	;15:
	dcblw	scopec_act,scopecpat,$8680,1,$01	;15:
	dcblw	scopec_act,scopecpat,$8680,2,$02	;15:

*** yama ************************************************************************
	dcblw	y_prosio_act,prosio_pt,prosio_vram,2,prosio_ia
	dcblw	y_yado_act,yado_pt,$0000,0,yado_ia
	dcblw	y_fball_act,fball_pt,$0000,0,00
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1

*	dcblw	wasp_act,wasppat,$03e6,0,$00		;25   ""    ""
*	dcblw	snail_act,snailpat,$0402,0,$00		;25   ""    ""
*	dcblw	wfish2_act,wfish2pat,$041c,0,$00	;21   ""    ""

edit08tbl:
;zone08
	ifne	0
	dc.w	11
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	bgsprp_act,frntlitpat,$e35a,3,$11	;3:
	dcblw	wfall_act,wfallpat,$e315,4,$04		;4:
	dcblw	break_act,pltfrmpat,$434a,0,$00		;5:
	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:

	dcblw	redz_act,redzpat,$0500,0,$00		;20: will change
	dcblw	bbat_act,bbatpat,$2530,0,$00		;27   ""    ""
	dcblw	stego_act,stegopat,$23b2,0,$00		;24   ""    ""
	dcblw	masin_act,masinpat,$2680,0,$00		;1

*	dcblw	bfish_act,bfishpat,$2530,0,$00		;21   ""    ""
*	dcblw	seahorse_act,horsepat,$2570,0,$00	;22   ""    ""
*	dcblw	skyhorse_act,horsepat,$2570,0,$00	;23   ""    ""
*	dcblw	stego_act,stegopat,$23c4,0,$00		;24   ""    ""
*	dcblw	wasp_act,wasppat,$032c,0,$00		;25   ""    ""
*	dcblw	gator_act,gatorpat,$2300,0,$00		;26   ""    ""
*	dcblw	oct_act,octpat,$238a,0,$00		;28   ""    ""
	endc

edit0atbl:
;zone0a
	dc.w	33
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	padjet_act,padjetpat,$632c,0,$01	;3:
	dcblw	spikring_act,spikringpat,$c30c,0,$00	;4:
	dcblw	dai_act,daipat,$62f4,2,$23		;5:
	dcblw	spring_act,springpat,$43c5,0,$02	;6:
	dcblw	spring_act,springpat,$43c5,10,$12	;7:
	dcblw	spball_act,spballpat,$6354,1,$00	;8:
	dcblw	switch_act,switchpat,$0424,2,$00	;9:
	dcblw	buranko_act,buranko0apat,$43e3,1,$88	;07:
	dcblw	cork_act,corkpat,$6332,0,$00		;07:
	dcblw	pivot_act,pivotpat,$6368,0,$80		;07:
	dcblw	pivot_act,pivotpat,$6368,1,$81		;07:
	dcblw	pivot_act,pivotpat,$6368,2,$82		;07:
	dcblw	pivot_act,pivotpat,$6368,3,$83		;07:
	dcblw	break2_act,colapspat,$639d,0,$00	;5:
	dcblw	fun_act,funpat,$6403,0,$00		;5:
	dcblw	fun_act,proppat,$6403,0,$80		;5:
	dcblw	seahorse_act,horsepat,$2500,0,$00	;22   ""    ""
	dcblw	oct_act,octpat,$2538,0,$00		;28   ""    ""

	dcblw	bgspr_act,feetpat,$4346,0,10		;3:
	dcblw	bgspr_act,feetpat,$4346,1,11		;3:
	dcblw	bgspr_act,feetpat,$4346,2,12		;3:
	dcblw	bgspr_act,feetpat,$4346,3,13		;3:
	dcblw	bgspr_act,feetpat,$4346,4,14		;3:
	dcblw	bgspr_act,feetpat,$4346,5,15		;3:
	dcblw	bgspr_act,feetpat2,$4346,0,16		;3:
	dcblw	bgspr_act,feetpat2,$4346,1,17		;3:
	dcblw	bgspr_act,feetpat2,$4346,2,18		;3:
	dcblw	bgspr_act,feetpat2,$4346,3,19		;3:
	dcblw	bgspr_act,feetpat2,$4346,4,20		;3:
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit0btbl:
;zone0b
	dc.w	24
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	buranko_act,buranko0bpat,$0000,2,$48	;3:
	dcblw	break2_act,ochidaipat,$63f4,0,$00	;4:
	dcblw	spint_act,spintpat,$26bc,0,$f5		;5:
	dcblw	movedai_act,mawarupat,$63d4,0,6*4	;6:
	dcblw	door_act,door0bpat,$4000,0,$00		;7:

	dcblw	toge_act,togepat,$2434,0,$00		;8:
	dcblw	toge_act,togepat,$242c,4,$40		;9:
	dcblw	sjump_act,banepat,$045c,0,$81		;3: banev
	dcblw	sjump_act,banepat,$0470,3,$90		;3: baneh
	dcblw	bjump_act,bjumppat,$0440,0,$01		;1:

	dcblw	scoli_act,scolipat,$8680,0,$11		;1:
	dcblw	tekyu_act,tekyupat,$2000,2,$18		;1:
	dcblw	ldai_act,ldaipat,$0000,0,$00		;1:
	dcblw	pata_act,patapat,$643c,0,$01		;1:
	dcblw	tswitch_act,tswitchpat,$640e,0,$00	;1:
	dcblw	tuta_act,tutapat,$641e,0,$00		;1:
	dcblw	sdoor_act,sdoorpat,$643c,1,$00		;7:
	dcblw	rdai_act,buranko0bpat,$0000,0,$12	;7:

*** yama ************************************************************************
	dcblw	y_hotal_act,hotal_pt,hotal_vram,0,hotal_ia
	dcblw	y_mukade_act,mukade_pt,mukade_vram,0,mukade_ia
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit0ctbl:
;zone0c
	dc.w	24
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:
	dcblw	rollc_act,colichgpat,$06bc,0,$00	;3:
	dcblw	rollc_act,colichgpat,$06bc,4,$04	;3:
	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:
	dcblw	colichg_act,colichgpat,$26bc,5,$08+$05	;6:

	dcblw	bobin_act,bobinpat,$439a,0,$00		;4:
	dcblw	bane_act,bane1pat,$0422,0,$00		;4:
	dcblw	bane_act,banebpat,$0402,0,$81		;4:
	dcblw	flipper_act,flipperpat,$43b2,0,$00	;4:
	dcblw	flipper_act,flipperpat,$43b2,4,$01	;4:

	dcblw	hasi0c_act,hasi0cpat,$437c,0,$01	;10:
	dcblw	toge0c_act,toge0cpat,$0380,0,$00	;10:
	dcblw	box0c_act,box0cpat,$436c,0,$00		;10:
	dcblw	box0c_act,box0cpat,$436c,0,$02		;10:
	dcblw	ele0c_act,ele0cpat,$4384,0,24		;10:
	dcblw	tubo0c_act,tubo0cpat,$0388,0,$01	;10:
	dcblw	bamper_act,bamperpat,$4394,0,$00	;10:
	dcblw	ita0c_act,ita0cpat,$43e6,0,$00		;10:
	dcblw	ita0c_act,ita0cpat,$43e6,1,$40		;10:
	dcblw	ita0c_act,ita0cpat,$43e6,2,$80		;10:

*** yama ************************************************************************
	dcblw	y_sandcrab_act,sandcrab_pt,sandcrab_vram,0,sandcrab_ia
*	dcblw	sandcrab_act,sandcrabpat,$0347,0,$10	;10:
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit0dtbl:
;zone0d
	dc.w	24
	dcblw	ring_act,ringpat,$26bc,0,$00		;01:
	dcblw	item_act,itempat,$0680,0,$08		;02:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	kaiten_act,kaitenpat,$e3b0,0,$70	;05:
	dcblw	dash_act,dash0dpat,$e39c,0,$00		;06:
	dcblw	mega_act,megapat,$e43c,0,$05		;06:
*	dcblw	door_act,door0dpat,$8394,0,$00		;16:
	dcblw	dai_act,daipat,$63a0,0,$06		;5:
	dcblw	door07_act,door07pat,$2394,2,$02	;11:

	dcblw	stone_act,bfutapat,$6430,0,$00		;00:
	dcblw	dai2_act,kdaipat,$6418,0,$10		;00:
	dcblw	step_act,kdaipat,$6418,0,$00		;7:
	dcblw	rdai_act,rdaipat,$e418,0,$00		;7:
	dcblw	fjump_act,fjumppat,$03e0,0,$02		;3:

	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:
	dcblw	colichg_act,colichgpat,$26bc,5,$08+$05	;6:

	dcblw	toge_act,togepat,$2434,0,$00		;10:
	dcblw	sjump_act,banepat,$045c,0,$81		;3: banev
	dcblw	sjump_act,banepat,$0470,3,$90		;3: baneh
	dcblw	sjump_act,banepat,$045c,6,$a0		;3: banevr
	dcblw	bjump_act,bjumppat,$0440,0,$01		;1:

*** yama ************************************************************************
	dcblw	y_tuboh_act,tubo_pt,tubo_vram,0,tubo_ia
	dcblw	y_tubov_act,tubo_pt,tubo_vram,3,tubo_ia
	dcblw	y_kumobody_act,kumo_pt,kumo_vram,0,kumobody_ia
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1

edit0ftbl:
;zone0f
	dc.w	29
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	save_act,savepat,$047c,0,$01		;3:

	dcblw	buranko_act,buranko0fpat,$0000,2,$88	;3:
	dcblw	shima_act,dai0fpat,$4000,0,$01		;8:
	dcblw	shima_act,dai0fpat,$4000,1,$9a		;8:
	dcblw	sikakeya_act,sikakeyapat,$0417,1,$00	;0:
*	dcblw	bgspr_act,fall0fpat,$4428,0,$39		;3:
	dcblw	ochi_act,ochipat,$2000,0,$00		;3:
	dcblw	nobi_act,nobipat,$2000,0,$00		;3:

	dcblw	leaf_act,scopecpat,$8680,0,$00		;15:
	dcblw	leaf_act,scopecpat,$8680,1,$01		;15:
	dcblw	leaf_act,scopecpat,$8680,2,$02		;15:

	dcblw	bjump_act,bjumppat,$0440,0,$01		;1:

	dcblw	sjump_act,banepat,$045c,0,$81		;3: banev
	dcblw	sjump_act,banepat,$0470,3,$90		;3: baneh
	dcblw	sjump_act,banepat,$045c,6,$a0		;3: banevr

	dcblw	colichg_act,colichgpat,$26bc,1,$08+$01	;6:
	dcblw	toge_act,togepat,$2434,0,$00		;10:
	dcblw	door07_act,door07pat,$23f8,3,$03	;16:
	dcblw	break2_act,kuzurepat,$4000,0,$00	;4:
	dcblw	dai3_act,dai3pat,$0000,0,$03		;1:
	dcblw	dai3_act,dai3pat,$0000,1,$11		;1:
	dcblw	kdai_act,buranko0fpat,$0000,1,$10	;1:
	dcblw	awa_act,awapat,$855b,14,$81		;20:

*** yama ************************************************************************
	dcblw	y_pirania_act,pirania_pt,pirania_vram,0,pirania_ia
	dcblw	y_fly_act,fly_pt,fly_vram,0,fly_ia
	dcblw	y_mole_act,mole_pt,mole_vram,0,mole_ia
	dcblw	y_mole0_act,mole_pt,mole_vram,0,mole_ia
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1


edit10tbl:
;zone10
	dc.w	13
	dcblw	ring_act,ringpat,$26bc,0,$00		;1:
	dcblw	item_act,itempat,$0680,0,$08		;2:
	dcblw	clselect_act,colichgpat,$06bc,0,$00	;3:

*** yama ************************************************************************
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,0,sorakumo1_ia
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,1,sorakumo2_ia
	dcblw	y_sorakumo_act,sorakumo_pt,sorakumo_vram,2,sorakumo3_ia
	dcblw	y_propera_act,propera_pt,propera_vram,0,propera_ia
	dcblw	y_fan_act,fan_pt,fan_vram,0,fan0_ia
	dcblw	y_fan_act,fan_pt,fan_vram,0,fan1_ia
	dcblw	y_gamera_act,gamera_pt,gamera_vram,0,gamera_ia
	dcblw	y_valkrie_act,valkrie_pt,valkrie_vram,0,valkrie_ia
	dcblw	y_cup_act,cup_pt,cup_vram,0,cup_ia
*********************************************************************************
	dcblw	masin_act,masinpat,$2680,0,$00		;1



;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

