
	xdef	foxpat

foxpat:
	dc.w	foxsp000-foxpat
	dc.w	foxsp001-foxpat
	dc.w	foxsp002-foxpat
	dc.w	foxsp003-foxpat
	dc.w	foxsp004-foxpat
	dc.w	foxsp005-foxpat
	dc.w	foxsp006-foxpat
	dc.w	foxsp007-foxpat
	dc.w	foxsp008-foxpat
	dc.w	foxsp009-foxpat
	dc.w	foxsp010-foxpat
	dc.w	foxsp011-foxpat
	dc.w	foxsp012-foxpat
	dc.w	foxsp013-foxpat
	dc.w	foxsp014-foxpat
	dc.w	foxsp015-foxpat
	dc.w	foxsp016-foxpat
	dc.w	foxsp017-foxpat
	dc.w	foxsp018-foxpat
	dc.w	foxsp019-foxpat
	dc.w	foxsp020-foxpat
	dc.w	foxsp021-foxpat
	dc.w	foxsp022-foxpat
	dc.w	foxsp023-foxpat
	dc.w	foxsp024-foxpat
	dc.w	foxsp025-foxpat
	dc.w	foxsp026-foxpat
	dc.w	foxsp027-foxpat
	dc.w	foxsp028-foxpat
	dc.w	foxsp029-foxpat
	dc.w	foxsp030-foxpat
	dc.w	foxsp031-foxpat
	dc.w	foxsp032-foxpat
	dc.w	foxsp033-foxpat
	dc.w	foxsp034-foxpat
	dc.w	foxsp035-foxpat
	dc.w	foxsp036-foxpat
	dc.w	foxsp037-foxpat
	dc.w	foxsp038-foxpat
	dc.w	foxsp039-foxpat
	dc.w	foxsp040-foxpat
	dc.w	foxsp041-foxpat
	dc.w	foxsp042-foxpat
	dc.w	foxsp043-foxpat
	dc.w	foxsp044-foxpat
	dc.w	foxsp045-foxpat
	dc.w	foxsp046-foxpat
	dc.w	foxsp047-foxpat
	dc.w	foxsp048-foxpat
	dc.w	foxsp049-foxpat
	dc.w	foxsp050-foxpat
	dc.w	foxsp051-foxpat
	dc.w	foxsp052-foxpat
	dc.w	foxsp053-foxpat
	dc.w	foxsp054-foxpat
	dc.w	foxsp055-foxpat
	dc.w	foxsp056-foxpat
	dc.w	foxsp057-foxpat
	dc.w	foxsp058-foxpat
	dc.w	foxsp059-foxpat
	dc.w	foxsp060-foxpat
	dc.w	foxsp061-foxpat
	dc.w	foxsp062-foxpat
	dc.w	foxsp063-foxpat
	dc.w	foxsp064-foxpat
	dc.w	foxsp065-foxpat
	dc.w	foxsp066-foxpat
	dc.w	foxsp067-foxpat
	dc.w	foxsp068-foxpat
	dc.w	foxsp069-foxpat
	dc.w	foxsp070-foxpat
	dc.w	foxsp071-foxpat
	dc.w	foxsp072-foxpat
	dc.w	foxsp073-foxpat
	dc.w	foxsp074-foxpat
	dc.w	foxsp075-foxpat
	dc.w	foxsp076-foxpat
	dc.w	foxsp077-foxpat
	dc.w	foxsp078-foxpat
	dc.w	foxsp079-foxpat
	dc.w	foxsp080-foxpat
	dc.w	foxsp081-foxpat
	dc.w	foxsp082-foxpat
	dc.w	foxsp083-foxpat
	dc.w	foxsp084-foxpat
	dc.w	foxsp085-foxpat
	dc.w	foxsp086-foxpat
	dc.w	foxsp087-foxpat
	dc.w	foxsp088-foxpat
	dc.w	foxsp089-foxpat
	dc.w	foxsp090-foxpat
	dc.w	foxsp091-foxpat
	dc.w	foxsp092-foxpat
	dc.w	foxsp093-foxpat
	dc.w	foxsp094-foxpat
	dc.w	foxsp095-foxpat
	dc.w	foxsp096-foxpat
	dc.w	foxsp097-foxpat
	dc.w	foxsp098-foxpat
	dc.w	foxsp099-foxpat
	dc.w	foxsp100-foxpat
	dc.w	foxsp101-foxpat
	dc.w	foxsp102-foxpat
	dc.w	foxsp103-foxpat
	dc.w	foxsp104-foxpat
	dc.w	foxsp105-foxpat
	dc.w	foxsp106-foxpat
	dc.w	foxsp107-foxpat
	dc.w	foxsp108-foxpat
	dc.w	foxsp109-foxpat
	dc.w	foxsp110-foxpat
	dc.w	foxsp111-foxpat
	dc.w	foxsp112-foxpat
	dc.w	foxsp113-foxpat
	dc.w	foxsp114-foxpat
	dc.w	foxsp115-foxpat
	dc.w	foxsp116-foxpat
	dc.w	foxsp117-foxpat
	dc.w	foxsp118-foxpat
	dc.w	foxsp119-foxpat
	dc.w	foxsp120-foxpat
	dc.w	foxsp121-foxpat
	dc.w	foxsp122-foxpat
	dc.w	foxsp123-foxpat
	dc.w	foxsp124-foxpat
	dc.w	foxsp125-foxpat
	dc.w	foxsp126-foxpat
	dc.w	foxsp127-foxpat
	dc.w	foxsp128-foxpat
	dc.w	foxsp129-foxpat
	dc.w	foxsp130-foxpat
	dc.w	foxsp131-foxpat
	dc.w	foxsp132-foxpat
	dc.w	foxsp133-foxpat
	dc.w	foxsp134-foxpat
	dc.w	foxsp135-foxpat
	dc.w	foxsp136-foxpat
	dc.w	foxsp137-foxpat
	dc.w	foxsp138-foxpat

