;=======================================
;	カーバンクルのテーブル
;=======================================
	
	public	ptbl_kar,	ptbl_kar_init0,	ptbl_kar_init1
	
karadr	equ	48
_hf	equ	00001000b*$100
_vf	equ	00010000b*$100
	
;-------------------------
;	ラベル定義
;-------------------------
_A	equ	00
_B	equ	01
_C	equ	02
_D	equ	03
_E	equ	04
_F	equ	05
_G	equ	06
_H	equ	07
_I	equ	08
_J	equ	09
_K	equ	10
_L	equ	11
_M	equ	12
_N	equ	13
_O	equ	14
_P	equ	15
_Q	equ	16
_R	equ	17
_S	equ	18
_T	equ	19
_U	equ	20
_V	equ	21
_W	equ	22
_X	equ	23
_Y	equ	24
_Z	equ	25
_a	equ	26
_i	equ	27
_u	equ	28
_e	equ	29
_o	equ	30
_ka	equ	31
_ki	equ	32
_ku	equ	33
_ke	equ	34
_ko	equ	35
_sa	equ	36
_si	equ	37
_su	equ	38
_se	equ	39
_so	equ	40
_ta	equ	41
_ti	equ	42
_tu	equ	43
_te	equ	44
_to	equ	45
_na	equ	46
_ni	equ	47
_nu	equ	48
_ne	equ	49
_no	equ	50
_ha	equ	51
_hi	equ	52
_fu	equ	53
_he	equ	54
_ho	equ	55
_ma	equ	56
_mi	equ	57
_mu	equ	58
_me	equ	59
_mo	equ	60
_ya	equ	61
_wa	equ	62
_yu	equ	63
	
_jump	equ	64
_x00	equ	65
_x01	equ	66
_x10	equ	67
_x11	equ	68
	
;----------------------------------------------------------------
;	カーバンクルのパターンチェンジテーブル(game開始時)
;----------------------------------------------------------------
ptbl_kar_init0:
	dc.w	_J+12/2*$100
	dc.w	_K+08/2*$100
	dc.w	_Q+16/2*$100
	dc.w	_R+12*$100
	dc.w	_S+08/2*$100
	dc.w	_T+14/2*$100
	dc.w	_U+20/2*$100
	dc.w	_V+32/2*$100
	dc.w	_W+20/2*$100
	dc.w	_X+04/2*$100
	dc.w	_Z+16/2*$100
	dc.w	_J+02/2*$100
	dc.w	$fe00
	
ptbl_kar_init1:
	dc.w	_J+0*$100
	dc.w	$fe00
	
;-----------------------------------------------------
;	カーバンクルのパターンチェンジテーブル
;-----------------------------------------------------
ptbl_kar:
	dc.l	pc00,	pc01,	pc02,	pc03,	pc04,	pc05,	pc06,	pc07
	dc.l	pc08,	pc09,	pc10,	pc11,	pc12,	pc13,	pc14,	pc15
	dc.l	pc16,	pc17,	pc18,	pc19,	pc20,	pc21,	pc22,	pc23
	dc.l	pc24,	pc25,	pc26,	pc27,	pc28,	pc29
	dc.l	pc30
	
pc30:						; 何もしない
	dc.w	3
	dc.w	_J+$f1*$100
	dc.w	_K+03*$100
	dc.w	$fe00
	
pc00:						; 歩く(右)
	dc.w	4
	dc.w	_x01+6*$100
	dc.w	_H+6*$100
	dc.w	_x01+6*$100
	dc.w	_I+6*$100
	dc.w	$fe00
	
pc01:						; 歩く(左)
	dc.w	4
	dc.w	_x00+6*$100
	dc.w	_E+6*$100
	dc.w	_x00+6*$100
	dc.w	_F+6*$100
	dc.w	$fe00
	
pc02:
	dc.w	3				; 横移動(右)
	dc.w	_ho+8*$100
	dc.w	_ma+8*$100
	dc.w	_x11+8*$100
	dc.w	$fe00
	
pc03:
	dc.w	3				; 横移動(左)
	dc.w	_me+8*$100
	dc.w	_mo+8*$100
	dc.w	_x10+8*$100
	dc.w	$fe00
	
pc04:
	dc.w	8				; 足いらいら(左)
	dc.w	_L+4*$100
	dc.w	_me+4*$100
	dc.w	$fe00
	
