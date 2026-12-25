;	addsym
;	objfile	"data.exe"

;	org	$50000

	nolist
	include	"\sonic2\macro.lib"
	list

	section	code

	xdef	playcg,foxcg
playcg:
	incbin	"playcg.bin"
foxcg:
	incbin	"foxcg.bin"
	include	"playpat.asm"
	include	"playwrt.asm"
	include	"plysprcg.asm"
	include	"foxpat.asm"
	include	"foxwrt.asm"

	include	"sega.asm"
	include	"titlecg.asm"

	include	"etccg.asm"
	include	"mojicg.asm"
	include	"friendcg.asm"

*	include	"spr00cg.asm"
*	include	"spr04cg.asm"
	include	"spr06cg.asm"
*	include	"spr08cg.asm"
	include	"spr0acg.asm"
*	include	"spr0bcg.asm"
	include	"spr0ccg.asm"
	include	"spr0dcg.asm"
	include	"spr0fcg.asm"

	include	"billenemiescg.asm"
	include	"billbosses.asm"

*** yama ************************************************************************
	xdef	fly_cg
	include	"y_fly.cg"

	xdef	mole_cg
	include	"y_mole.cg"

	xdef	pirania_cg
	include	"y_pirania.cg"

	xdef	prosio_cg
	include	"y_prosio.cg"

	xdef	yado_cg
	include	"y_yado.cg"

	xdef	cup_cg
	include	"y_cup.cg"

	xdef	gamera_cg
	include	"y_gamera.cg"

	xdef	saru_cg
	include	"y_saru.cg"

	xdef	mukade_cg
	include	"y_mukade.cg"

	xdef	hotal_cg
	include	"y_hotal.cg"

	xdef	kamakiri_cg
	include	"y_kamakiri.cg"

	xdef	kani_cg
	include	"y_kani.cg"

	xdef	hitode_cg
	include	"y_hitode.cg"

	xdef	tubo_cg
	include	"y_tubo.cg"

	xdef	kumo_cg
	include	"y_kumo.cg"

	xdef	coock_cg
	include	"y_coock.cg"

	xdef	valkrie_cg
	include	"y_valkrie.cg"

	xdef	msonic_cg
	include	"y_msonic.cg"

	xdef	airplan_cg
	include	"y_airplan.cg"

	xdef	cannon_cg
	include	"y_cannon.cg"

	xdef	chean_cg
	include	"y_chean.cg"

	xdef	itacan_cg
	include	"y_itacan.cg"

	xdef	roll_cg
	include	"y_roll.cg"

	xdef	dai_cg
	include	"y_dai.cg"

	xdef	fire_cg
	include	"y_fire.cg"

	xdef	sorakumo_cg
	include	"y_sorakumo.cg"

	xdef	beem_cg
	include	"y_beem.cg"

	xdef	catapalt_cg
	include	"y_catapalt.cg"

	xdef	elevator_cg
	include	"y_elevator.cg"

	xdef	haner_cg
	include	"y_haner.cg"

	xdef	propera_cg
	include	"y_propera.cg"

	xdef	fan_cg
	include	"y_fan.cg"

	xdef	ita_cg
	include	"y_ita.cg"

	xdef	b_fire_cg
	include	"y_b_fire.cg"

	xdef	boss10_cg
	include	"y_boss10.cg"

	xdef	egghead_cg
	include	"y_egghead.cg"

	xdef	eggrun_cg
	include	"y_eggrun.cg"

	xdef	eggstnd_cg
	include	"y_eggstnd.cg"

	xdef	eggwdow_cg
	include	"y_eggwdow.cg"

	xdef	lastboss_cg
	include	"y_lastboss.cg"

	xdef	sandcrab_cg
	include	"y_sandcrab.cg"

	xdef	buster_cg
	include	"y_buster.cg"

	include	"endcg.asm"

*********************************************************************************

c	set	$0000
	include	"zone00blk.asm"
	include	"zone00map.asm"
*c	set	$0000
*	include	"zone02blk.asm"
*	include	"zone02map.asm"
c	set	$0000
	include	"zone04blk.asm"
	include	"zone04map.asm"
*c	set	$0000
*	include	"zone08blk.asm"
*	include	"zone08map.asm"
	xdef	zone08blk,zone08cg,zone08pccg
zone08blk:
zone08cg:
zone08pccg:
	xdef	zone08map
zone08map:

c	set	$0000
	include	"zone0ablk.asm"
	include	"zone0amap.asm"
c	set	$0000
	include	"zone0bblk.asm"
	include	"zone0bmap.asm"
c	set	$0000
	include	"zone0cblk.asm"
	include	"zone0cmap.asm"
c	set	$0000
	include	"zone0dblk.asm"
	include	"zone0dmap.asm"
c	set	$0000
	include	"zone0fblk.asm"
	include	"zone0fmap.asm"
c	set	$0000
d	set	$0307
	include	"zone10blk.asm"
	include	"zone10map.asm"

	include	"bonus.lib"

	end