foxsp000:
	dc.b	00,$00

;
;	Map table
;
foxsp001:
; M01              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp002:
; M02              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp003:
; M03              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp004:
; M04              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp005:
; M05              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$f0+04

foxsp006:
; M06              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$f0+04

foxsp007:
; M07              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp008:
; M08              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0000,$f0+04
	spno	$00,$09,$0006,$f0+04

foxsp009:
; T01              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0000,$00-20

foxsp010:
; T02              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$f8-20

foxsp011:
; T03              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$f8-20

foxsp012:
; T04              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00,$09,$0000,$f8-20

foxsp013:
; T05              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$f8-20

;
;	Map table
;
foxsp014:
; M01              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-04,$09,$0000,$f0-00
	spno	$00-04,$0d,$0006,$f0-00
; T01              Hsize 024 Vsize 016
	spno	$f8+08-04,$09,$000e,$f4-18

foxsp015:
; M02              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0+03
	spno	$00-00,$0d,$0006,$f0-00
; T02              Hsize 024 Vsize 016
	spno	$f8+08,$09,$000e,$f4-16

foxsp016:
; M03              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f8-00
	spno	$00-00,$09,$0006,$f0+03
; T03              Hsize 024 Vsize 016
	spno	$f8+05,$09,$000c,$f4-16

foxsp017:
; M04              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0+02
	spno	$00-00,$09,$0006,$f0+02
; T04              Hsize 024 Vsize 016
	spno	$f8+05,$09,$000c,$f4-16+02

foxsp018:
; M05              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-04,$09,$0000,$f0-00
	spno	$00-04,$0d,$0006,$f0-00
; T01              Hsize 024 Vsize 016
	spno	$f8+08-04,$09,$000e,$f4-18

foxsp019:
; M06              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0+03
	spno	$00-00,$0d,$0006,$f0-00
; T02              Hsize 024 Vsize 016
	spno	$f8+08,$09,$000e,$f4-16

foxsp020:
; M07              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f8-00
	spno	$00-00,$09,$0006,$f0+01
; T03              Hsize 024 Vsize 016
	spno	$f8+05,$09,$000c,$f4-16

foxsp021:
; M08              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0+02
	spno	$00-00,$09,$0006,$f0+02
; T04              Hsize 024 Vsize 016
	spno	$f8+05,$09,$000c,$f4-16+02


