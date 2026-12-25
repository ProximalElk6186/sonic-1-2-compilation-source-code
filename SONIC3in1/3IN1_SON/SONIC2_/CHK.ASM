	ADDSYM
	DEBUG
	EXEOBJ
	OBJFILE	"chk.exe"


	ORG	$180

	movea.l	#$200,a0
	move.l	#$0fffff,d0
	moveq	#0,d1
.loop0:
	add.w	(a0)+,d1
	cmp.l	a0,d0
	bcc.s	.loop0

	nop
	nop
	nop
.jump:
	bra.s	.jump
