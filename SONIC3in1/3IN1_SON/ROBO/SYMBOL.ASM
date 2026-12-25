;=============================
;	シンボル定義
;=============================
	
final_stage	equ	15
	
;----------------------------------
;	キャラクターワーク
;----------------------------------
chr_number	equ	64
chr_size	equ	64
	
_adr	defl	0
	
	ws	2,	actid
	ws	4,	actadr
	
	ws	2,	chrstatus	; chrmoveの属性
	
	ws	1,	chrnum
	ws	1,	typenum
	
	ws	2,	px_h
	ws	2,	px_l
	ws	2,	py_h
	ws	2,	py_l
	ws	2,	dx_h
	ws	2,	dx_l
	ws	2,	dy_h
	ws	2,	dy_l
	ws	2,	sdx
	ws	2,	sdy
	ws	2,	scx
	ws	2,	scy
	
	ws	2,	change_timer	; 上位 8bit を使用
	ws	2,	count_act
	ws	2,	count_0
	ws	2,	count_1
	ws	2,	count_2
	ws	2,	count_3
	
	ws	4,	table_sv	; super viser(親ACT) table address
	ws	4,	table_pc	; patturn change table address
	
	ws	2,	angle		; 下位 8bit を使用
	ws	2,	dist
	
;------------------------------------------------ act of "fade" ;
fadeadr		equ	px_h		; address of sourse palette address
fbufadr		equ	py_h		; address of fade buffer
fadenum		equ	dx_h		; fade act number
fbanknum	equ	chrnum		; fade bank number
	
;------------------------------------------------ act of 'game' ;
player		equ	count_2+0
level_l		equ	chrnum
level_h		equ	count_2+1
rensacnt	equ	typenum		; 連鎖counter
score		equ	px_h		; 現在の得点 (long word)
scorecnt	equ	py_h		; 透明ぷよ用得点 (long word)
point		equ	dx_h		; 獲得した基本得点 (word)
tomeireq	equ	dx_l		; 透明ぷよふらせろフラグ
puyonum		equ	dy_h		; 消したぷよ数 (word)
puyocnt		equ	dy_l		; level up用の消したぷよ数 (word)
fallspeed	equ	sdx		; ぷよの落下速度
levelcnt	equ	sdy		; level up counter (word)
rate		equ	scx		; bonus point (word)
target_loc	equ	scy+0		; 目標座標 (block_x)
target_angle	equ	scy+1		; 目標角度
	
operate_cnt	equ	count_0+0	; 操作時間counter
operate_mode	equ	count_0+1	; 操作mode
think_time	equ	count_3+0	; 考える時間
operate_time	equ	count_3+1	; 操作する時間
	
;------------------------------------------------ act of "puyo" ;
block_x		equ	sdx		; 落下ぷよのblock座標x
block_y		equ	sdy		; 落下ぷよのblock座標y
ofset_x		equ	scx		; 落下ぷよのblock座標からのoffsetx
ofset_y		equ	scy		; 落下ぷよのblock座標からのoffsety
optloc		equ	count_2+1	; オプションぷよの位置(上下左右)
table_opt	equ	angle		; オプションぷよのACT work address
landcnt		equ	count_0		; 着地回数
landtime	equ	count_1		; 着地猶予時間
		
;------------------------------------------------ act of "next" ;
nextclr0	equ	count_0		; next color#0
nextclr1	equ	count_1		; next color#1
nextclr2	equ	count_2		; next color#2
nextcnt		equ	scx		; 
nextptr		equ	scy		; karbncle,巨大ぷよを降らせる値
;nextptr	equ	scy		; cinario でのcolor tbl point
nextflg		equ	chrstatus+1	; karbncle or 巨大ぷよ
		
;------------------------------------------------ act of "print" ;
prn_x		equ	px_h		; print location_x(word)
prn_y		equ	px_l		; print location_y(word)
width_x		equ	py_h		; print size_x(word)
width_y		equ	py_l		; print size_y(word)
prnadr		equ	table_pc	; message data address pointer
prnbase		equ	dx_h		; patturn name address(scroll_b)
window_status	equ	dx_l		; 0 : aruru's window / 2 : monster's
		