;
;	Map table
;
foxsp022:
; M1_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-05,$01,$0000,$f8-05
	spno	$f8-05,$03,$0002,$f0-04
	spno	$f8-05,$0b,$0006,$f8-04

foxsp023:
; M2_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-01,$05,$0000,$f0+06
	spno	$f8-01,$0b,$0004,$e8+06
	spno	$00-02,$05,$0010,$00+06

foxsp024:
; M3_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-02,$05,$0000,$f0+08
	spno	$f8-02,$03,$0004,$e8+07
	spno	$f8-02,$0b,$0008,$f0+07

foxsp025:
; M4_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-05,$01,$0000,$f0+07
	spno	$f8-05,$0f,$0002,$e8+04
	spno	$00-05,$01,$0012,$08+04

foxsp026:
; M5_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-05,$01,$0000,$f8-05
	spno	$f8-05,$03,$0002,$f0-04
	spno	$f8-05,$0b,$0006,$f8-04

foxsp027:
; M6_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-01,$05,$0000,$f0+06
	spno	$f8-01,$0b,$0004,$e8+06
	spno	$00-01,$05,$0010,$00+06

foxsp028:
; M7_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-02,$05,$0000,$f0+08
	spno	$f8-02,$03,$0004,$e8+07
	spno	$f8-02,$0b,$0008,$f0+07

foxsp029:
; M8_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-05,$01,$0000,$f0+07
	spno	$f8-05,$0f,$0002,$e8+04
	spno	$08-05,$01,$0012,$08+04

;
;	Map table
;
foxsp030:
; M1_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-04
	spno	$f0-00,$07,$0008,$00-04
; T1_90R           Hsize 016 Vsize 032
	spno	$f0+22,$07,$0010,$f8+08-04

foxsp031:
; M2_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T2_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+08

foxsp032:
; M3_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T3_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+05

foxsp033:
; M4_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T4_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+05

foxsp034:
; M5_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-04
	spno	$f0-00,$07,$0008,$00-04
; T1_90R           Hsize 016 Vsize 032
	spno	$f0+22,$07,$0010,$f8+08-04

foxsp035:
; M6_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T2_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+08

foxsp036:
; M7_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T3_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+05

foxsp037:
; M8_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$07,$0000,$f0-00
	spno	$f0-00,$07,$0008,$00-00
; T4_90R           Hsize 016 Vsize 032
	spno	$f0+20,$07,$0010,$f8+05

;
;	Map table
;
foxsp038:
; M1_135R          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$00+04,$01,$0000,$e8+03
	spno	$f0+04,$0f,$0002,$f0+03

foxsp039:
; M2_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-06,$05,$0000,$f8-00
	spno	$00-06,$01,$0004,$f0-00
	spno	$f8-06,$0f,$0006,$f8-00

foxsp040:
; M3_135R          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$f8+01,$01,$0000,$e8+04
	spno	$f0+01,$0f,$0002,$f0+04

foxsp041:
; M4_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$00-04,$01,$0000,$f0-01
	spno	$e8-03,$01,$0002,$00-01
	spno	$f8-03,$0f,$0004,$f8-01

foxsp042:
; M5_135R          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$00+04,$01,$0000,$e8+03
	spno	$f0+04,$0f,$0002,$f0+03

foxsp043:
; M6_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-06,$01,$0000,$00-00
	spno	$00-06,$01,$0002,$f0-00
	spno	$f8-06,$0f,$0004,$f8-00

foxsp044:
; M7_135R          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$f8+01,$01,$0000,$e8+04
	spno	$f0+01,$0f,$0002,$f0+04

foxsp045:
; M8_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$01,$0000,$00-01
	spno	$00-04,$01,$0002,$f0-01
	spno	$f8-04,$0f,$0004,$f8-01

;
;	Map table
;
foxsp046:
; M01              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T01              Hsize 016 Vsize 032
	spno	$f0-00,$07,$0010,$f8-14

foxsp047:
; M02              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T02              Hsize 016 Vsize 032
	spno	$f8-00,$05,$0010,$f8-14

foxsp048:
; M01              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T03              Hsize 016 Vsize 032
	spno	$f8-00,$05,$0010,$f8-14

foxsp049:
; M02              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T02              Hsize 016 Vsize 032
	spno	$f8-00,$05,$1010,$f8-14

