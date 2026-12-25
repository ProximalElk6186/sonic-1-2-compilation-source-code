;=======================================
;	敵キャラクタの思考データ
;=======================================
	
;-------------------------------------------------------------------- ;
;	馬鹿するぞうリクエストと方向マスクデータ
;
;		bit7 <- 0 : 馬鹿しない
;			1 : 馬鹿する
;		bit0..1	  : 方向(target_angle)にANDをとる値(00b..11b)
;-------------------------------------------------------------------- ;
?ske:
	dc.b	0,	64*3		; 考える時間(攻撃,防御)
	dc.b	3			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	00000000b		; バカするぞうREQUESTと方向MASK
?nas:
	dc.b	0,	64		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?mumy:
	dc.b	0,	16		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?dra:
	ifz	europe_sw
	dc.b	0,	64*2		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	0,	64*3		; 考える時間(攻撃,防御)
	endif

	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000010b		; バカするぞうREQUESTと方向MASK
?tara:
	ifz	europe_sw
	dc.b	0,	64+32		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	0,	64*2+32		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	ifz	europe_sw
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
	endif
	if	europe_sw
	dc.b	10000010b		; バカするぞうREQUESTと方向MASK
	endif

?pote:
	ifz	europe_sw
	dc.b	0,	32		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	0,	64+32		; 考える時間(攻撃,防御)
	endif
	dc.b	8			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?hap:
	ifz	europe_sw
	dc.b	0,	8		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	0,	32		; 考える時間(攻撃,防御)
	endif
	dc.b	8			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$ff			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?sco:
	ifz	europe_sw
	dc.b	64,	8		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	0,	16		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*8			; 攻撃→防御
	dc.b	6*6			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	12			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?pano:
	ifz	europe_sw
	dc.b	0,	0		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	64,	8		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?zon:
	ifz	europe_sw
	dc.b	32,	0		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	64,	0		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*10			; 攻撃→防御
	dc.b	6*8			; 防御→攻撃
	dc.b	110111b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?wit:
	ifz	europe_sw
	dc.b	16,	0		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	32,	0		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*8			; 攻撃→防御
	dc.b	6*8			; 防御→攻撃
	dc.b	010110b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?zoh:
	ifz	europe_sw
	dc.b	0,	0		; 考える時間(攻撃,防御)
	endif
	if	europe_sw
	dc.b	16,	0		; 考える時間(攻撃,防御)
	endif
	dc.b	$ff			; 操作する時間
	dc.b	6*0			; 攻撃→防御
	dc.b	6*0			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?she:
	dc.b	0,	0		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*10			; 攻撃→防御
	dc.b	6*8			; 防御→攻撃
	dc.b	010101b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?min:
	dc.b	0,	0		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*8			; 攻撃→防御
	dc.b	6*6			; 防御→攻撃
	dc.b	110011b*2		; LINE MASK(1:消えないLINE)
	dc.b	$FF			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?lul:
	dc.b	0,	0		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*8			; 攻撃→防御
	dc.b	6*6			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	8			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
?sat:
	dc.b	0,	0		; 考える時間(攻撃,防御)
	dc.b	$ff			; 操作する時間
	dc.b	6*6			; 攻撃→防御
	dc.b	6*6			; 防御→攻撃
	dc.b	000000b*2		; LINE MASK(1:消えないLINE)
	dc.b	8			; 連鎖仕組むぞうREQUEST($ff : off)
	dc.b	10000011b		; バカするぞうREQUESTと方向MASK
	
;-------------------------------------------------------------------- ;
