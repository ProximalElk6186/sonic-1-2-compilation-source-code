
;-----------------------------------------------------------------------
;	Decompact
;	Parameters:	D1 - current bits (0 initially)
;			D2 - bit count (0 initially)
;			A0 - bit stream source
;			A1 - byte stream source
;			A2 - destination
;			A3 - destination boundary
;
;	Returns:	D0 - quit code (-1 = 2K/4K bndry,
;					 0 = no more data
;					 1 = dest. bndry reached/exceeded)
;			D1 - current bits				*** MUST BE SAVED ***
;			D2 - bit count					*** MUST BE SAVED ***
;			A0 - current position in bit stream (+1)	*** MUST BE SAVED ***
;			A1 - current position in byte stream  		*** MUST BE SAVED ***
;	Synopsis:
;			First time Decompact is called with new data:
;				Step 1.	Set A0 to beginning of compressed data
;				Step 2.	Set A1 to beginning of byte stream. ie:
;					move.w	(a0)+,d0
;					lea	0(a0,d0.w0,a1
;				Step 3.	If you want to set an artificial limit on
;					how much is decompacted (ie limited buffer
;					size) set A3 to the value of A2 plus
;					the limit. ie:
;						movea.l	a2,a3
;						adda.l	#limit,a3
;					otherwise set A3 to value of A2 + $4100 or more.
;				Step 4.	Load D1 & D2 with 0
;				Step 5.	Call Decompact
;
;			All subsequent Decompact calls same data:
;				Step 1.	Restore A0 to its last position
;				Step 2.	Restore A1 to its last position
;				Step 3.	Set A2 as in Step 3 above
;				Step 4.	Set A3 as in Step 3 above
;				Step 5.	Restore D1 to previously returned value
;				Step 6.	Restore D2 to previously returned value
;				Step 7.	Call Decompact
;			NOTE:	I do not save or restore any registers.  That is left
;				to you.  It will save me about 200 cycles to not do it.
;
;	by Scott Chandler
;

DONE	equ	0
SHUFFLE	equ	-1
BARRIER	equ	1


Decompact
	moveq	#0,d0			;clear general counter
	move.w	#$7ff,d4		;mask
	moveq	#0,d5			;clear near offset
	moveq	#0,d6			;clear far/long offset
	move.w	a3,d7			;transfer boundry value to d7

	subq	#1,d2
	beq	.m1
	subq	#1,d2
	beq	.m2
	subq	#1,d2
	beq	.m3
	subq	#1,d2
	beq	.m4
	subq	#1,d2
	beq	.m5
	subq	#1,d2
	beq	.m6
	subq	#1,d2
	beq	.m7

;============================ M O D U L E   8 =================================

.m8					;8 bits left
	move.b	(a0)+,d1		;load first 8 bits
	add.b	d1,d1			;check bit		*** 7
	bcs.s	.dolone_m8		;'1' do lone byte
	
.chknear_m8
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 6
	bcs.s	.offset11_m8		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 5
	bcc.s	.do2near_m8		;'0'

	move.b	(a6)+,(a2)+
.do2near_m8
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd5_m8
	
	bra	.m5

.offset11_m8
	lsl.w	#3,d1			;			*** 3
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 2
	bcs.s	.chklong_m8		;'1x'
	add.b	d1,d1			;check bit		*** 1
	bcs.s	.do4far_m8		;'01'
	bra.s	.do3far_m8		;'00'
.chklong_m8
	add.b	d1,d1			;check bit		*** 1
	bcc.s	.do5far_m8		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m8
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m8		;the mimimum is 6
.loop_m8
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m8
.do5far_m8
	move.b	(a6)+,(a2)+
.do4far_m8
	move.b	(a6)+,(a2)+
.do3far_m8
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd1_m8

	bra	.m1

.quit_m8
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m8
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts
.bnd5_m8
	move.w	#BARRIER,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts
.bnd1_m8
	move.w	#BARRIER,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts

.dolone_m8
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   7 =================================

.m7					;7 bits left
	add.b	d1,d1			;check bit		*** 6
	bcs.s	.dolone_m7		;'1' do lone byte
	
.chknear_m7
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 5
	bcs.s	.offset11_m7		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 4
	bcc.s	.do2near_m7		;'0'

	move.b	(a6)+,(a2)+
.do2near_m7
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd4_m7
	
	bra	.m4

.offset11_m7
	lsl.w	#3,d1			;			*** 2
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 1
	bcs.s	.chklong_m7		;'1x'
	add.b	d1,d1			;check bit		*** 0
	bcs.s	.do4far_m7		;'01'
	bra.s	.do3far_m7		;'00'
.chklong_m7
	add.b	d1,d1			;check bit		*** 0
	bcc.s	.do5far_m7		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m7
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m7		;the mimimum is 6
.loop_m7
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m7
.do5far_m7
	move.b	(a6)+,(a2)+
.do4far_m7
	move.b	(a6)+,(a2)+
.do3far_m7
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd0_m7

	bra	.m8

.quit_m7
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m7
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#0,d2			;set bits left
	rts
.bnd4_m7
	move.w	#BARRIER,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts
.bnd0_m7
	move.w	#BARRIER,d0		;set exit code
	moveq	#0,d2			;set bits left
	rts

.dolone_m7
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   6 =================================

.m6					;6 bits left
	add.b	d1,d1			;check bit		*** 5
	bcs.s	.dolone_m6		;'1' do lone byte
	
.chknear_m6
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 4
	bcs.s	.offset11_m6		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 3
	bcc.s	.do2near_m6		;'0'

	move.b	(a6)+,(a2)+
.do2near_m6
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd3_m6
	
	bra	.m3

.offset11_m6
	lsl.w	#3,d1			;			*** 1
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 0
	bcs.s	.chklong_m6		;'1x'
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.b	d1,d1			;check bit		*** 7
	bcs.s	.do4far_m6		;'01'
	bra.s	.do3far_m6		;'00'
.chklong_m6
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.b	d1,d1			;check bit		*** 7
	bcc.s	.do5far_m6		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m6
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m6		;the mimimum is 6
.loop_m6
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m6
.do5far_m6
	move.b	(a6)+,(a2)+
.do4far_m6
	move.b	(a6)+,(a2)+
.do3far_m6
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd7_m6

	bra	.m7

.quit_m6
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m6
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts
.bnd3_m6
	move.w	#BARRIER,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts
.bnd7_m6
	move.w	#BARRIER,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts

.dolone_m6
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   5 =================================

.m5					;5 bits left
	add.b	d1,d1			;check bit		*** 4
	bcs.s	.dolone_m5		;'1' do lone byte
	
.chknear_m5
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 3
	bcs.s	.offset11_m5		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 2
	bcc.s	.do2near_m5		;'0'

	move.b	(a6)+,(a2)+
.do2near_m5
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd2_m5
	
	bra	.m2

.offset11_m5
	lsl.w	#3,d1			;			*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 7
	bcs.s	.chklong_m5		;'1x'
	add.b	d1,d1			;check bit		*** 6
	bcs.s	.do4far_m5		;'01'
	bra.s	.do3far_m5		;'00'
.chklong_m5
	add.b	d1,d1			;check bit		*** 6
	bcc.s	.do5far_m5		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m5
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m5		;the mimimum is 6
.loop_m5
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m5
.do5far_m5
	move.b	(a6)+,(a2)+
.do4far_m5
	move.b	(a6)+,(a2)+
.do3far_m5
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd6_m5

	bra	.m6

.quit_m5
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m5
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts
.bnd2_m5
	move.w	#BARRIER,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts
.bnd6_m5
	move.w	#BARRIER,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts

.dolone_m5
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   4 =================================

.m4					;4 bits left
	add.b	d1,d1			;check bit		*** 3
	bcs.s	.dolone_m4		;'1' do lone byte
	
.chknear_m4
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 2
	bcs.s	.offset11_m4		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 1
	bcc.s	.do2near_m4		;'0'

	move.b	(a6)+,(a2)+
.do2near_m4
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd1_m4
	
	bra	.m1

.offset11_m4
	lsl.w	#2,d1			;			*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.w	d1,d1			;shift 1		*** 7
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 6
	bcs.s	.chklong_m4		;'1x'
	add.b	d1,d1			;check bit		*** 5
	bcs.s	.do4far_m4		;'01'
	bra.s	.do3far_m4		;'00'
.chklong_m4
	add.b	d1,d1			;check bit		*** 5
	bcc.s	.do5far_m4		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m4
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m4		;the mimimum is 6
.loop_m4
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m4
.do5far_m4
	move.b	(a6)+,(a2)+
.do4far_m4
	move.b	(a6)+,(a2)+
.do3far_m4
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd5_m4

	bra	.m5

.quit_m4
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m4
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts
.bnd1_m4
	move.w	#BARRIER,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts
.bnd5_m4
	move.w	#BARRIER,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts

.dolone_m4
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   3 =================================

.m3					;3 bits left
	add.b	d1,d1			;check bit		*** 2
	bcs.s	.dolone_m3		;'1' do lone byte
	
.chknear_m3
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 1
	bcs.s	.offset11_m3		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 0
	bcc.s	.do2near_m3		;'0'

	move.b	(a6)+,(a2)+
.do2near_m3
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd0_m3
	
	bra	.m8

.offset11_m3
	add.w	d1,d1			;shift once		*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	lsl.w	#2,d1			;			*** 6
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 5
	bcs.s	.chklong_m3		;'1x'
	add.b	d1,d1			;check bit		*** 4
	bcs.s	.do4far_m3		;'01'
	bra.s	.do3far_m3		;'00'
.chklong_m3
	add.b	d1,d1			;check bit		*** 4
	bcc.s	.do5far_m3		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m3
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m3		;the mimimum is 6
.loop_m3
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m3
.do5far_m3
	move.b	(a6)+,(a2)+
.do4far_m3
	move.b	(a6)+,(a2)+
.do3far_m3
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd4_m3

	bra	.m4

.quit_m3
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m3
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts
.bnd0_m3
	move.w	#BARRIER,d0		;set exit code
	moveq	#8,d2			;set bits left
	rts
.bnd4_m3
	move.w	#BARRIER,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts

.dolone_m3
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   2 =================================

.m2					;2 bits left
	add.b	d1,d1			;check bit		*** 1
	bcs.s	.dolone_m2		;'1' do lone byte
	
.chknear_m2
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 0
	bcs.s	.offset11_m2		;'01' get 11 bit offset
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 7
	bcc.s	.do2near_m2		;'0'

	move.b	(a6)+,(a2)+
.do2near_m2
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd7_m2
	
	bra	.m7

.offset11_m2
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	lsl.w	#3,d1			;			*** 5
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 4
	bcs.s	.chklong_m2		;'1x'
	add.b	d1,d1			;check bit		*** 3
	bcs.s	.do4far_m2		;'01'
	bra.s	.do3far_m2		;'00'
.chklong_m2
	add.b	d1,d1			;check bit		*** 3
	bcc.s	.do5far_m2		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m2
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m2		;the mimimum is 6
.loop_m2
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m2
.do5far_m2
	move.b	(a6)+,(a2)+
.do4far_m2
	move.b	(a6)+,(a2)+
.do3far_m2
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd3_m2

	bra	.m3

.quit_m2
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m2
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts
.bnd7_m2
	move.w	#BARRIER,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts
.bnd3_m2
	move.w	#BARRIER,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts

.dolone_m2
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   1 =================================

.m1					;1 bits left
	add.b	d1,d1			;check bit 		*** 0
	bcs.s	.dolone_m1		;'1' do lone byte
	
.chknear_m1
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 7
	bcs.s	.offset11_m1		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 6
	bcc.s	.do2near_m1		;'0'

	move.b	(a6)+,(a2)+
.do2near_m1
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd6_m1
	
	bra	.m6

.offset11_m1
	lsl.w	#3,d1			;			*** 4
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 3
	bcs.s	.chklong_m1		;'1x'
	add.b	d1,d1			;check bit		*** 2
	bcs.s	.do4far_m1		;'01'
	bra.s	.do3far_m1		;'00'
.chklong_m1
	add.b	d1,d1			;check bit		*** 2
	bcc.s	.do5far_m1		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	.quit_m1
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	.shuffle_m1		;the mimimum is 6
.loop_m1
	move.b	(a6)+,(a2)+
	dbra	d0,.loop_m1
.do5far_m1
	move.b	(a6)+,(a2)+
.do4far_m1
	move.b	(a6)+,(a2)+
.do3far_m1
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	.bnd2_m1

	bra	.m2

.quit_m1
	move.w	#DONE,d0		;set exit code
	rts
.shuffle_m1
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts
.bnd6_m1
	move.w	#BARRIER,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts
.bnd2_m1
	move.w	#BARRIER,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts

.dolone_m1
	move.b	(a1)+,(a2)+		;move a single byte
	bra	.m8