foxsp050:
; M01              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T04              Hsize 016 Vsize 032
	spno	$f0-00,$07,$0010,$f8-14

foxsp051:
; M02              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; T04              Hsize 016 Vsize 032
	spno	$f0-00,$07,$1810,$f8-16

;
;	Map table
;
foxsp052:
; M1_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$01,$0000,$f8+02
	spno	$f8-04,$0b,$0002,$f0-00
; T1_45R           Hsize 032 Vsize 032
	spno	$f0+14,$0b,$000e,$f8-16

foxsp053:
; M2_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$05,$0000,$f8-00
	spno	$f8-04,$0b,$0004,$f0-00
; T2_45R           Hsize 032 Vsize 032
	spno	$f0+20,$05,$0010,$00-17

foxsp054:
; M1_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$01,$0000,$f8+02
	spno	$f8-04,$0b,$0002,$f0-00
; T3_45R           Hsize 032 Vsize 032
	spno	$f0+20,$05,$000e,$00-17

foxsp055:
; M2_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$05,$0000,$f8-00
	spno	$f8-04,$0b,$0004,$f0-00
; T4_45R           Hsize 032 Vsize 032
	spno	$f0+20,$05,$0010,$00-17

foxsp056:
; M1_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$01,$0000,$f8+02
	spno	$f8-04,$0b,$0002,$f0-00
; T5_45R           Hsize 032 Vsize 032
	spno	$f0+12,$0b,$000e,$f8-14

foxsp057:
; M2_45R           Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$e8-04,$05,$0000,$f8-00
	spno	$f8-04,$0b,$0004,$f0-00
; T5_45R           Hsize 032 Vsize 032
	spno	$f0+07,$0b,$1810,$f8-14

;
;	Map table
;
foxsp058:
; M1_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0-00
	spno	$00-00,$0d,$0006,$f0-00
; T1_90R           Hsize 032 Vsize 016
	spno	$f8+14,$0d,$000e,$f0-00

foxsp059:
foxsp061:
; M2_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0-00
	spno	$00-00,$0d,$0006,$f0-00
; T3_90R           Hsize 032 Vsize 016
	spno	$f8+14,$05,$000e,$f8-00

foxsp060:
; M1_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0-00
	spno	$00-00,$0d,$0006,$f0-00
; T2_90R           Hsize 032 Vsize 016
	spno	$f8+14,$05,$000e,$f8-00

foxsp062:
; M1_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0-00
	spno	$00-00,$0d,$0006,$f0-00
; T4_90R           Hsize 032 Vsize 016
	spno	$f8+14,$0d,$000e,$f0-00

foxsp063:
; M2_90R           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0-00,$09,$0000,$f0-00
	spno	$00-00,$0d,$0006,$f0-00
; T4_90R           Hsize 032 Vsize 016
	spno	$f8+16,$0d,$180e,$f0-00

;
;	Map table
;
foxsp064:
; M1_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T1_45R           Hsize 032 Vsize 032
	spno	$f0+14,$0b,$0810,$f0+16

foxsp065:
; M2_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T2_45R           Hsize 032 Vsize 032
	spno	$f0+17,$05,$0810,$f0+20

foxsp066:
; M1_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T3_45R           Hsize 032 Vsize 032
	spno	$f0+17,$05,$0810,$f0+20

foxsp067:
; M2_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T4_45R           Hsize 032 Vsize 032
	spno	$f0+17,$05,$0810,$f0+20

foxsp068:
; M1_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T5_45R           Hsize 032 Vsize 032
	spno	$f0+12,$0b,$0810,$f0+14

foxsp069:
; M2_135R          Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8-00,$0b,$0000,$f0-04
	spno	$f8-00,$05,$000c,$08-04
; T5_45R           Hsize 032 Vsize 032
	spno	$f0+07,$0b,$1010,$f8+07

;
;	Map table
;
foxsp070:
; M_BOLL1          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0f,$0000,$f0-00

foxsp071:
; M_BOLL2          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0f,$0000,$f0-00

foxsp072:
; M_BOLL3          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0f,$0000,$f0-00

foxsp073:
; T01              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-24

foxsp074:
; T02              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-24

