;=============================
;	データテーブル
;=============================
area_sw		equ	1		;debug=0	master=1		
end_sw		equ	0		;nomal=0	ending=1
select_sw	equ	1
_bgm_continue:	set	$09
_bgm_endless:	set	$11
_bgm_vs:	set	$12
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\drive.inc
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	include	.\INC\graph.inc
	include	.\INC\fix1_sym.inc
;	include	.\INC\fix1_sym.inc
	include	.\INC\chara.inc
	include	.\INC\utymd.inc
	
	public	stage
	public	tbl_drive,	switch,		drvcmf,	set_flame

	extern	opendemo_init,set_field_mapa,robokichi_init,set_t_face
	extern	set_field_mapb0,set_field_mapb1,set_field_mapb2
	extern	clearscreen,set_amap_kikai,set_bmap_kabe,set_bmap_yuka
	extern	set_menu_mapa,set_menu_mapb0,set_menu_mapb1,set_menu_mapb2
	extern	set_menu_mapb3,set_menu_mapb4,put_waku_init
	extern	set_menu_mapa2,put_mode_init,put_mode2_init
	extern	set_over_mapa,set_over_mapb,set_robotonic2
	extern	set_lank_mapb,croud_init,robokichi_init2
	extern	set_machin,cgstar,set_field_chr,robokichi_kemuri_init
	extern	set_amap_kikai2,set_bmap_kabe2,set_bmap_yuka2
	extern	stardust_init,robokichi_kemu2_init


	extern	set_ramcrc,	romtest,	set_sum_error
	extern	tbl_palette,	sdtest_init,	set_sdtest
	extern	set_battle_credit,set_password
	extern	put_monster_name,end_ascii_init
	extern	put_battle_star
	extern	wait_key
	extern	sega_init
	extern	cast_init
	extern	ending_init,	staff_init
	extern	wait_credit,	wait_credit0,	demofont_init
	extern	act_init
	extern	title_init,	menu_init,	game_init
	extern	face_init
	extern	puyo_init,	scroll_init
	extern	field_init,	field_init0
	extern	aruru_init,	monster_init
	extern	next_stage
	extern	gameover_init,	set_gameover
	extern	set_switch,	set_switch0
	extern	put_monster_init
	;extern	set_monster_menu
	extern	set_color_sequence
	extern	explain_init,	set_color_sequence0
	extern	option_init,	set_option
	
	if	select_sw
	extern	password_init
	endif
	
	extern	put_lanking_init
	extern	opening_init
	extern	clr_scrA,	clr_scrB,	clr_window
	extern	clr_ALL,	staff_kar

	extern	areacheck,set_notice	
;------------------------------------------
;	シーケンスデータのテーブル
;------------------------------------------
tbl_drive:
;------------------------------------------------ put "SEGA" ;

	if	area_sw
;------------------------------------------------ put "SEGA" ;
	call_routine	areacheck	;エリアコードチェック
	jz_to		drive_go
	set_screen	1
	call_routine	shadow_off
	load_cmm	bgascii,$2000*5	;ascii font 8x8 dot
	do_vdpcom	0
	section_end
	call_routine	set_notice	;test.asm 禁止メッセージ
	section_end
	set_palette	0,1
	drive_end			;リセットボタンが押されるまで待つ.

	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	act_init
;-----------------------------------------------------------
	endif

drive_go:		
	call_routine	palcls
	call_routine	set_switch
	jmp_to		tbl_drive0

	call_routine	romtest
	jz_to		tbl_drive0
	
	set_screen	1
	load_data	bg04,		$2000*0	; flame
	load_data	bg15,		$2000*5	; font
	call_routine	set_sum_error	;@@@
	section_end
	
	set_palette	0,12			; font (white)
	set_palette	1,28			; font (red)
	set_palette	2,21			; flame
	drive_end
	
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	section_end
	
tbl_drive0:
	call_routine	palcls
	call_routine	clearscreen
	set_screen	1
	load_cmm	bgsega,	$2000*1	; segalogo
	section_end

	set_palette	0,86
	call_routine	sega_init
