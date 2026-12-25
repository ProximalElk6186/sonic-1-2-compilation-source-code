
*********************************************************************************
*										*
*	2BAI									*
*										*
*********************************************************************************
*										*
*	in	a1   = SOURCE ADDRESS						*
*		a2   = DESTINATION ADDRESS					*
*		d0.w = H SIZE - 1						*
*		d1.w = V SIZE - 1						*
*										*
*	break	d0-d7,a1-a5							*
*										*
*********************************************************************************
sp2bai:
		move.w	d1,d2
		andi.w	#$0001,d2
		addq.w	#$01,d2
		lsl.w	#6,d2
		swap	d2

		move.w	d1,d3
		lsr.w	#1,d3
		addq.w	#$01,d3
		lsl.w	#6,d3
		swap	d3

		bsr	all_of_tate
		btst	#1,d0
		beq.w	return
		btst	#1,d1
		bne.b	.100
		movea.l	a3,a5
	.100:
		movea.l	a5,a2
	all_of_tate:
		movea.l	a2,a4

		swap	d2
		lea	(a2,d2.w),a3
		swap	d2

		move.w	d1,d5
		andi.w	#$0001,d5
		bsr	set_tate_u

		btst	#1,d1
		beq.b	.100

		swap	d2
		move.w	d2,d4
		swap	d2

		add.w	d4,d4

		move.w	d0,d3
		andi.w	#$0001,d3
		lsl.w	d3,d4
		adda.w	d4,a4

		move.w	d1,d5
		lsr.w	#1,d5

		swap	d3
		lea	(a4,d3.w),a5
		swap	d3

		bsr	set_tate_d
	.100:
		btst	#0,d0
		bne.b	.200
		btst	#1,d0
		beq.b	.ret
	.200:
		swap	d2
		lea	(a2,d2.w),a2
		lea	(a2,d2.w),a3
		swap	d2

		move.w	d1,d5
		andi.w	#$0001,d5
		bsr	set_tate_u

		btst	#1,d1
		beq.b	.ret

		move.w	d1,d5
		lsr.w	#1,d5

		swap	d3
		lea	(a4,d3.w),a4
		lea	(a4,d3.w),a5
		swap	d3

		bsr	set_tate_d
	.ret:
		rts




	set_tate_u:
		moveq	#$08-1,d6
	.loop0:
		bsr	set_ul_cell
		addq.w	#$04,a2
		bsr	set_ur_cell
		addq.w	#$04,a3
		dbra	d6,.loop0
		dbra	d5,set_tate_u
		rts

	set_tate_d:
		moveq	#$08-1,d6
	.loop0:
		bsr	set_dl_cell
		addq.w	#$04,a4
		bsr	set_dr_cell
		addq.w	#$04,a5
		dbra	d6,.loop0
		dbra	d5,set_tate_d
		rts

	set_ul_cell:
		bsr	.make_1byte
	.make_1byte:
		move.b	(a1)+,d2
		move.b	d2,d3
		andi.b	#$f0,d2
		move.b	d2,d4
		lsr.b	#4,d4
		or.b	d2,d4
		move.b	d4,(a2)+
		move.b	d4,3(a2)
		andi.b	#$0f,d3
		move.b	d3,d4
		lsl.b	#4,d4
		or.b	d3,d4
		move.b	d4,(a2)+
		move.b	d4,3(a2)
		rts

	set_ur_cell:
		bsr	.make_1byte
	.make_1byte:
		move.b	(a1)+,d2
		move.b	d2,d3
		andi.b	#$f0,d2
		move.b	d2,d4
		lsr.b	#4,d4
		or.b	d2,d4
		move.b	d4,(a3)+
		move.b	d4,3(a3)
		andi.b	#$0f,d3
		move.b	d3,d4
		lsl.b	#4,d4
		or.b	d3,d4
		move.b	d4,(a3)+
		move.b	d4,3(a3)
		rts

	set_dl_cell:
		bsr	.make_1byte
	.make_1byte:
		move.b	(a1)+,d2
		move.b	d2,d3
		andi.b	#$f0,d2
		move.b	d2,d4
		lsr.b	#4,d4
		or.b	d2,d4
		move.b	d4,(a4)+
		move.b	d4,3(a4)
		andi.b	#$0f,d3
		move.b	d3,d4
		lsl.b	#4,d4
		or.b	d3,d4
		move.b	d4,(a4)+
		move.b	d4,3(a4)
		rts

	set_dr_cell:
		bsr	.make_1byte
	.make_1byte:
		move.b	(a1)+,d2
		move.b	d2,d3
		andi.b	#$f0,d2
		move.b	d2,d4
		lsr.b	#4,d4
		or.b	d2,d4
		move.b	d4,(a5)+
		move.b	d4,3(a5)
		andi.b	#$0f,d3
		move.b	d3,d4
		lsl.b	#4,d4
		or.b	d3,d4
		move.b	d4,(a5)+
		move.b	d4,3(a5)
		rts


data_tbl:
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678
	dc.w	$1234,$5678

