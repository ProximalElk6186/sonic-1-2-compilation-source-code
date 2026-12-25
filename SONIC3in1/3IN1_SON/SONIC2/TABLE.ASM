
disp_credit:
	lea	credit_tbl(pc),a1
	move.w	slot_sts,d0
	lsl.w	#2,d0
	move.l	(a1,d0.w),d0
	movea.l	d0,a1
disp_creditx:
	di
	lea	vdp_data,a6
?loop0:
	move.l	(a1)+,d0
	bmi.s	?end
	movea.l	d0,a2
	move.w	(a1)+,d0
	bsr.s	get_vdp_adr
	move.l	d0,4(a6)
	move.b	(a2)+,d0
	lsl.w	#8,d0
?loop1:
	move.b	(a2)+,d0
	bmi.s	?esc
	move.w	d0,(a6)
	bra.s	?loop1
?esc:
	bra.s	?loop0
?end:
	ei
	rts
get_vdp_adr:
	andi.l	#$ffff,d0
	lsl.l	#2,d0
	lsr.w	#2,d0
	ori.w	#$4000,d0
	swap	d0
	rts

_a	equ	$02
_b	equ	$04
_c	equ	$06
_d	equ	$08
_e	equ	$0a
_f	equ	$0c
_g	equ	$0e
_h	equ	$10
_i	equ	$12
_j	equ	$13
_k	equ	$15
_l	equ	$17
_m	equ	$19
_n	equ	$1b
_o	equ	$1d
_p	equ	$1f
_q	equ	$21
_r	equ	$23
_s	equ	$25
_t	equ	$27
_u	equ	$29
_v	equ	$2b
_w	equ	$2d
_x	equ	$2f
_y	equ	$31
_z	equ	$33
_2	equ	$35
k0	equ	$37
k1	equ	$38
dk	equ	$39
pi	equ	$3a
ma	equ	$3b
_1	equ	$3c
_9	equ	$3e

dcwl	macro	dcwl1,dcwl2,dcwl3
	dc.l	dcwl3
	dc.w	scrabase+2*dcwl1+$80*dcwl2
	endm

pre_title:
	dcwl	15,09,sr57
	dcwl	17,12,sr54
	dcwl	03,15,sr55
	dcwl	18,18,sr53
	dc.w	-1

credit_tbl:
	dc.l	end00
	dc.l	end01,end02,end03,end04,end05
	dc.l	end06,end07,end08,end09,end10
	dc.l	end11,end12,end13,end14,end15
	dc.l	end16,end17,end18,end20,end19
	dc.l	-1

end00:
	dcwl	14,11,sr45
	dcwl	24,11,sr450
	dcwl	02,15,sr46
	dc.w	-1
end01:
	dcwl	03,11,sr00
	dcwl	22,11,sr01
	dcwl	06,15,sr02
	dc.w	-1
end02:
	dcwl	12,11,sr01
	dcwl	07,15,sr03
	dc.w	-1
end03:
	dcwl	12,11,sr04
	dcwl	06,15,sr05
	dc.w	-1
end04:
	dcwl	05,11,sr06
	dcwl	07,15,sr07
	dc.w	-1
end05:
	dcwl	08,10,sr08
	dcwl	04,14,sr09
	dcwl	10,16,sr0a
	dc.w	-1
end06:
	dcwl	04,08,sr0b
	dcwl	17,10,sr0c
	dcwl	09,12,sr0d
	dcwl	04,16,sr0e
	dcwl	08,18,sr0f
	dc.w	-1
end07:
	dcwl	11,09,sr10
	dcwl	09,11,sr100
	dcwl	10,15,sr11
	dcwl	03,17,sr12
	dc.w	-1
end08:
	dcwl	04,09,sr13
	dcwl	04,13,sr09
	dcwl	07,15,sr14
	dcwl	07,17,sr15
	dc.w	-1
end09:
	dcwl	08,10,sr16
	dcwl	04,12,sr13
	dcwl	07,16,sr15
	dc.w	-1
end10:
	dcwl	09,06,sr18
	dcwl	04,10,sr0e
	dcwl	10,12,sr19
	dcwl	09,14,sr1a
	dcwl	07,16,sr1b
	dcwl	11,18,sr1c
	dcwl	11,20,sr1d
	dc.w	-1