;	call_routine	wait_credit
	drive_end
	
	set_palette	0,0
	call_routine	act_init
	section_end
	
	memory_write	zoomreq,	0
	memory_write	line_v+0,	0
	section_end
	
;------------------------------------------------ title ;
lp_title:
;--------------------------------------
	if	end_sw
	jmp_to		ending
	endif
;--------------------------------------

	set_screen	0
	load_cmm	bgtitle,	$2000*0	; title
	load_cmm	bgascii,	$2000*5	; use ascii
	section_end

	call_routine	clr_scrA
	call_routine	clr_scrB
	section_end
	call_routine	set_t_face
	section_end
	call_routine	set_machin
	section_end
	
	call_routine	title_init
	fade_in		0,79,0			; title color
	fade_in		1,80,0
	fade_in		2,81,0
	fade_in		3,88,0
	drive_end
	
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	section_end
	
	memory_write	zoomreq,	0
	memory_write	line_v+0,	0
	section_end
	
	call_routine	clear_scroll
	wait_int	6
;	sound_clear
	
	on_goto		2
	dc.l		menu,open_demo
	
;------------------------------------------------オープニングデモ
open_demo:
	set_screen	1
	call_routine	shadow_off
;	bgm_request	bgm_opendemo
	load_data	bg10,		$2000*1	; aruru
	load_cmm	fix2_chr_all,$0200*$20
	load_cmm	bgopnchr,$090*$20

	call_routine	clearscreen
	section_end
	call_routine	set_amap_kikai
	section_end
	call_routine	set_bmap_kabe
	section_end
	call_routine	set_bmap_yuka
	section_end
	call_routine	opendemo_init
;	section_end
	fade_in		00,52,00
	fade_in		01,53,00
	fade_in		02,55,00
	fade_in		03,54,00

	drive_end
	
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	sound_out
	section_end
	
	on_goto		4
	dc.l		lp_title,explain,demo,open_demo


;------------------------------------------------ menu ;
menu:

	set_screen	0
	bgm_request	bgm_lanking
;	load_cmm	fix1_chr_all,	$100*$20	; scroll_b chr.	
;	section_end
	load_cmm	fix5_chr_all,	$190*$20	; menu board chr.
	section_end
	call_routine	set_menu_mapa
	section_end
	call_routine	set_menu_mapa2
	section_end
	call_routine	set_menu_mapb0
	call_routine	put_mode_init
	section_end
	call_routine	set_menu_mapb1
	call_routine	put_mode2_init
	section_end
	call_routine	set_menu_mapb2
	section_end
	call_routine	set_menu_mapb3
	section_end
	call_routine	set_menu_mapb4
;	call_routine	menu_init
	section_end




	set_palette	0,56			; menu off
	set_palette	1,51			; scroll B
	set_palette	2,59			; menu on
	set_palette	3,57			; sprite
	section_end
	call_routine	menu_init
	drive_end
	on_goto		5
	dc.l		menu_end,menu_end,menu_end,menu_end,password

;------------------------------------------------- password
password:
	sound_out
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	call_routine	act_init
	do_vdpcom	20
	section_end
	set_screen	0
	call_routine	clear_scroll
	load_data	bg01,		$2000*1	; puyo
	load_cmm	bgpass,		$2000*4	; password chr
	section_end

	bgm_request	$0e
	call_routine	set_password
	section_end

	call_routine	password_init
	fade_in		0,1,0
	fade_in		1,2,0
	fade_in		2,84,0
	fade_in		3,83,0
	wait_fade
	drive_end
	
menu_end:
	sound_out
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	call_routine	act_init
	section_end
;	sound_clear
	;call_routine	set_flame_color
	
	on_goto		6
	dc.l		scenario,battle,endless,option,scenario,menu
	