;------------------------------
;	ユーザーワーク
;------------------------------
work_normal	equ	$ff0000		; user work(普通)

maincg_buf:	equ	$ff3000		; $1000 書換用Ｃ／Ｇバッファｒａｍ 
box_adr		equ	$ff4000		; box write status data & flg
; ｂｉｔｄｅｖ　ｗｏｒｋ
bitdevwk	equ	$ff4100		; $200
; ＤＭＡバッファ
dma_buf		equ	$ff4300		; $200 DMA buffer

work_free	equ	$ff5000		; free area($7000)
work_sound	equ	$ffb000		; sound driver work
work_rotate	equ	$ffc000		; rotate work ($2000)
work_screen	equ	work_rotate
work_edit	equ	work_rotate+$1000
work_lopen	equ	work_rotate	; layout data open buffer
actwk		equ	$ffe000		; act work (64*64=$1000)
stack		equ	$fffc00		; stak
work_protect	equ	$fffc00		; user work
work_protect0	equ	$fffe00		; user work (backup)
	
;------------------------------------------------ resetすると消える work ;
_adr	defl	work_normal
	ws	256+4,	openbuf		; vopen
	
	ws	1,	dipsw_rank0	; continue すると下がるrank#0
	ws	1,	menupos		; mode選択cursorposition(0 or 3)
	ws	2*4,	crcbuf		; CRC output
	ws	2,	select_buf0	; level選択保存(player#0)
	ws	2,	select_buf1	; level選択保存(player#1)
	
	ws	1,	stage		; stage number
	ws	1,	monster
	ws	1,	level_scenario	; COM対戦modeのlevel(0..2)
	ws	1,	continue_flg	; COM対戦modeのcontplay flag
	ws	18,	monsterflg	; 敵char倒したよflag
	ws	2,	battle_cnt	; 2P対戦の勝ち星counter
	ws	2,	battle_credit	; 2P対戦のcredit(0:game over)
	
	ws	8,	soutbuf		; sound request buffer
	ws	2,	sampling_flg	; $ffff : sampling再生中
	ws	1,	mirage_req	; line scroll の request
	ws	1,	mirage_dist	; line scroll の大きさ
	
	ws	2,	rotatereq	; 回転data転送request
	
	ws	1,	zoomreq		; zoom request flag
	ws	1,	zoomflg		; zoom work page (0or1)
	ws	4,	zoomadr		; zoom work address
	ws	2,	zoomcnt		; zoom counter
	
	ws	1,	busy		; pattern名称設定BUSYflag
	ws	1,	pause_sw	; pause実行したplayer( 0 or 1 )
	ws	1,	pauseflg0	; pause flag (player#0)
	ws	1,	pauseflg1	; pause flag (player#1)
	ws	12*24*2,pausebuf0	; pause中のfieldbackup  (player#0)
	ws	12*24*2,pausebuf1	; 			(player#1)
	
	ws	2,	intcnt_v
	ws	2,	intcnt_h
	ws	2,	gamecnt		; game時間counter
	ws	2,	gametime	; game時間(秒) : 0..1092
	ws	2,	gamesec		; game時間(秒) : 0..59
	ws	2,	gamemin		; game時間(分) : 0..18
	
	ws	4*20,	line_v		; scroll value v.
	ws	4*256,	line_h		; scroll value h.
	
	ws	20,	regsv		; VDP reg のbackup(reg#0..reg#18)
	
	ws	4,	drvadr
	ws	1,	drvcmf
	ws	1,	drvstp
	ws	1,	drvend
	ws	1,	drvcnt
	
	ws	6*4,	palreq		; color request buf(4bank)
	ws	32*4,	palbuf		; cramと同じ内容
	
fbuf_size	equ	2+48+48+32
	ws	(fbuf_size)*4,	fadebuf	; fade actのwork
	
	ws	2,	vdpreq		; vdp command request
	ws	4*64,	vdpbuf		; vdp command buffer
	ws	2,	vdpreq_sv
	
	ws	2,	sptflg		; put sprite mode flag
	ws	2,	sptreq		; dma trans. request
	ws	80*2,	linkbuf		; set linkdat work
	ws	8*80,	sptbuf		; put sprite buffer
	ws	2,	dmabuf		; dma trans. buffer
	
	ws	2,	keywait
	
	ws	1,	keydt
	ws	1,	keydt0
	ws	1,	keydt1
	ws	3,	keybuf
	
	ws	1,	keydt_b
	ws	1,	keydt0_b
	ws	1,	keydt1_b
	ws	3,	keybuf_b
	
	ws	4,	rndwk
	ws	2,	bgmbuf		; senario mode のBGM番号

; ishihara assained

	ws	2,	dma_entry	; dma entry count
	ws	2,	pass_word	; pass word assign
	ws	1,	difficulty	; ゲーム難易度
	ws	1,	dummy		; dummy
	ws	2,	skip_flg	; can skip flg
	ws	2,	end_flg		; ending use flg
	ws	2,	title_flg	; title use flg
;青木
	ws	2,	moji_cnt
	ws	2,	field_cnt
	ws	4,	ctrl_adr
	ws	8,	ctrl_cnt


;--------- sound ----------------------
	ws	2,	soundreq
	ws	1,	put_flg
	ws	1,	put_ptr
	ws	1,	get_flg
	ws	1,	get_ptr
	ws	256,	b$queue		
;--------------------------------------


	
;game
	ws	256*2,	color_sequence	; 落下ぷよの色(senario mode)
	ws	8,	staff_flg	; staff roll flag
	
staffbuf_size	equ	2+8*20		; staff roll sprite table
	ws	staffbuf_size,	staffbuf0
	ws	staffbuf_size,	staffbuf1
	ws	staffbuf_size,	staffbuf2
	ws	staffbuf_size,	staffbuf3
	ws	staffbuf_size,	staffbuf4
	ws	staffbuf_size,	staffbuf5
	ws	staffbuf_size,	staffbuf6
	ws	staffbuf_size,	staffbuf7
	
	ws	2,	editreq		; 音色editerのrequest
;	ws	64,	fmbuf
	
	ws	4,	switch		; debug用mode switch
	
	ws	8,	scoresv		; scenario modeのscore保存
	
	ws	1,	gamemode
	ws	1,	gameflg		; game act間 data受渡しflag
	ws	1,	player_flg	; player field flag($00:left/$01:right)
	ws	1,	hurry_req	; $ff : hurry up act enable
	ws	1,	thunder_flg	; $ff : thunder効果音を出す
	ws	1,	thunder_flg0	; dummy
	ws	1,	exercise_flg	; 1p mode start player number(0 or 1)
	ws	1,	exercise_flg0	; 未使用
	
	ws	1,	logocnt		; title logo 表示のcounter
	ws	1,	logo_color	; title logo の色counter
	ws	2,	explain_cnt	; roul説明demo counter
	ws	1,	democnt		; demonstration counter
	ws	1,	facecnt		; auto demo counter
	ws	2,	lanknum		; 表示したいranking の mode
	
	ws	2,	scrollflg	; 0でscroll ACTのrequest
	
	ws	12,	strings		; 文字列表示buffer
	ws	8,	number		; put number(score) work
	ws	2,	scoreloc	; score location(player#0)
	ws	2,	facereq
	
	ws	2,	aruru_req	; 地上demoのaruru
	ws	2,	monster_req	; 地上demoの敵char
	ws	2,	aruru_pos	; 地上demoのarurux座標
	ws	2,	monster_pos	; 地上demoの敵charx座標
	
	ws	6*3,	tomeibuf	; 透明ぷよ初期化work
	
	ws	2,	karreq		; karbncleのACT中断request
	ws	2,	overflg		; $ff : gameover処理中
	
	ws	4,	coin_loc	; coin ACTの座標(x,y)
	ws	1,	tomeireq_cnt0	; 透明ぷよ数表示counter0
	ws	1,	tomeireq_cnt1	; 透明ぷよ数表示counter1
	ws	1,	rensaflg0	; 連鎖続行中:$ff(player#0)
	ws	1,	rensaflg1	; 連鎖続行中:$ff(player#10)
	
	ws	2,	hintcnt		; $00 : hint表示font
	
	ws	12*2,	hintflg		; hint表示のwork area(player#0)
	ws	(6*12+1)*2,	hintwk
	ws	256,	hintbuf
	
	ws	12*2,	hintflg0	; hint表示のwork area(player#1)
	ws	(6*12+1)*2,	hintwk0
	ws	256,	hintbuf0
	
	ws	2,	operate_buf
	ws	2,	panel_buf	; control panel char番号
	ws	2,	thinkid		; 思考routineのID
	ws	6,	thinkbuf_sp	; 連鎖seaquense設定work
	ws	8,	pointbuf	; 評価点数計算のwork
	ws	12*4,	thinkbuf	; 思考routineのwork
	ws	10,	thinkmode	; 思考mode data(player#0)
	ws	10,	thinkmode0	; 思考mode data(player#1)
	
	ws	6*14*2,	block		; player_a
	ws	6*12*2,	blockbuf	; 各ぷよdata
	ws	6*14*2,	checkbuf	; 消滅check stack
	ws	6*12*2,	fallbuf		; 落下flag
	ws	18*2,	checkflg	; 消滅block data
	ws	8+2,	fieldflg	; ぷよ残数
	ws	2*6,	thinkflg	; 思考routine用の情報
	ws	12*8,	thinkdat
	ws	12*8,	thinkdatf
	
	ws	6*14*2,	block0		; player_b
	ws	6*12*2,	blockbuf0
	ws	6*14*2,	checkbuf0
	ws	6*12*2,	fallbuf0
	ws	18*2,	checkflg0
	ws	8+2,	fieldflg0
	ws	2*6,	thinkflg0
	ws	12*8,	thinkdat0
	ws	12*8,	thinkdatf0
	ws	0,	work_end
	
;------------------------------------------------ resetしても保護されるwork ;	
_adr	defl	work_protect
	ws	2,	ramcrc			; backupRAMのCRC
	ws	2,	sdtest_flg		; $ffff : sdtest mode enable
	ws	16*5*2,	record			; best record
	ws	1,	dipsw_battle		; 1p vs.2p mode 何回戦か
	ws	1,	dipsw_rank		; 難易度
	ws	3,	dipsw_key0		; player#0 key assignment
	ws	3,	dipsw_key1		; player#1 key assignment
	ws	1,	voice_sw		; sampleingのrequest ($00 : on)
	ws	3,	voice_sw0		; 未使用
	ws	0,	work_protect_end
	
ram_size	equ	work_protect_end-work_protect-$20	;@@@
	
;---------------------------
;	ＶＲＡＭ設定
;---------------------------
ptn_a	equ	$c000
ptn_b	equ	$e000
ptn_w	equ	$f000
sptatr	equ	$bc00
hscroll	equ	$b800
	
;------------------------------------
;	ＶＤＰアクセスポート
;------------------------------------
vdp_data	equ	$c00000
vdp_read	equ	$c00004
vdp_control	equ	$c00004
vdp_hv		equ	$c00008
	
;-----------------------------
;	汎用入出力ポート
;-----------------------------
port_vr	equ	$a10001		;バージョン
port_d1	equ	$a10003
port_d2	equ	$a10005
port_d3	equ	$a10007
	
port_c1	equ	$a10009
port_c2	equ	$a1000b
port_c3	equ	$a1000d
	
_up	equ	0
_down	equ	1
_left	equ	2
_right	equ	3
_trig1	equ	4
_trig2	equ	5
_trig0	equ	6
_start	equ	7
	
;----------------------------------
;	コントロールポート
;----------------------------------
memmode		equ	$a11000		; memory mode
z80req		equ	$a11100		; z80 request port
z80rst		equ	$a11200		; z80 reset
	
;---------------------------------------------
;	サウンドドライバのワークエリア
;---------------------------------------------
sdtop		equ	$a00000
req_port	equ	$a01fff		;sound reqest port

	
sd_req	equ	sdtop+$00
sd_prm0	equ	sdtop+$08
sd_prm1	equ	sdtop+$10
sd_sts	equ	sdtop+$20
sd_ptr	equ	sdtop+$22
sd_smp	equ	sdtop+$27			; 0以外 : sampling再生中
	
;-----------------------------------------
;	サウンドのリクエストコード
;-----------------------------------------
bgm_title	equ	$1a		; タイトル
bgm_harpy	equ	$05
bgm_warning	equ	$04
bgm_scenario0	equ	$05		; ゲーム
bgm_scenario1	equ	$05
bgm_scenario2	equ	$05
bgm_battle	equ	$07
bgm_endless	equ	$07
bgm_field0	equ	$03		; 地上demo#0
bgm_field1	equ	$03		; 地上demo#1
bgm_field2	equ	$06		; 地上demo#2
bgm_gameover	equ	$09		; ゲームオーバー
bgm_lanking	equ	$02		; ランキング表示
bgm_opening	equ	$02		; オープニングデモ
bgm_half	equ	$04		; 中間デモ
bgm_monster	equ	$04		; 敵キャラクタ表示
bgm_ending	equ	$0a		; エンディング(fanfare)
bgm_cast	equ	$0a		; 敵キャラクタ紹介(魔導音頭)
bgm_staff	equ	$0b		; スタッフロール
bgm_opendemo	equ	$00		; opening demo
bgm_demoplay	equ	$05		; demo play

	
_piro		equ	$41		; 決定音
_piko		equ	$42		; 選択音
_move		equ	$43
_land		equ	$45	;45
_land_big	equ	$49		; 巨大ぷよの着地
_turn		equ	$44
_kieru0		equ	$4c		; ぷよ消える
_kieru1		equ	$4d
_kieru2		equ	$4e
_kieru3		equ	$4f
_kieru4		equ	$50
_kieru5		equ	$51
_kieru6		equ	$52
_kuzusu		equ	$59		; 床崩れる(負)
_levelup	equ	$5b		; level up
_point		equ	$5f		; スコア加算音
_bonus		equ	$5d		; ボーナス入ったぞう音
_pan		equ	$63		; 風船割る
_window		equ	$5c		; window開く音
_thunder0	equ	$93		; 雷の音(大)
_thunder1	equ	$94		; 雷の音(中)
_thunder2	equ	$95		; 雷の音(小)
_credit		equ	$00
_coin		equ	$00
_message	equ	$69		; mes表示音
_block		equ	$00
_lank_in	equ	$00
_eat		equ	$4a		; 巨大ぷよがぷよを食べる音
_change		equ	$4b		; karbncleぷよが色を変える音
_quake0		equ	$00		; 地震(player#0)
_quake1		equ	$00		; 地震(player#1)
_tomei0		equ	$67		; 透明ぷよ出現音(player#0)
_tomei1		equ	$68		; 透明ぷよ出現音(player#1)
_rotate		equ	$00		; openingのぷよ落下
_biyon		equ	$64		; びよーん
_jump		equ	$00		; karbncleが飛んで行く
_win		equ	$08		; 勝った音
_hurry		equ	$00		; hurry up!mes表示音
_flower		equ	$60		; 花火の爆発音
_fall		equ	$00		; charが落下する音
_coin0_sd	equ	$54		; コインの爆発音(2連鎖)
_coin1_sd	equ	$55		; コインの爆発音(3連鎖)
_coin2_sd	equ	$56		; コインの爆発音(4連鎖)
_coin3_sd	equ	$6e		; コインの爆発音(5連鎖以上)
_hasha		equ	$57		; タイトルでぷよを打ち出す
	
_move_sat	equ	$43
_land_sat	equ	$45	;5c	;45
_turn_sat	equ	$44
_kieru_sat	equ	$4c
_piro0		equ	$41
_ojama0l	equ	$65		;おじゃま落下　左
_ojama0r	equ	$66		;              右
_ojama1l	equ	$67		;大量おじゃま落下　左
_ojama1r	equ	$77		;                  右
	
;---------------------------------------------
;	サンプリングのリクエストコード
;---------------------------------------------
vc_yattana	equ	$01
vc_fire		equ	$07
vc_puyo		equ	$03

vc_yeepee0:	equ	$81		;自分の声
vc_yeepee1:	equ	$82
vc_yeepee2:	equ	$83
vc_yeepee3:	equ	$84

vc_yeehah0:	equ	$85		;敵の声
vc_yeehah1:	equ	$86
vc_yeehah2:	equ	$8d
vc_yeehah3:	equ	$8e

vc_yohoho:	equ	$88
;-------------------------------------------------------------------- ;