pc05:
	dc.w	8				; 足いらいら(右)
	dc.w	_L+4*$100
	dc.w	_ho+4*$100
	dc.w	$fe00
	
pc06:
	dc.w	0				; 足のばす
	dc.w	_L+8*$100
	dc.w	_me+8*$100
	dc.w	_ma+8*$100
	
	dc.w	_mi+4*$100
	dc.w	_mu+4*$100
	dc.w	_mi+4*$100
	dc.w	_mu+4*$100
	dc.w	_mi+4*$100
	dc.w	_mu+4*$100
	
	dc.w	_ma+8*$100
	dc.w	_me+8*$100
	
	dc.w	_L+8*$100
	dc.w	_ho+8*$100
	dc.w	_mo+8*$100
	
	dc.w	_ya+4*$100
	dc.w	_wa+4*$100
	dc.w	_ya+4*$100
	dc.w	_wa+4*$100
	dc.w	_ya+4*$100
	dc.w	_wa+4*$100
	
	dc.w	_mo+8*$100
	dc.w	_ho+8*$100
	dc.w	$fe00
	
pc07:
	dc.w	4				; 耳ぴくぴく
	dc.w	_A+3*$100
	dc.w	_J+3*$100
	dc.w	$fe00
	
pc08:
	dc.w	2				; のび
	dc.w	_L+32*$100
	dc.w	_N+24*$100
	dc.w	$fe00
	
pc09:						; しゃがむ
	dc.w	1
	dc.w	_L+8*$100
	dc.w	_M+32*$100
	dc.w	$fe00
	
pc10:						; 手を上げる
	dc.w	3
	dc.w	_J+12*$100
	dc.w	_K+18*$100
	dc.w	$fe00
	
pc11:
	dc.w	0				; つぶれる
	dc.w	_J+16*$100
	dc.w	_ha+8*$100
	dc.w	_hi+32*$100
	dc.w	_ha+8*$100
	dc.w	_J+16*$100
	dc.w	$fe00
	
pc12:						; あくび
	dc.w	0
	dc.w	_L+8*$100
	dc.w	_ku+8*$100
	dc.w	_ki+16*$100
	dc.w	_ke+4*$100
	dc.w	_ko+4*$100
	dc.w	_ke+4*$100
	dc.w	_ko+4*$100
	dc.w	_ke+4*$100
	dc.w	_ko+4*$100
	dc.w	_ke+2*$100
	dc.w	_ko+2*$100
	dc.w	_ki+8*$100
	dc.w	$fe00
	
pc13:
	dc.w	2				; 片足上げ
	dc.w	_J+16*$100
	dc.w	_O+14*$100
	dc.w	_J+16*$100
	dc.w	_P+14*$100
	dc.w	$fe00
	
pc14:
	dc.w	2				; はげしく片足上げ
	dc.w	_J+16*$100
	dc.w	_O+8*$100
	dc.w	_fu+12*$100
	dc.w	_O+8*$100
	
	dc.w	_J+16*$100
	dc.w	_P+8*$100
	dc.w	_he+12*$100
	dc.w	_P+8*$100
	dc.w	$fe00
	
pc15:
	dc.w	0				; いねむり
	dc.w	_se+34*$100
	dc.w	_so+38*$100
	dc.w	_se+34*$100
	dc.w	_so+38*$100
	dc.w	_se+34*$100
	dc.w	_so+48*$100
	dc.w	_ta+8*$100
	dc.w	_ti+32*$100
	dc.w	_L+8*$100
	dc.w	$fe00
	
pc16:
	dc.w	0				; 口あける
	dc.w	_J+16*$100
	dc.w	_a+16*$100
	dc.w	_i+12*$100
	dc.w	_a+16*$100
	dc.w	$fe00
	
pc17:
	dc.w	0				; もっと口あける
	dc.w	_J+16*$100
	dc.w	_a+16*$100
	dc.w	_i+12*$100
	dc.w	_nu+24*$100
	dc.w	_i+12*$100
	dc.w	_a+16*$100
	dc.w	$fe00
	
pc18:
	dc.w	0				; 舌れろれろ
	dc.w	_J+8*$100
	dc.w	_a+16*$100
	dc.w	_to+6*$100
	
	dc.w	_na+8*$100
	dc.w	_ni+8*$100
	dc.w	_na+8*$100
	dc.w	_ni+8*$100
	dc.w	_na+8*$100
	dc.w	_ni+8*$100
	dc.w	_na+8*$100
	dc.w	_ni+8*$100
	
	dc.w	_to+6*$100
	dc.w	_a+4*$100
	dc.w	_J+4*$100
	dc.w	$fe00
	