;------------------------------------------------ option ;
option:
	set_screen	1
	bgm_request	bgm_lanking
	load_data	bg04,		$2000*0	; flame
	load_data	bg15,		$2000*5	; font
	load_cmm	bgascii,	$200*32	; use ascii
	section_end
	
	call_routine	set_option
	section_end
	set_palette	0,21			; flame
	set_palette	1,27
	set_palette	2,28
	set_palette	3,29
	section_end
	
	call_routine	option_init
	drive_end
	
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	call_routine	act_init
	sound_clear
	section_end
	jnz_to		sdtest
	jmp_to		lp_title
	
;------------------------------------------------ sound test mode ;
sdtest:
	set_screen	1
	load_data	bg04,		$2000*0	; flame
	load_data	bg15,		$2000*5	; font
	call_routine	set_sdtest
	section_end
	
	set_palette	0,4			; charactor
	set_palette	1,12			; font (white)
	set_palette	2,21			; flame
	set_palette	3,29			; font (green)
	call_routine	sdtest_init
	drive_end
	
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	section_end
	sound_clear
	call_routine	act_init
	jmp_to		option
	
;------------------------------------------------ scenario mode ;
scenario:
	call_routine	chk_robostage
	on_goto		2
	dc.l		lineup,field

lineup:
	set_screen	0
	do_vdpcom	0
	memory_write	skip_flg,	-1	; skip 禁止
	load_data	bg0c,		$2000*4	; lanking
	load_cmm	bgiwa,		$2000*4	; iwa
	do_vdpcom	30
	section_end
	
	call_routine	put_monster_init
	section_end
	
	call_routine	put_waku_init
	section_end
	memory_write	skip_flg,	0	; skip 許可
	drive_end
	
	call_routine	act_init
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_int	16
	wait_fade
	do_vdpcom	0
	section_end
	call_routine	set_switch0
	jz_to		field			; normal stage

	set_screen	1
	call_routine	clear_scroll		; position init
	wait_int	60
	section_end
	call_routine	set_flame
	fade_in		2,3,0
	wait_fade
	section_end

	jmp_to		game
	
;------------------------------------------------ field ;
field:
	set_screen	1
	call_routine	shadow_off
	load_data2	bg10,		$2000*3	; aruru
	memory_write	skip_flg,	-1	; skip 禁止
	section_end
	
	memory_write	line_v+0,	-8*28
	memory_write	line_v+2,	-8*20
	
	call_routine	monster_init
	call_routine	scroll_init
	call_routine	field_init		; demcmf <- 1 : 背景#2

	call_routine	set_field_bgm
	section_end

	call_routine	set_field_chr	
	section_end

	call_routine	set_field_mapa
	section_end
	call_routine	set_field_mapb0
	section_end
	call_routine	set_field_mapb1
	section_end
	call_routine	set_field_mapb2
	section_end	
	call_routine	field_init0
	call_routine	robokichi_init

	section_end

	fade_in2	0,50,52,0
	fade_in2	1,51,53,0
	fade_in2	2,03,55,0
	fade_in2	3,00,54,0

;	call_routine	set_flame_color
	memory_write	skip_flg,	0	; skip 許可
	drive_end
	
	call_routine	set_switch0
	jz_to		nt00			; normal

	sound_out				; robotonic stage
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	wait_int	16
	jmp_to		lineup
nt00:
	wait_fade
	section_end

	call_routine	set_flame
	sound_out
	call_routine	set_scroll_color
	section_end
	
	memory_write	scrollflg,	0
	drive_end
game:
	call_routine	shadow_on

;------------------------------------------------ game ;
	call_routine	act_init
	load_data	bg01,		$2000*1	; puyo
	load_data	bg00,		$2000*5	; font
	
	sound_clear
	wait_fade
	
	set_palette	0,1
	set_palette	1,2
	set_palette	3,4
	call_routine	set_flame_color
	memory_write	keywait,	8*$100+2
	call_routine	set_color_sequence
	section_end
	call_routine	game_init
	section_end
	call_routine	face_init
	call_routine	put_monster_name
	drive_end
	
	memory_write	keywait,	16*$100+3
	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	sound_clear
	
	jnz_to		gameover
	
	call_routine	next_stage
	on_goto		3
	dc.l		scenario,	ending,	ending_satan
	