end11:
	dcwl	09,09,sr16
	dcwl	10,11,sr1e
	dcwl	11,15,sr1f
	dcwl	07,17,sr20
	dc.w	-1
end12:
	dcwl	06,09,sr21
	dcwl	05,13,sr22
	dcwl	03,15,sr23
	dcwl	04,17,sr24
	dc.w	-1
end13:
	dcwl	04,11,sr25
	dcwl	05,15,sr26
	dc.w	-1
end14:
	dcwl	04,05,sr27
	dcwl	15,09,sr28
	dcwl	15,11,sr29
	dcwl	15,13,sr2a
	dcwl	16,15,sr2b
	dcwl	17,17,sr2c
	dcwl	17,19,sr2d
	dcwl	15,21,sr2e
	dc.w	-1
end15:
	dcwl	03,08,sr2f
	dcwl	08,12,sr30
	dcwl	06,14,sr31
	dcwl	09,16,sr32
	dcwl	10,18,sr33
	dc.w	-1
end16:
	dcwl	09,10,sr34
	dcwl	05,14,sr35
	dcwl	03,16,sr17
	dc.w	-1
end17:
	dcwl	11,06,sr00
	dcwl	10,08,sr36
	dcwl	03,12,sr37
	dcwl	07,14,sr38
	dcwl	05,16,sr39
	dcwl	07,18,sr3a
	dcwl	02,20,sr3b
	dc.w	-1
end18:
	dcwl	06,06,sr3c
	dcwl	18,08,sr3d
	dcwl	06,12,sr3e
	dcwl	05,14,sr50
	dcwl	08,16,sr41
	dcwl	08,18,sr42
	dcwl	09,20,sr43
	dc.w	-1
end20:
	dcwl	06,06,sr3c
	dcwl	18,08,sr3d
	dcwl	03,12,sr3f
	dcwl	07,14,sr40
	dcwl	07,16,sr51
	dcwl	13,18,sr52
	dcwl	04,20,sr44
	dc.w	-1
end19:
	dcwl	11,09,sr47
	dcwl	18,13,sr48
	dcwl	16,17,sr49
	dc.w	-1

sr00:
	dc.b	$20
	dc.b	_e,_e+1
	dc.b	_x,_x+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_u,_u+1
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_v,_v+1
	dc.b	_e,_e+1
	dc.b	-1
sr01:
	dc.b	$20
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_d,_d+1
	dc.b	_u,_u+1
	dc.b	_c,_c+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	-1
sr02:
	dc.b	$00
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_n,_n+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	-1
sr03:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_n,_n+1
	dc.b	_o,_o+1
	dc.b	_b,_b+1
	dc.b	_u,_u+1
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_y,_y+1
	dc.b	_o,_o+1
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	-1
sr04:
	dc.b	$20
	dc.b	_d,_d+1
	dc.b	_i
	dc.b	_r,_r+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_r,_r+1
	dc.b	-1
sr05:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_u,_u+1
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_o,_o+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_i
	dc.b	-1
sr06:
	dc.b	$20
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_e,_e+1
	dc.b	_f,_f+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_g,_g+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	-1
sr07:
	dc.b	$00
	dc.b	_y,_y+1
	dc.b	_u,_u+1
	dc.b	_j,_j+1
	dc.b	_i
	dc.b	0,0
	dc.b	_n,_n+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	0
	dc.b	k0
	dc.b	_y,_y+1
	dc.b	_u,_u+1
	dc.b	_2,_2+1
	dc.b	k1
	dc.b	-1
sr08:
	dc.b	$20
	dc.b	_g,_g+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	_l,_l+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_n,_n+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	-1
sr09:
	dc.b	$00
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_z,_z+1
	dc.b	_u,_u+1
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	-1
sr0a:
	dc.b	$00
	dc.b	k0
	dc.b	_c,_c+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_l,_l+1
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	k1
	dc.b	-1
sr0b:
	dc.b	$20
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	0,0
	dc.b	_d,_d+1
	dc.b	_e,_e+1
	dc.b	_s,_s+1
	dc.b	_i
	dc.b	_g,_g+1
	dc.b	_n,_n+1
	dc.b	-1
sr0c:
	dc.b	$20
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	-1
sr0d:
	dc.b	$20
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_e,_e+1
	dc.b	_f,_f+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	-1
