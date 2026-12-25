;============================
;	各モード設定
;============================
	
	public	set_switch,	set_switch0
	include	macro.inc
	include	symbol.asm
	
set_switch:
	move.b	#11111111b,switch+0	; control mode($ff or $fe)
	move.b	#00000000b,switch+1	; 思考結果表示 mode (1: on)
	move.b	#00000000b,switch+2	; 地上demo check mode (1: on)
	move.b	#00000000b,switch+3	; 思考mode 表示(1: on)
	rts
	
set_switch0:
	moveq	#0,d0
	cmpi.b	#15,stage		; robostage ?
	bne.s	?normal
	moveq	#1,d0
?normal:
	move.b	d0,drvcmf
	rts
	
;-------------------------------------------------------------------- ;