foxsp075:
; T03              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-24

foxsp076:
; T04              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-24

foxsp077:
; T1_45R           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+15,$09,$0000,$f4-19

foxsp078:
; T2_45R           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+15,$09,$0000,$f4-19

foxsp079:
; T3_45R           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+15,$09,$0000,$f4-19

foxsp080:
; T4_45R           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+15,$09,$0000,$f4-19

foxsp081:
; T1_90R           Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+28,$07,$0000,$f8-00

foxsp082:
; T2_90R           Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+28,$07,$0000,$f8-00

foxsp083:
; T3_90R           Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+28,$07,$0000,$f8-00

foxsp084:
; T4_90R           Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+28,$07,$0000,$f8-00

foxsp085:
; T1_135R          Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+23,$07,$0000,$f8+15

foxsp086:
; T2_135R          Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+23,$07,$0000,$f8+15

foxsp087:
; T3_135R          Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+23,$07,$0000,$f8+15

foxsp088:
; T4_135R          Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0+23,$07,$0000,$f8+15

;
;	Map table
;
foxsp089:
; M_EXIT1          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$e8-00,$05,$0000,$f8-00
	spno	$f8-00,$0b,$0004,$f0-00

foxsp090:
; M_EXIT2          Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$e8-00,$05,$0000,$f8-00
	spno	$f8-00,$0b,$0004,$f0-00

;
;	Map table
;
foxsp091:
; M_SIT1           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0b,$0000,$f8+01

;
;	Map table
;
foxsp092:
; DAMAGE           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0f,$0000,$f0-00

;
;	Map table
;
foxsp093:
; M_DIE            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00,$0f,$0000,$f0-00

;
;	Map table
;
foxsp094:
; M_FLY            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; M_FLY_T          Hsize 032 Vsize 016
	spno	$f8-20,$0d,$0010,$f0-06

foxsp095:
; M_FLY            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00,$0f,$0000,$f0-00
; M_FLY_T          Hsize 032 Vsize 016
	spno	$f8-20,$0d,$0810,$f0-06


;
;	Map table
;
foxsp096:
; M_SPIN1          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0+04-00,$0f,$0000,$f0-00-00

foxsp097:
; M_SPIN2          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0+04-00,$0f,$0000,$f0-00-00

foxsp098:
; M_SPIN3          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0+04-00,$0f,$0000,$f0-00-00

;
;	Map table
;
foxsp099:
; M_PUSH1          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f8-00-00
	spno	$00-00-00,$0d,$0006,$f0-00-00

foxsp100:
; M_PUSH2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f8-00-00
	spno	$00-00-00,$09,$0006,$f8-00-00

foxsp101:
; M_PUSH3          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f8-00-00
	spno	$00-00-00,$09,$0006,$f8-00-00

foxsp102:
; M_PUSH4          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f8-00-00
	spno	$00-00-00,$09,$0006,$f8-00-00

;
;	Map table
;
foxsp103:
; M_STOP1          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f0-00-00
	spno	$00-00-00,$0d,$0006,$f0-00-00

foxsp104:
; M_STOP2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f0-00-00
	spno	$00-00-00,$0d,$0006,$f0-00-00

;
;	Map table
;
foxsp105:
; M_BAL1           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8-00-00,$01,$0000,$f0-00-08
	spno	$f0-00-00,$0b,$0002,$f8-00-08

foxsp106:
; M_BAL2           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$09,$0000,$f8-00-08
	spno	$00-00-00,$0d,$0006,$f0-00-08

;
;	Map table
;
foxsp107:
; SUBELU           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00-00,$0f,$0000,$f0-00-00

;
;	Map table
;
foxsp108:
; M_TU1            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$0f,$0000,$ec-00-00
	spno	$f0-00-00,$03,$0010,$0c-00-00

foxsp109:
; M_TU2            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$0f,$0000,$ec-00-00
	spno	$f0-00-00,$03,$0010,$0c-00-00

;
;	Map table
;
foxsp110:
; M_D01            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f8-00-00,$05,$0000,$ec-00-00
	spno	$f0-00-00,$0b,$0004,$fc-00-00

foxsp111:
; M_D02            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$07,$0000,$f0-00-00
	spno	$f0-00-00,$07,$0800,$00-00-00