;------------------------------------------------ 中間デモ
halfdemo:
	
;------------------------------------------------ game over ;
gameover:
	set_screen	1
	call_routine	shadow_off
	memory_write	line_v+0,	0
	memory_write	line_v+2,	0

	load_cmm	fix4_chr_font,	$200*$20
	section_end
	load_cmm	fix4_chr_fix,	$2a0*$20
	do_vdpcom	19
	section_end
	call_routine	set_over_mapa
	section_end
	call_routine	set_over_mapb
	section_end
	bgm_request	_bgm_continue
	do_vdpcom	18		; put gameover
	section_end
	
	fade_in		0,10,0
	fade_in		1,11,0
	fade_in		2,54,0
	fade_in		3,58,0
	call_routine	gameover_init
	drive_end
	
;	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	sound_clear
	call_routine	palcls
	call_routine	clear_scroll
	call_routine	act_init
	;call_routine	shadow_on
	jz_to		scenario			; continue
	
	memory_write	lanknum,	0*$100+$00
	jmp_to		name_entry

;------------------------------------------------ ending (satan) ;
ending_satan:
;------------------------------------------------ ending ;
ending:
	memory_write	sdtest_flg,	$ffff
	call_routine	set_ramcrc

	set_screen	1
	call_routine	shadow_off
;	bgm_request	bgm_ending
	load_cmm	fix3_chr_fix,$0200*$20
	load_cmm	bgend2,$0400*$20
	call_routine	clearscreen
	section_end
	call_routine	set_amap_kikai2
	section_end
	call_routine	set_bmap_kabe2
	section_end
	call_routine	set_bmap_yuka2
	section_end

	call_routine	ending_init
	call_routine	wait_key
	fade_in		00,52,00
	fade_in		01,53,00
	fade_in		02,85,00
	fade_in		03,54,00

	drive_end
	
	jz_to		nt5
	
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	sound_clear
	section_end
	jmp_to		cast

nt5:
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	call_routine	palcls
	call_routine	act_init
	call_routine	clearscreen
	sound_clear
	wait_int	64*1
;------------------------------------------------ cast ;
cast:
;	wait_int	64*2
	set_screen	1
	call_routine	shadow_off
	memory_write	line_v+0,	-8*28
	memory_write	line_v+2,	-8*20
	bgm_request	bgm_cast
	call_routine	end_ascii_init
	section_end
;;
	memory_write	field_cnt,0		; set yama no e
	call_routine	set_field_chr	
	section_end
	call_routine	set_field_mapa
	section_end
	call_routine	set_field_mapb0
	section_end
	call_routine	set_field_mapb1
	section_end
	call_routine	set_field_mapb2
	section_end	
	load_cmm	fix3_spr_chr,($100+489)*$20		;
	section_end
	load_cmm	fix7_spr_pom,$080*$20
	section_end
	call_routine	robokichi_init2
	call_routine	robokichi_kemu2_init
	call_routine	croud_init
	section_end
	load_cmm	bgwaku,	$10*$20	; use waku
	section_end
	set_palette	0,50
	set_palette	1,51
;;
	memory_write	stage,	$403
lp_cast:
	call_routine	cast_init
	call_routine	wait_key
	drive_end
	
	section_end
	on_goto		3
	dc.l		nt01,	lp_cast,	?nt0
?nt0:
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	call_routine	act_init
	sound_clear
	section_end
	jmp_to		staff_2
nt01:
	sound_out
	fade_out	0,6
	fade_out	1,6
	fade_out	2,6
	fade_out	3,6
	wait_int	(6+1)*16
	wait_fade
	call_routine	act_init
	wait_int	30*1
	sound_clear
	
;------------------------------------------------ staff roll ;
staff_2:
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
;;	call_routine	staff_kar
	section_end
