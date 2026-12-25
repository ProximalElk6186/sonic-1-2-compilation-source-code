	list off
	include	equ.lib
	include macro.lib
	list on

	public	rfill100,rfill200,rfill300,rfill400
	public	rfill500,rfill600,rfill700,rfill800
	public	vfill100,vfill200,vfill300,vfill400
	public	vfill500,vfill600,vfill700,vfill800
	public	vcopy100,vcopy200,vcopy300,vcopy400
	public	vcopy500,vcopy600,vcopy700,vcopy800
	public	rcopy100,rcopy200,rcopy300,rcopy400
	public	rcopy500,rcopy600,rcopy700,rcopy800
	public	rfill10,rfill20,rfill30,rfill40,rfill50,rfill60,rfill70,rfill80
	public	vfill10,vfill20,vfill30,vfill40,vfill50,vfill60,vfill70,vfill80
	public	vcopy10,vcopy20,vcopy30,vcopy40,vcopy50,vcopy60,vcopy70,vcopy80
	public	rcopy10,rcopy20,rcopy30,rcopy40,rcopy50,rcopy60,rcopy70,rcopy80

;-------------------------------------------------------
;	ＷＲＡＭのフィル　（ル－プを使用しないため高速）
;	  in	a1.l = フィルするＷＲＡＭのトップアドレス
;		d1.l = フィルするデ－タ
;	  break a1
;-------------------------------------------------------
rfill800:
	bsr.b	rfill700
	bra.b	rfill100
rfill700:
	bsr.b	rfill600
	bra.b	rfill100
rfill600:
	bsr.b	rfill500
	bra.b	rfill100
rfill500:
	bsr.b	rfill400
	bra.b	rfill100
rfill400:
	bsr.b	rfill300
	bra.b	rfill100
rfill300:
	bsr.b	rfill200
	bra.b	rfill100
rfill200:
	bsr.b	rfill100
	nop
rfill100:
	bsr.b	rfill80
	nop
rfill80:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill70:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill60:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill50:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill40:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill30:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill20:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
rfill10:
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	rts

;-------------------------------------------------------
;	ＶＲＡＭのフィル　（ル－プを使用しないため高速）
;	  in	a1.l = [vdp_data]のアドレス
;		d1.l = フィルするデ－タ
;-------------------------------------------------------
vfill800:
	bsr.b	vfill700
	bra.b	vfill100
vfill700:
	bsr.b	vfill600
	bra.b	vfill100
vfill600:
	bsr.b	vfill500
	bra.b	vfill100
vfill500:
	bsr.b	vfill400
	bra.b	vfill100
vfill400:
	bsr.b	vfill300
	bra.b	vfill100
vfill300:
	bsr.b	vfill200
	bra.b	vfill100
vfill200:
	bsr.b	vfill100
	nop
vfill100:
	bsr.b	vfill80
	nop
vfill80:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill70:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill60:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill50:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill40:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill30:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill20:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
vfill10:
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	move.l	d1,(a1)
	rts

;-------------------------------------------------------
;	ＷＲＡＭのコピ－　（ル－プを使用しないため高速）
;	  in	a1.l = ソ－スアドレス
;	  	a2.l = デスチネ－ションアドレス
;	  break a1,a2
;-------------------------------------------------------
rcopy800:
	bsr.b	rcopy700
	bra.b	rcopy100
rcopy700:
	bsr.b	rcopy600
	bra.b	rcopy100
rcopy600:
	bsr.b	rcopy500
	bra.b	rcopy100
rcopy500:
	bsr.b	rcopy400
	bra.b	rcopy100
rcopy400:
	bsr.b	rcopy300
	bra.b	rcopy100
rcopy300:
	bsr.b	rcopy200
	bra.b	rcopy100
rcopy200:
	bsr.b	rcopy100
	nop
rcopy100:
	bsr.b	rcopy80
	nop
rcopy80:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy70:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy60:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy50:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy40:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy30:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy20:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
rcopy10:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	rts

;-------------------------------------------------------
;	ＶＲＡＭのコピ－　（ル－プを使用しないため高速）
;	  in	a1.l = ソ－スアドレス
;	  	a2.l = [vdp_data]アドレス
;	  break a1
;-------------------------------------------------------
vcopy800:
	bsr.b	vcopy700
	bra.b	vcopy100
vcopy700:
	bsr.b	vcopy600
	bra.b	vcopy100
vcopy600:
	bsr.b	vcopy500
	bra.b	vcopy100
vcopy500:
	bsr.b	vcopy400
	bra.b	vcopy100
vcopy400:
	bsr.b	vcopy300
	bra.b	vcopy100
vcopy300:
	bsr.b	vcopy200
	bra.b	vcopy100
vcopy200:
	bsr.b	vcopy100
	nop
vcopy100:
	bsr.b	vcopy80
	nop
vcopy80:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy70:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy60:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy50:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy40:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy30:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy20:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
vcopy10:
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	rts

	end