foxsp112:
; M_D01            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f8-00-00,$05,$0800,$04-00-00
	spno	$f0-00-00,$0b,$0804,$ec-00-00

foxsp113:
; M_D03            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$07,$0000,$f0-00-00
	spno	$f8-00-00,$05,$0008,$00-00-00

foxsp114:
; M_D03            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-00-00,$07,$0800,$00-00-00
	spno	$f8-00-00,$05,$0808,$f0-00-00

foxsp115:
; M2_D01           Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f8-00-00,$05,$0000,$ec-00-00
	spno	$f0-00-00,$0b,$0004,$fc-00-00

;
;	Map table
;
foxsp116:
; M_SUU            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-00-00,$0f,$0000,$f0-00-00

;
;	Map table
;
foxsp117:
; M_S1             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-08,$0b,$0000,$f0-00+01

foxsp118:
; M_S2             Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$e8-00-04,$05,$0000,$f8-00-00
	spno	$f8-00-04,$0b,$0004,$f0+01-00

foxsp119:
; M_S3             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06,$0b,$0000,$f0-00+02

foxsp120:
; M_S4             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-04,$0b,$0000,$f0-00-00

foxsp121:
; M_S5             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-05,$0b,$0000,$f0-00+02

foxsp122:
; M_S6             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06,$0b,$0000,$f0-00+02

foxsp123:
; M_S7             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06,$0b,$0000,$f0-00+02

foxsp124:
; M_S8             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-08,$0b,$0000,$f0-00+01

foxsp125:
; M_S9             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f0-00-03,$0b,$0000,$f0-00-00

foxsp126:
; M_S10            Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f0-00-04,$0b,$0000,$f0-00+01

foxsp127:
; M_S11            Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$f8-00-04,$09,$0000,$f0-00+03
	spno	$08-00-04,$05,$0006,$f0-00+03

foxsp128:
; M_S12            Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$f8-02-04,$07,$0000,$f0-00-00
	spno	$f0-00-04,$03,$0008,$00-00-00

	ifne	0
;
;	Map table
;
foxsp129:
; M_S1             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-08-01,$0b,$0000,$f0-00+01

foxsp130:
; M_S2             Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$e8-00-04+04,$05,$0000,$f8-00-00
	spno	$f8-00-04+04,$0b,$0004,$f0+01-00

foxsp131:
; M_S3             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06+10,$0b,$0000,$f0-00+02

foxsp132:
; M_S4             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-04+15,$0b,$0000,$f0-00-00

foxsp133:
; M_S5             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-05+30,$0b,$0000,$f0-00+02

foxsp134:
; M_S6             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06+30,$0b,$0000,$f0-00+02

foxsp135:
; M_S7             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-06+30,$0b,$0000,$f0-00+02

foxsp136:
; M_S8             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f8-00-08+25,$0b,$0000,$f0-00+01

foxsp137:
; M_S9             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f0-00-03+23,$0b,$0000,$f0-00-00

foxsp138:
; M_S10            Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f0-00-04+15,$0b,$0000,$f0-00+01

foxsp139:
; M_S11            Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$f8-00-04+00,$09,$0000,$f0-00+03
	spno	$08-00-04+00,$05,$0006,$f0-00+03

foxsp140:
; M_S12            Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$f8-02-04+00,$07,$0000,$f0-00-00
	spno	$f0-00-04+00,$03,$0008,$00-00-00

	endc

foxsp129:
; T01              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-20

foxsp130:
; T02              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-20

foxsp131:
; T03              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-20

foxsp132:
; T04              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8-00,$09,$0000,$f4-20

;
;	Map table
;
foxsp133:
; M_HANG1          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-08,$09,$0000,$f0+04
	spno	$00-08,$0d,$0006,$f0+04

foxsp134:
; M_HANG2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0-08,$09,$0000,$f0+04
	spno	$00-08,$0d,$0006,$f0+04

foxsp135:
; T01              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+05,$09,$0000,$f4-17

foxsp136:
; T02              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+05,$09,$0000,$f4-17

foxsp137:
; T03              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+05,$09,$0000,$f4-17

foxsp138:
; T04              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8+05,$09,$0000,$f4-17