sr0e:
	dc.b	$00
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_g,_g+1
	dc.b	_u,_u+1
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	-1
sr0f:
	dc.b	$00
	dc.b	k0
	dc.b	_j,_j+1
	dc.b	_u,_u+1
	dc.b	_d,_d+1
	dc.b	_y,_y+1
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	k1
	dc.b	-1
sr10:
	dc.b	$20
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_s,_s+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	-1
sr100:
	dc.b	$20
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_g,_g+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	_s,_s+1
	dc.b	-1
sr11:
	dc.b	$00
	dc.b	_b,_b+1
	dc.b	_i
	dc.b	_l,_l+1
	dc.b	_l,_l+1
	dc.b	0,0
	dc.b	_w,_w+1
	dc.b	_i
	dc.b	_l,_l+1
	dc.b	_l,_l+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	-1
sr12:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_o,_o+1
	dc.b	_b,_b+1
	dc.b	_u,_u+1
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_o,_o+1
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	-1
sr13:
	dc.b	$20
	dc.b	_o,_o+1
	dc.b	_b,_b+1
	dc.b	_j,_j+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_t,_t+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	_l,_l+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_e,_e+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	-1
sr14:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	-1
sr15:
	dc.b	$00
	dc.b	_y,_y+1
	dc.b	_u,_u+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_g,_g+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_o,_o+1
	dc.b	-1
sr16:
	dc.b	$20
	dc.b	_s,_s+1
	dc.b	_p,_p+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_i
	dc.b	_a,_a+1
	dc.b	_l,_l+1
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_g,_g+1
	dc.b	_e,_e+1
	dc.b	-1
sr17:
	dc.b	$00
	dc.b	_c,_c+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_l,_l+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_n,_n+1
	dc.b	0,0
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_w,_w+1
	dc.b	-1
sr18:
	dc.b	$20
	dc.b	_z,_z+1
	dc.b	_o,_o+1
	dc.b	_n,_n+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	-1
sr19:
	dc.b	$00
	dc.b	_c,_c+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_i
	dc.b	_g,_g+1
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_t,_t+1
	dc.b	_t,_t+1
	dc.b	-1
sr1a:
	dc.b	$00
	dc.b	_b,_b+1
	dc.b	_r,_r+1
	dc.b	_e,_e+1
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	0,0
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_s,_s+1
	dc.b	_s,_s+1
	dc.b	-1
sr1b:
	dc.b	$00
	dc.b	_j,_j+1
	dc.b	_i
	dc.b	_n,_n+1
	dc.b	_a,_a+1
	dc.b	0,0
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_w,_w+1
	dc.b	_a,_a+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_i
	dc.b	-1
sr1c:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	_a,_a+1
	dc.b	_y,_y+1
	dc.b	_n,_n+1
	dc.b	_e,_e+1
	dc.b	-1
sr1d:
	dc.b	$00
	dc.b	_p,_p+1
	dc.b	_h,_h+1
	dc.b	_e,_e+1
	dc.b	_n,_n+1
	dc.b	_i
	dc.b	_x,_x+1
	dc.b	0,0
	dc.b	_r,_r+1
	dc.b	_i
	dc.b	_e,_e+1
	dc.b	-1
sr1e:
	dc.b	$20
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_t,_t+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	0,0
	dc.b	_c,_c+1
	dc.b	_g,_g+1
	dc.b	-1
sr1f:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_m,_m+1
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_k,_k+1
	dc.b	_e,_e+1
	dc.b	_l,_l+1
	dc.b	_l,_l+1
	dc.b	_y,_y+1
	dc.b	-1
sr20:
	dc.b	$00
	dc.b	_p,_p+1
	dc.b	_e,_e+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	0,0
	dc.b	_m,_m+1
	dc.b	_o,_o+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_w,_w+1
	dc.b	_i
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	-1
sr21:
	dc.b	$20
	dc.b	_m,_m+1
	dc.b	_u,_u+1
	dc.b	_s,_s+1
	dc.b	_i
	dc.b	_c,_c+1
	dc.b	0,0
	dc.b	_c,_c+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	_p,_p+1
	dc.b	_o,_o+1
	dc.b	_s,_s+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	-1
