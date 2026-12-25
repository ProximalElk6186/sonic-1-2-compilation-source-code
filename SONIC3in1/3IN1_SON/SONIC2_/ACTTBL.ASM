;	ADDSYM
;	DEBUG
;	EXEOBJ
;	OBJFILE	"acttbl.exe"

	section	code

;	org	$e6800

	include	"actequ.lib"
*** yama ************************************************************************
	include	"y_equ.lib"
*********************************************************************************

	xdef	asettbl
asettbl:
	dc.w	asettbl000-asettbl,asettbl001-asettbl
	dc.w	asettbl010-asettbl,asettbl011-asettbl
	dc.w	asettbl020-asettbl,asettbl021-asettbl
	dc.w	asettbl030-asettbl,asettbl031-asettbl
	dc.w	asettbl040-asettbl,asettbl041-asettbl
	dc.w	asettbl050-asettbl,asettbl051-asettbl
	dc.w	asettbl060-asettbl,asettbl061-asettbl
	dc.w	asettbl070-asettbl,asettbl071-asettbl
	dc.w	asettbl080-asettbl,asettbl081-asettbl
	dc.w	asettbl090-asettbl,asettbl091-asettbl
	dc.w	asettbl0a0-asettbl,asettbl0a1-asettbl
	dc.w	asettbl0b0-asettbl,asettbl0b1-asettbl
	dc.w	asettbl0c0-asettbl,asettbl0c1-asettbl
	dc.w	asettbl0d0-asettbl,asettbl0d1-asettbl
	dc.w	asettbl0e0-asettbl,asettbl0e1-asettbl
	dc.w	asettbl0f0-asettbl,asettbl0f1-asettbl
	dc.w	asettbl100-asettbl,asettbl101-asettbl
;------------------------------------------------------------------------------
*	dc.w	xposi,yposi			$3fff,$07ff
*	dc.b	actno+setflag,userflag+hanten	$7f+$80,$3f+$c0
* setflag	$00 = nomal	$80 = flag check
* hanten	$00 = nomal	$40 = lr revers	$80 = ud revers	$c0 = allrevers
asetsize	equ	6

norv		equ	$0000		* no revers
lrrv		equ	$2000		* left&right revers
udrv		equ	$4000		* up&down revers
alrv		equ	$6000		* all revers
dual		equ	$1000		* dual mode
nflag		equ	$0000		* no flag
sflag		equ	$8000		* set flag

rollj		equ	$01
acoli		equ	$04
bcoli		equ	$08

nnaav		equ	$00
nnabv		equ	$08
nnbav		equ	$10
nnbbv		equ	$18
npaav		equ	$20
npabv		equ	$28
npbav		equ	$30
npbbv		equ	$38
pnaav		equ	$40
pnabv		equ	$48
pnbav		equ	$50
pnbbv		equ	$58
ppaav		equ	$60
ppabv		equ	$68
ppbav		equ	$70
ppbbv		equ	$78

nnaah		equ	$04
nnabh		equ	$0c
nnbah		equ	$14
nnbbh		equ	$1c
npaah		equ	$24
npabh		equ	$2c
npbah		equ	$34
npbbh		equ	$3c
pnaah		equ	$44
pnabh		equ	$4c
pnbah		equ	$54
pnbbh		equ	$5c
ppaah		equ	$64
ppabh		equ	$6c
ppbah		equ	$74
ppbbh		equ	$7c

;------------------------------------------------------------------------------
;end mark & next start mark
	dc.w	$ffff,$0000
	dc.b	$00,$00
;------------------------------------------------------------------------------
	include	"zone00act.lib"
*	include	"zone01act.lib"
*	include	"zone02act.lib"
*	include	"zone03act.lib"
	include	"zone04act.lib"
*	include	"zone05act.lib"
	include	"zone06act.lib"
	include	"zone07act.lib"
	include	"zone08act.lib"
*	include	"zone09act.lib"
	include	"zone0aact.lib"
	include	"zone0bact.lib"
	include	"zone0cact.lib"
	include	"zone0dact.lib"
	include	"zone0eact.lib"
	include	"zone0fact.lib"
	include	"zone10act.lib"
;------------------------------------------------------------------------------
asettbl010:
asettbl011:
asettbl020:
asettbl021:
asettbl030:
asettbl031:
asettbl090:
asettbl091:

;------------------------------------------------------------------------------
;end mark & next start mark
	dc.w	$ffff,$0000
	dc.b	$00,$00
;------------------------------------------------------------------------------
*	include	"ringact.lib"
;------------------------------------------------------------------------------