staff:
	set_screen	1
	call_routine	shadow_off
	bgm_request	bgm_staff
;	load_data	bg0d,		$2000*0	; ending
;	load_data	bg15,		$2000*5	; font
;	do_vdpcom	10
	memory_write	line_v+0,	-8*28
	memory_write	line_v+2,	-8*20
	load_cmm	bgascii,	$2000*5	; font 8x8dot	
	section_end
	load_cmm	fix7_chr_fix,0
	section_end

	memory_write	field_cnt,0		; set yama no e
	call_routine	set_field_chr	
	section_end
	call_routine	set_field_mapa
	section_end
	call_routine	set_field_mapb0
	section_end
	call_routine	set_field_mapb1
	section_end
	call_routine	set_field_mapb2
	section_end	
	load_cmm	fix3_spr_chr,($100+489)*$20		;
	section_end
	load_cmm	fix7_spr_kemu,$4e0*$20
	section_end
	call_routine	robokichi_init2
	call_routine	robokichi_kemuri_init
	call_routine	stardust_init
	call_routine	croud_init
	section_end


	fade_in		0,50,0
	fade_in		1,51,0
	fade_in		3,87,0
	wait_fade
	call_routine	staff_init
	call_routine	wait_key
	drive_end
	jz_to		?nt2
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	call_routine	act_init
	section_end
	
	sound_clear
	memory_write	lanknum,	0*$100+$00
	jmp_to		name_entry
?nt2:
	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_int	16
	wait_fade
	call_routine	act_init
	sound_clear

;	jmp_to	staff	
nt_staff:
	memory_write	lanknum,	0*$100+$00
;------------------------------------------------ name entry ;
name_entry:
	set_screen	0
	call_routine	shadow_on
	bgm_request	bgm_lanking
	call_routine	clr_scrA
	call_routine	clr_scrB
	section_end

;-----
	load_data	bg42,		$2000*0	; lanking font
	load_data	bg01,		$2000*1	; puyo
	load_data	bg0c,		$2000*3	; lanking
	load_data	bg00,		$2000*5	; font
	section_end	

	load_cmm	fix6_chr_fix,	$0280*$20
	section_end	
;-----

	call_routine	set_lank_mapb
	do_vdpcom	8
	section_end


	
	call_routine	put_lanking_init
	fade_in		0,01,0			; block palette
	fade_in		1,02,0			; number font
	fade_in		2,03,0			; green puyo and font
	fade_in		3,18,0
	drive_end
	
	;call_routine	act_init
	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_int	16
	wait_fade
	call_routine	act_init
	sound_clear
	jmp_to		tbl_drive0
	
;------------------------------------------------ battle mode ;
battle:
	memory_write	stage,		3*$100+3
	memory_write	battle_cnt,	$0000
	call_routine	set_battle_credit
	set_screen	1
	load_data	bg00,		$2000*5	; font
	call_routine	set_flame
	load_cmm	cgstar,		$ef*$20	; star
	section_end
	
	bgm_request	_bgm_vs
	set_palette	0,1			; 後で
	set_palette	1,2
	set_palette	2,3
	memory_write	keywait,	8*$100+2
	
lp_battle:
	set_palette	0,1
	set_palette	3,70
	load_data	bg01,		$2000*1	; puyo
	call_routine	put_battle_star
	call_routine	set_color_sequence
	call_routine	game_init
	load_cmm	bglevel,	$480*$20	; face
	load_cmm	bglevel2,	$440*$20	; face
	drive_end
	
	jnz_to		?nt3
	call_routine	act_init
	do_vdpcom	4			; put flame
	section_end
	jmp_to		lp_battle
?nt3:
	memory_write	keywait,	16*$100+3
	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_fade
	
	call_routine	act_init
	sound_clear
	memory_write	lanknum,	0*$100+$ff	; only vs.cpu
	jmp_to		name_entry
	