sr22:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_n,_n+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_u,_u+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	-1
sr23:
	dc.b	$00
	dc.b	k0
	dc.b	0
	dc.b	ma
	dc.b	_1,_1+1
	dc.b	_9,_9+1
	dc.b	_9,_9+1
	dc.b	_2,_2+1
	dc.b	-1
sr24:
	dc.b	$00
	dc.b	_d,_d+1
	dc.b	_r,_r+1
	dc.b	_e,_e+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_s,_s+1
	dc.b	0,0
	dc.b	_c,_c+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_r,_r+1
	dc.b	_u,_u+1
	dc.b	_e,_e+1
	dc.b	k1
	dc.b	-1
sr25:
	dc.b	$20
	dc.b	_s,_s+1
	dc.b	_o,_o+1
	dc.b	_u,_u+1
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_g,_g+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	-1
sr26:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	_o,_o+1
	dc.b	_y,_y+1
	dc.b	_u,_u+1
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	-1
sr27:
	dc.b	$20
	dc.b	_s,_s+1
	dc.b	_o,_o+1
	dc.b	_u,_u+1
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_s,_s+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	-1
sr28:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_k,_k+1
	dc.b	_y,_y+1
	dc.b	-1
sr29:
	dc.b	$00
	dc.b	_j,_j+1
	dc.b	_i
	dc.b	_m,_m+1
	dc.b	_i
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	-1
sr2a:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_i
	dc.b	_l,_l+1
	dc.b	_p,_p+1
	dc.b	_o,_o+1
	dc.b	-1
sr2b:
	dc.b	$00
	dc.b	_i
	dc.b	_p,_p+1
	dc.b	_p,_p+1
	dc.b	_o,_o+1
	dc.b	-1
sr2c:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	pi
	dc.b	_o,_o+1
	dc.b	-1
sr2d:
	dc.b	$00
	dc.b	_o,_o+1
	dc.b	_y,_y+1
	dc.b	_z,_z+1
	dc.b	-1
sr2e:
	dc.b	$00
	dc.b	_n,_n+1
	dc.b	pi
	dc.b	_g,_g+1
	dc.b	_e,_e+1
	dc.b	_e,_e+1
	dc.b	-1
sr2f:
	dc.b	$20
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_j,_j+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_t,_t+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_s,_s+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	-1
sr30:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	_y,_y+1
	dc.b	_u,_u+1
	dc.b	_i
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	0,0
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_g,_g+1
	dc.b	_i
	dc.b	-1
sr31:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_o,_o+1
	dc.b	-1
sr32:
	dc.b	$00
	dc.b	_y,_y+1
	dc.b	_o,_o+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	0,0
	dc.b	_o,_o+1
	dc.b	_o,_o+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	-1
sr33:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_v,_v+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_w,_w+1
	dc.b	_o,_o+1
	dc.b	_i
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	-1
sr34:
	dc.b	$20
	dc.b	_g,_g+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_u,_u+1
	dc.b	_a,_a+1
	dc.b	_l,_l+1
	dc.b	-1
sr35:
	dc.b	$00
	dc.b	_y,_y+1
	dc.b	_o,_o+1
	dc.b	_u,_u+1
	dc.b	_i
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	-1
sr36:
	dc.b	$20
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_p,_p+1
	dc.b	_p,_p+1
	dc.b	_o,_o+1
	dc.b	_r,_r+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	_s,_s+1
	dc.b	-1
sr37:
	dc.b	$00
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	_i
	dc.b	_z,_z+1
	dc.b	_a,_a+1
	dc.b	_b,_b+1
	dc.b	_u,_u+1
	dc.b	_r,_r+1
	dc.b	_o,_o+1
	dc.b	_u,_u+1
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_u,_u+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_i
	dc.b	-1
sr38:
	dc.b	$00
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_z,_z+1
	dc.b	_u,_u+1
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	-1
sr39:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_h,_h+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	0,0
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_l,_l+1
	dc.b	_i
	dc.b	_n,_n+1
	dc.b	_s,_s+1
	dc.b	_k,_k+1
	dc.b	_e,_e+1
	dc.b	-1
sr3a:
	dc.b	$00
	dc.b	_f,_f+1
	dc.b	_u,_u+1
	dc.b	_j,_j+1
	dc.b	_i
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_m,_m+1
	dc.b	_i
	dc.b	_n,_n+1
	dc.b	_e,_e+1
	dc.b	_g,_g+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_h,_h+1
	dc.b	_i
	dc.b	-1