pc19:						; 寝る
	dc.w	0
	dc.w	_tu+24*$100
	dc.w	_te+24*$100
	
	dc.w	_tu+24*$100
	dc.w	_te+24*$100
	
	dc.w	_tu+24*$100
	dc.w	_te+24*$100
	
	dc.w	_tu+24*$100
	dc.w	_te+24*$100
	
	dc.w	_tu+24*$100
	dc.w	_te+24*$100
	
	dc.w	_no+8*$100
	dc.w	$fe00
	
pc20:
	dc.w	2				; よろこぶ
	dc.w	_J+16*$100
	dc.w	_O+12*$100
	dc.w	_J+16*$100
	dc.w	_P+12*$100
	dc.w	$fe00
	
pc21:
	dc.w	2				; はげしくよろこぶ
	dc.w	_J+16*$100
	dc.w	_O+12*$100
	dc.w	_fu+8*$100
	dc.w	_O+12*$100
	
	dc.w	_J+16*$100
	dc.w	_P+12*$100
	dc.w	_he+8*$100
	dc.w	_P+12*$100
	dc.w	$fe00
	
pc22:
	dc.w	0				; じゃんぷ
	dc.w	_J+16*$100
	dc.w	_M+16*$100
	dc.w	_L+16*$100
	dc.w	_jump+32*$100
	dc.w	$fe00
	
pc23:
	dc.w	2				; おどる
	dc.w	_O+12*$100
	dc.w	_fu+10*$100
	dc.w	_P+12*$100
	dc.w	_he+10*$100
	dc.w	$fe00
	
pc24:
	dc.w	2				; 魔導音頭
	dc.w	_J+8*$100
	dc.w	_u+8*$100
	dc.w	_e+12*$100
	dc.w	_u+8*$100
	
	dc.w	_J+8*$100
	dc.w	_o+8*$100
	dc.w	_ka+12*$100
	dc.w	_o+8*$100
	dc.w	$fe00
	
pc25:
	dc.w	0				; ジャンプして回転
	dc.w	_J+8*$100
	dc.w	_M+8*$100
	dc.w	_L+8*$100
	
	dc.w	_jump+2*$100
	dc.w	_sa+2*$100
	dc.w	_su+2*$100
	dc.w	_si+2*$100
	
	dc.w	_N+2*$100
	dc.w	_sa+2*$100
	dc.w	_su+2*$100
	dc.w	_si+2*$100
	
	dc.w	_N+2*$100
	dc.w	_sa+2*$100
	dc.w	_su+2*$100
	dc.w	_si+2*$100
	
	dc.w	_N+2*$100
	dc.w	_sa+2*$100
	dc.w	_su+2*$100
	dc.w	_si+2*$100
	
	dc.w	_L+8*$100
	dc.w	_M+8*$100
	dc.w	$fe00
	
pc26:
	dc.w	0				; 回転
	dc.w	_N+4*$100
	dc.w	_sa+4*$100
	dc.w	_su+4*$100
	dc.w	_si+4*$100
	
	dc.w	_N+3*$100
	dc.w	_sa+3*$100
	dc.w	_su+3*$100
	dc.w	_si+3*$100
	
	dc.w	_N+2*$100
	dc.w	_sa+2*$100
	dc.w	_su+2*$100
	dc.w	_si+2*$100
	dc.w	$fe00
	
pc27:
	dc.w	0				; 回転
	dc.w	_N+4*$100
	dc.w	_si+4*$100
	dc.w	_su+4*$100
	dc.w	_sa+4*$100
	
	dc.w	_N+3*$100
	dc.w	_si+3*$100
	dc.w	_su+3*$100
	dc.w	_sa+3*$100
	
	dc.w	_N+2*$100
	dc.w	_si+2*$100
	dc.w	_su+2*$100
	dc.w	_sa+2*$100
	dc.w	$fe00
	
pc28:
	dc.w	4				; おしりふる
	dc.w	_su+6*$100
	dc.w	_yu+6*$100
	dc.w	$fe00
	
pc29:
	dc.w	0				; 口開けて変な顔
	dc.w	_a+32*$100
	dc.w	_i+64*$100
	dc.w	$fe00
	
;-------------------------------------------------------------------- ;