;------------------------------------------------ endless mode ;
endless:
	memory_write	stage,		3*$100+3

	set_screen	1
	load_data	bg02,		$2000*0	; flame
	load_data	bg01,		$2000*1	; puyo
	load_data	bg00,		$2000*5	; font
	do_vdpcom	22			; put flame
	load_cmm	bglevel,	$480*$20	; face
	section_end
	
	bgm_request	_bgm_endless
	
	fade_in		0,1,0
	fade_in		1,2,0
	fade_in		2,3,0
	fade_in		3,70,0
	
	memory_write	keywait,	8*$100+2
	call_routine	game_init
	drive_end
	
	memory_write	keywait,	16*$100+3
	sound_out
	fade_out	0,0
	fade_out	1,0
	fade_out	2,0
	fade_out	3,0
	wait_int	16
	wait_fade
	
	call_routine	act_init
	sound_clear
	memory_write	lanknum,	1*$100+$00
	jmp_to		name_entry
	
;------------------------------------------------ demonstration ;
demo:
	memory_write	gamemode,	4*$100
	set_screen	1
	load_data	bg02,		$2000*0	; flame
	do_vdpcom	3			; put flame
	section_end
	load_data	bg01,		$2000*1	; puyo
	load_data	bg00,		$2000*5	; font
;	bgm_request	bgm_demoplay
	set_palette	0,1
	set_palette	1,2
	set_palette	2,3
	set_palette	3,4
	call_routine	demofont_init
	call_routine	set_color_sequence
	call_routine	game_init
	section_end
	call_routine	face_init
	section_end
	call_routine	put_monster_name
	call_routine	wait_credit0
	drive_end
	
	call_routine	act_init
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	sound_clear
	section_end
	
	jnz_to		lp_title
	jmp_to		lank
	
;------------------------------------------------ ルール説明デモ
explain:
	memory_write	gamemode,	4*$100
	memory_write	stage,		3*$100+3
	
	set_screen	1
	load_data	bg01,		$2000*1	; puyo
	load_data	bg02,		$2000*0	; flame
	load_data	bg14,		$330*32	; font
	load_cmm	bgascii,	$330*32	; use ascii
	load_data	bg00,		$2000*5	; font
	do_vdpcom	3			; put flame
	do_vdpcom	42			; explain
	section_end
	
;	bgm_request	bgm_lanking
	call_routine	demofont_init
	call_routine	set_color_sequence0
	call_routine	explain_init
	section_end
	
	set_palette	0,1
	set_palette	1,2
	set_palette	2,3
	set_palette	3,30
	call_routine	wait_credit
	drive_end
	
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	section_end
	call_routine	act_init
	sound_clear
	
	jnz_to		lp_title
	jmp_to		lank
	
;------------------------------------------------ put lanking ;
lank:
	set_screen	0
	call_routine	shadow_on
;	bgm_request	bgm_lanking
	load_data	bg42,		$0000*$20	; lanking font
	load_data	bg01,		$0100*$20	; puyo
	load_data	bg0c,		$0300*$20	; lanking
	load_data	bg00,		$0500*$20	; font
	do_vdpcom	8
	load_cmm	fix6_chr_fix,	$0280*$20
	section_end

	call_routine	set_lank_mapb
	section_end

	
	call_routine	wait_credit
	memory_write	lanknum,	0*$100+$ff	; only vs.cpu
	call_routine	demofont_init
	call_routine	put_lanking_init
	set_palette	0,1			; block palette
	set_palette	1,2			; number font
	set_palette	2,3			; green puyo and font
	set_palette	3,18			; fix6 
	drive_end
	
	call_routine	act_init
	sound_out
	set_palette	0,0
	set_palette	1,0
	set_palette	2,0
	set_palette	3,0
	section_end
	call_routine	act_init
	sound_clear
	jnz_to		lp_title
	jmp_to		tbl_drive0
	
;------------------------------------------------ opening demo ;
opening:
	
;----------------------------------------
;	地上デモのＢＧＭリクエスト
;----------------------------------------
set_field_bgm:
	clr.w	d1
	move.b	stage,d1
	move.b	tbl_field_bgm(pc,d1.w),d0
	jmp	bgmout
	
	