sr3b:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_u,_u+1
	dc.b	0
	dc.b	_u,_u+1
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_n,_n+1
	dc.b	_o,_o+1
	dc.b	_m,_m+1
	dc.b	_i
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	-1
sr3c:
	dc.b	$20
	dc.b	_s,_s+1
	dc.b	_p,_p+1
	dc.b	_e,_e+1
	dc.b	_c,_c+1
	dc.b	_i
	dc.b	_a,_a+1
	dc.b	_l,_l+1
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_k,_k+1
	dc.b	_s,_s+1
	dc.b	-1
sr3d:
	dc.b	$20
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	-1
sr3e:
	dc.b	$00
	dc.b	_c,_c+1
	dc.b	_i
	dc.b	_n,_n+1
	dc.b	_d,_d+1
	dc.b	_y,_y+1
	dc.b	0,0
	dc.b	_c,_c+1
	dc.b	_l,_l+1
	dc.b	_a,_a+1
	dc.b	_v,_v+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	-1
sr3f:
	dc.b	$00
	dc.b	_d,_d+1
	dc.b	_e,_e+1
	dc.b	_b,_b+1
	dc.b	_o,_o+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_h,_h+1
	dc.b	0,0
	dc.b	_m,_m+1
	dc.b	_c,_c+1
	dc.b	_c,_c+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_k,_k+1
	dc.b	_e,_e+1
	dc.b	_n,_n+1
	dc.b	-1
sr40:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_y,_y+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	-1
sr41:
	dc.b	$00
	dc.b	_d,_d+1
	dc.b	_a,_a+1
	dc.b	_i
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_k,_k+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_i
	dc.b	_t,_t+1
	dc.b	_o,_o+1
	dc.b	-1
sr42:
	dc.b	$00
	dc.b	_k,_k+1
	dc.b	_u,_u+1
	dc.b	_n,_n+1
	dc.b	_i
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_o,_o+1
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	-1
sr43:
	dc.b	$00
	dc.b	_t,_t+1
	dc.b	_s,_s+1
	dc.b	_u,_u+1
	dc.b	_n,_n+1
	dc.b	_e,_e+1
	dc.b	_k,_k+1
	dc.b	_o,_o+1
	dc.b	0,0
	dc.b	_a,_a+1
	dc.b	_o,_o+1
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	-1
sr44:
	dc.b	$00
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_a,_a+1
	dc.b	_a,_a+1
	dc.b	_k,_k+1
	dc.b	_i
	dc.b	0,0
	dc.b	_k,_k+1
	dc.b	_a,_a+1
	dc.b	_w,_w+1
	dc.b	_a,_a+1
	dc.b	_m,_m+1
	dc.b	_u,_u+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	-1
sr45:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	_o,_o+1
	dc.b	_n,_n+1
	dc.b	_i
	dc.b	_c,_c+1
	dc.b	-1
sr450:
	dc.b	$20
	dc.b	_2,_2+1
	dc.b	-1
sr46:
	dc.b	$00
	dc.b	_c,_c+1
	dc.b	_a,_a+1
	dc.b	_s,_s+1
	dc.b	_t,_t+1
	dc.b	0,0
	dc.b	_o,_o+1
	dc.b	_f,_f+1
	dc.b	0,0
	dc.b	_c,_c+1
	dc.b	_h,_h+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_r,_r+1
	dc.b	_s,_s+1
	dc.b	-1
sr47:
	dc.b	$00
	dc.b	_p,_p+1
	dc.b	_r,_r+1
	dc.b	_e,_e+1
	dc.b	_s,_s+1
	dc.b	_e,_e+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	_e,_e+1
	dc.b	_d,_d+1
	dc.b	-1
sr48:
	dc.b	$00
	dc.b	_b,_b+1
	dc.b	_y,_y+1
	dc.b	-1
sr49:
	dc.b	$00
	dc.b	_s,_s+1
	dc.b	_e,_e+1
	dc.b	_g,_g+1
	dc.b	_a,_a+1
	dc.b	-1
