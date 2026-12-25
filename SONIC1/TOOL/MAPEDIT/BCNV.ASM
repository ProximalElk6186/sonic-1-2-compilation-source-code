
	org	$fff000

start:
	move.w	#$2700,sr
	
	lea	$ff0000,a0
	move.w	#$8000/2-1,d1
?loop:
	move.w	(a0),d0
	move.w	d0,d2
	andi.w	#$18ff,d0
	andi.w	#$0300,d2
	lsl.w	#3,d2
	or.w	d2,d0
	move.w	d0,(a0)+
	dbra	d1,?loop
?jump5:
	nop
	nop
	nop
	bra.b	?jump5