tbl_field_bgm:
;	     １  ２  ３  ４  ５  ６  ７  ８  ９  Ａ  Ｂ  Ｃ  Ｄ  Ｅ  Ｆ
 dc.b 0,0,0,$17,$17,$17,$17,$18,$18,$18,$18,$16,$16,$16,$16,$03,$00,$00


;-----------------------------------------------
;	シナリオモードのＢＧＭリクエスト
;-----------------------------------------------
	public	set_game_bgm
set_game_bgm:
	clr.w	d1
	move.b	stage,d1
	move.b	tbl_set_bgm(pc,d1.w),d0
	cmp.b	bgmbuf,d0
	bne	?nt
	rts
?nt:
	move.b	d0,bgmbuf
;	jsr	clrsd
	jmp	bgmout
	
tbl_set_bgm:
;	     １  ２  ３  ４  ５  ６  ７  ８  ９  Ａ  Ｂ  Ｃ  Ｄ  Ｅ  Ｆ
 dc.b 0,0,0,$05,$05,$05,$05,$13,$13,$13,$13,$07,$07,$07,$07,$06,$00,$00

;-----------------------------------------------
;	シナリオモードのＢＧＭリクエスト
;-----------------------------------------------
_s0:	set	$19
;_s0:	set	$0c
_s1:	set	$08
	public	set_stgclr_bgm
set_stgclr_bgm:
	clr.w	d1
	move.b	stage,d1
	move.b	tbl_stg_bgm(pc,d1.w),d0
	cmp.b	bgmbuf,d0
	bne	?nt
	rts
?nt:
	move.b	d0,bgmbuf
;	jsr	clrsd
	jmp	bgmout
	
tbl_stg_bgm:
;	     １  ２  ３  ４  ５  ６  ７  ８  ９  Ａ  Ｂ  Ｃ  Ｄ  Ｅ  Ｆ
 dc.b 0,0,0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s0,_s1,000,000

	
;--------------------------------
;	ゲーム画面の設定
;--------------------------------
set_flame:
	lea	bg02,a0
	move.w	#$2000*0,d0
	jsr	vopen
	move.w	#3,d0
	jmp	vdpcom
;--------------------------------------
;	ゲーム画面のパレット設定
;--------------------------------------
set_flame_color:
	move.w	#2,d0
	lea	tbl_palette,a2
	adda.l	#32*3,a2
	jmp	restore
	
;----------------------------------------
;	スクロール中のパレット設定
;----------------------------------------
set_scroll_color:
	cmpi.b	#2+1,stage
	bcc	?nt6
	bsr	palcls
?nt6:
	rts
	
;-------------------------------------------------------------------- ;
;-----------------------------------------------
;	シナリオモードのロボステージチェック
;-----------------------------------------------
	.global	chk_robostage
chk_robostage:
	moveq	#0,d0
	cmpi.b	#15,stage		; robostage ?
	bne.s	?normal
	moveq	#1,d0
?normal:
	move.b	d0,drvcmf
	move.b	stage,d0
	lea	tbl_monster_sequence,a1
	move.b	(a1,d0.w),monster	; set monster number
	rts

;-------------------------------------------
;	敵キャラクタシーケンステーブル
;-------------------------------------------
tbl_monster_sequence:
	dc.b	0		; スケルトン
	dc.b	4		; ナスグレイブ
	dc.b	13		; マミー
	dc.b	3		; ドラコケンタウロス
	dc.b	1		; すけとうだら
	dc.b	14		; スキヤポテス
	
	dc.b	7		; ハーピー
	dc.b	6		; さそりまん
	dc.b	15		; パノッティ
	dc.b	2		; ゾンビ
	dc.b	5		; ウイッチ
	
	dc.b	8		; ぞう大魔王
	dc.b	9		; シェゾ
	dc.b	10		; ミノタウロス
	dc.b	11		; ルルー
	dc.b	12		; サタン
	