sr50:
	dc.b	$00
	dc.b	_f,_f+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_c,_c+1
	dc.b	_e,_e+1
	dc.b	0,0
	dc.b	_t,_t+1
	dc.b	_a,_a+1
	dc.b	_n,_n+1
	dc.b	_t,_t+1
	dc.b	_i
	dc.b	_a,_a+1
	dc.b	_d,_d+1
	dc.b	_o,_o+1
	dc.b	-1
sr51:
	dc.b	$00
	dc.b	_r,_r+1
	dc.b	_i
	dc.b	_c,_c+1
	dc.b	_k,_k+1
	dc.b	0,0
	dc.b	_m,_m+1
	dc.b	_a,_a+1
	dc.b	_c,_c+1
	dc.b	_a,_a+1
	dc.b	_r,_r+1
	dc.b	_a,_a+1
	dc.b	_e,_e+1
	dc.b	_g,_g+1
	dc.b	-1
sr52:
	dc.b	$00
	dc.b	_l,_l+1
	dc.b	_o,_o+1
	dc.b	_c,_c+1
	dc.b	_k,_k+1
	dc.b	_y,_y+1
	dc.b	0,0
	dc.b	_p,_p+1
	dc.b	-1

sr53:
	dc.b	$05
	dc.b	_i-1
	dc.b	_n-1,_n
	dc.b	-1
sr54:
	dc.b	$05
	dc.b	_a-1,_a
	dc.b	_n-1,_n
	dc.b	_d-1,_d
	dc.b	-1
sr55:
	dc.b	$05
	dc.b	_m-1,_m
	dc.b	_i-1
	dc.b	_l-1,_l
	dc.b	_e-1,_e
	dc.b	_s-1,_s
	dc.b	0
	dc.b	dk-1
	dc.b	_t-1,_t
	dc.b	_a-1,_a
	dc.b	_i-1
	dc.b	_l-1,_l
	dc.b	_s-1,_s
	dc.b	dk-1
	dc.b	0
	dc.b	_p-1,_p
	dc.b	_r-1,_r
	dc.b	_o-1,_o
	dc.b	_w-1,_w
	dc.b	_e-1,_e
	dc.b	_r-1,_r
	dc.b	-1
sr57:
	dc.b	$05
	dc.b	_s-1,_s
	dc.b	_o-1,_o
	dc.b	_n-1,_n
	dc.b	_i-1
	dc.b	_c-1,_c
;	dc.b	0,0
;	dc.b	_t-1,_t
;	dc.b	_h-1,_h
;	dc.b	_e-1,_e
;	dc.b	0,0
;	dc.b	_h-1,_h
;	dc.b	_e-1,_e
;	dc.b	_d-1,_d
;	dc.b	_g-1,_g
;	dc.b	_e-1,_e
;	dc.b	_h-1,_h
;	dc.b	_o-1,_o
;	dc.b	_g-1,_g
	dc.b	-1

;;;	even
cg_credit:
	dc.w	$8040
	dc.b	$80
	dc.b	$04,$0a,$13,$03,$23,$04,$35,$1a,$44,$0c,$55,$1b,$67,$7c,$73,$01
	dc.b	$86
	dc.b	$03,$00,$13,$02,$27,$7d,$34,$0b,$45,$1c,$55,$1d,$65,$1e
	dc.b	$ff

	dc.b	$24,$92,$49,$d5,$e7,$d8,$8b,$0d,$18,$29,$44,$ee,$94,$fb,$5f,$4a
	dc.b	$80,$c4,$c7,$c5,$15,$0a,$b3,$41,$f7,$6b,$6b,$6b,$68,$bf,$6b,$d4
	dc.b	$18,$82,$08,$98,$89,$83,$04,$ba,$0d,$4f,$b4,$2b,$8c,$44,$49,$62
	dc.b	$2a,$15,$e9,$ea,$0c,$41,$ab,$3a,$b8,$20,$97,$41,$8d,$7d,$7d,$da
	dc.b	$24,$ed,$3f,$6b,$d4,$18,$80,$93,$04,$12,$e8,$31,$af,$af,$bb,$5b
	dc.b	$5b,$5b,$45,$fb,$3d,$39,$3e,$d2,$7f,$69,$3e,$19,$c8,$31,$3e,$ed
	dc.b	$6d,$6d,$7c,$05,$db,$18,$2b,$93,$93,$ed,$27,$f7,$2c,$9d,$f6,$85
	dc.b	$71,$88,$8f,$c1,$f0,$31,$15,$0a,$f4,$f5,$06,$20,$d5,$ce,$41,$f1
	dc.b	$6c,$57,$d8,$30,$4b,$34,$36,$b6,$be,$02,$ed,$8c,$0e,$cc,$1f,$01
	dc.b	$26,$e0,$35,$f4,$92,$4e,$7d,$34,$9f,$6b,$ac,$1b,$3a,$10,$31,$5e
	dc.b	$d7,$b6,$be,$22,$74,$31,$50,$d0,$77,$2e,$87,$c1,$b0,$7e,$02,$1d
	dc.b	$d2,$c1,$5c,$f8,$b5,$f7,$01,$5f,$13,$e4,$18,$25,$92,$4d,$0d,$a7
	dc.b	$da,$f1,$24,$f5,$f2,$72,$0c,$12,$e8,$6c,$10,$70,$1d,$7b,$5f,$6a
	dc.b	$e0,$24,$83,$be,$45,$a4,$f8,$41,$3b,$04,$3e,$1e,$98,$09,$3f,$39
	dc.b	$16,$95,$0a,$e3,$11,$12,$58,$8a,$85,$7a,$7a,$83,$10,$12,$60,$82
	dc.b	$5d,$06,$35,$f5,$f7,$68,$ed,$6d,$7c,$0e,$d8,$d2,$ab,$a0,$c4,$06
	dc.b	$08,$25,$d0,$7c,$39,$da,$15,$c6,$22,$3b,$5b,$4c,$45,$42,$bd,$3d
	dc.b	$41,$88,$0c,$1f,$04,$14,$28,$3f,$af,$ac,$31,$03,$ee,$d1,$da,$da
	dc.b	$2e,$d8,$d7,$a8,$31,$01,$81,$fd,$cf,$ac,$1b,$8b,$4a,$85,$71,$88
	dc.b	$98,$8a,$bd,$4b,$e7,$6b,$fe,$c2,$7f,$d8,$3e,$bb,$a0,$c4,$06,$08
	dc.b	$25,$d0,$63,$5f,$5f,$5d,$cb,$24,$9a,$f5,$7b,$57,$96,$49,$63,$e0
	dc.b	$ae,$4b,$24,$9a,$0c,$45,$42,$bd,$a5,$56,$49,$30,$41,$2e,$83,$1a
	dc.b	$52,$e2,$31,$34,$60,$88,$f9,$aa,$bf,$89,$82,$d1,$c5,$a5,$b0,$d5
	dc.b	$27,$d2,$69,$30,$68,$19,$dc,$15,$c2,$74,$1a,$25,$de,$86,$93,$15
	dc.b	$c6,$be,$26,$0c,$4c,$35,$82,$bb,$82,$ae,$86,$2c,$47,$6b,$e2,$97
	dc.b	$41,$8c,$0c,$57,$1a,$f8,$98,$d2,$24,$fa,$bb,$43,$16,$2c,$44,$e0
	dc.b	$f8,$2b,$af,$af,$8e,$e8,$62,$c5,$8b,$05,$77,$3b,$43,$16,$2c,$58
	dc.b	$2a,$df,$27,$22,$d2,$a1,$5c,$62,$27,$79,$c6,$34,$3e,$07,$ed,$7a
	dc.b	$86,$c1,$f8,$25,$d0,$7d,$7c,$8b,$41,$dd,$0a,$4d,$62,$3b,$51,$35
	dc.b	$2e,$83,$1a,$0c,$55,$c4,$d4,$47,$6b,$13,$54,$2a,$e8,$30,$c3,$10
	dc.b	$18,$20,$7f,$6b,$e9,$24,$92,$65,$e2,$3b,$47,$5d,$a5,$5c,$76,$75
	dc.b	$6d,$57,$2b,$b2,$ca,$f8,$3e,$0d,$a2,$4f,$5f,$0c,$04,$93,$71,$69
	dc.b	$50,$ae,$31,$13,$11,$50,$ae,$57,$34,$22,$a1,$5e,$9e,$a0,$c4,$10
	dc.b	$7c,$07,$e0,$82,$5d,$06,$a0,$c5,$b5,$96,$75,$78,$b6,$a0
;;;	even
