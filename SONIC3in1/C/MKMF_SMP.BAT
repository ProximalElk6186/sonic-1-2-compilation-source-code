ECHO OFF
CLS
ECHO ウシ。
MAKE.EXE -f SYM.MKF
IF ERRORLEVEL=1 GOTO ER1
MAKE.EXE -f SIN.MKF
IF ERRORLEVEL=1 GOTO ER2
ECHO 心得。
IF NOT EXIST .\TSK\SIN.SYM GOTO ER0
COPY .\TSK\SIN.sym .\TSK\SIN.tmp
cf -ZB .\TSK\SIN.tmp .\TSK\SIN.sym
del .\TSK\SIN.tmp
GOTO ED
:ER0
ECHO サル。
GOTO ED
:ER1
ECHO シンボルファイルがだめでしゅ。
GOTO ED
:ER2
ECHO バンダイ。
GOTO ED


* SOURCE NAME
VECT
MAIN
SUB
SCROLL2
SCR_DAT
STATUS
GAME
GAME_TBL
STAGE_T
ST3_PRG
PLAYER
PLAYER_T
PL_T2
ENE_SUB
ENEMY
ENE_PRO
ENE_TBL
ENE_TBL2
ST2_TBL
ENEMY_T
OBJECT
OBJ_PRO
OBJ_TBL
ITEM
ITEM_TBL
OBJECT_T
ETC_T
HIT_CHK
PLAYER_M
ENEMY_M
ETC_M
OBJECT_M
TITLE
DEMO
ENDING
OVER
SEGALOGO
CARDDISP
VOICE
EYECATCH
KAIWA
ZOUSAN
MINIGAME
JANKEN
KYUSHOKU
SUIKA
HATA
SHABON
SIRI
SUIE
NININ
OMEKASI
SYM
SYM2

* OUTPUT NAME
SIN


.SHELLCMD : echo echo/ del copy cd
OBJS	=	\
		obj\VECT.obj\
		obj\MAIN.obj\
		obj\SUB.obj\
		obj\SCROLL2.obj\
		obj\SCR_DAT.obj\
		obj\STATUS.obj\
		obj\GAME.obj\
		obj\GAME_TBL.obj\
		obj\STAGE_T.obj\
		obj\ST3_PRG.obj\
		obj\PLAYER.obj\
		obj\PLAYER_T.obj\
		obj\PL_T2.obj\
		obj\ENE_SUB.obj\
		obj\ENEMY.obj\
		obj\ENE_PRO.obj\
		obj\ENE_TBL.obj\
		obj\ENE_TBL2.obj\
		obj\ST2_TBL.obj\
		obj\ENEMY_T.obj\
		obj\OBJECT.obj\
		obj\OBJ_PRO.obj\
		obj\OBJ_TBL.obj\
		obj\ITEM.obj\
		obj\ITEM_TBL.obj\
		obj\OBJECT_T.obj\
		obj\ETC_T.obj\
		obj\HIT_CHK.obj\
		obj\PLAYER_M.obj\
		obj\ENEMY_M.obj\
		obj\ETC_M.obj\
		obj\OBJECT_M.obj\
		obj\TITLE.obj\
		obj\DEMO.obj\
		obj\ENDING.obj\
		obj\OVER.obj\
		obj\SEGALOGO.obj\
		obj\CARDDISP.obj\
		obj\VOICE.obj\
		obj\EYECATCH.obj\
		obj\KAIWA.obj\
		obj\ZOUSAN.obj\
		obj\MINIGAME.obj\
		obj\JANKEN.obj\
		obj\KYUSHOKU.obj\
		obj\SUIKA.obj\
		obj\HATA.obj\
		obj\SHABON.obj\
		obj\SIRI.obj\
		obj\SUIE.obj\
		obj\NININ.obj\
		obj\OMEKASI.obj\
		obj\SYM.obj\
		obj\SYM2.obj\

tsk\SIN.com : $(OBJS)
	@echo/
	@echo SIN.COM をリンク中です
	@echo .\obj\VECT>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\MAIN>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SUB>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SCROLL2>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SCR_DAT>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\STATUS>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\GAME>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\GAME_TBL>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\STAGE_T>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ST3_PRG>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\PLAYER>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\PLAYER_T>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\PL_T2>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENE_SUB>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENEMY>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENE_PRO>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENE_TBL>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENE_TBL2>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ST2_TBL>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENEMY_T>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OBJECT>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OBJ_PRO>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OBJ_TBL>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ITEM>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ITEM_TBL>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OBJECT_T>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ETC_T>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\HIT_CHK>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\PLAYER_M>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENEMY_M>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ETC_M>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OBJECT_M>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\TITLE>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\DEMO>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ENDING>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OVER>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SEGALOGO>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\CARDDISP>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\VOICE>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\EYECATCH>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\KAIWA>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\ZOUSAN>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\MINIGAME>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\JANKEN>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\KYUSHOKU>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SUIKA>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\HATA>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SHABON>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SIRI>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SUIE>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\NININ>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\OMEKASI>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SYM>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\obj\SYM2>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo .\tsk\SIN.com>>A:\TEMP\lnk.tmp
	@echo _>>A:\TEMP\lnk.tmp
	@echo SX>>A:\TEMP\lnk.tmp
	@echo/ >>A:\TEMP\lnk.tmp
	@echo A:>>A:\TEMP\lnk.tmp
	@l68k A:\TEMP\lnk.tmp
	@del A:\TEMP\lnk.tmp
	@echo 終了しました

obj\VECT.obj : VECT.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\MAIN.obj : MAIN.asm \
		EQU.ASS \
		MACRO.MAC \
		ICD_BLK4.PRG \
		SUB_EXT.ASM \
		MINIGAME.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SUB.obj : SUB.asm \
		EQU.ASS \
		MACRO.MAC \
		PAD.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SCROLL2.obj : SCROLL2.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SCR_DAT.obj : SCR_DAT.asm \
		EQU.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\STATUS.obj : STATUS.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\GAME.obj : GAME.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\GAME_TBL.obj : GAME_TBL.asm \
		EQU.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\STAGE_T.obj : STAGE_T.asm \
		EQU.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ST3_PRG.obj : ST3_PRG.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\PLAYER.obj : PLAYER.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \
		PL_INI_T.ASM \
		PL_SHOT.INC \
		SIRO.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\PLAYER_T.obj : PLAYER_T.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\PL_T2.obj : PL_T2.asm \
		PL_STAT.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENE_SUB.obj : ENE_SUB.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENEMY.obj : ENEMY.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENE_PRO.obj : ENE_PRO.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENE_TBL.obj : ENE_TBL.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENE_TBL2.obj : ENE_TBL2.asm \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ST2_TBL.obj : ST2_TBL.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENEMY_T.obj : ENEMY_T.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OBJECT.obj : OBJECT.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OBJ_PRO.obj : OBJ_PRO.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OBJ_TBL.obj : OBJ_TBL.asm \
		EQU.ASS \
		MACRO.MAC \
		OBJECT_M.DEF \
		OBJ_PRO.DEF \
		ST4_OBJ.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ITEM.obj : ITEM.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ITEM_TBL.obj : ITEM_TBL.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OBJECT_T.obj : OBJECT_T.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ETC_T.obj : ETC_T.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\HIT_CHK.obj : HIT_CHK.asm \
		EQU.ASS \
		MACRO.MAC \
		SUB_EXT.ASM \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\PLAYER_M.obj : PLAYER_M.asm \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENEMY_M.obj : ENEMY_M.asm \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ETC_M.obj : ETC_M.asm \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OBJECT_M.obj : OBJECT_M.asm \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\TITLE.obj : TITLE.asm \
		EQU.ASS \
		MACRO.MAC \
		EXTERN.ASS \
		MINIGAME.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\DEMO.obj : DEMO.asm \
		EQU.ASS \
		EXTERN.ASS \
		DEMODAT1.INC \
		DEMODAT3.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ENDING.obj : ENDING.asm \
		EQU.ASS \
		EXTERN.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OVER.obj : OVER.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SEGALOGO.obj : SEGALOGO.asm \
		EQU.ASS \
		MACRO.MAC \
		EXTERN.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\CARDDISP.obj : CARDDISP.asm \
		EQU.ASS \
		EXTERN.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\VOICE.obj : VOICE.asm \
		EQU.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\EYECATCH.obj : EYECATCH.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \
		HOI0.CMP \
		JYA0.CMP \
		O0.CMP \
		OO0.CMP \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\KAIWA.obj : KAIWA.asm \
		EQU.ASS \
		EXTERN.ASS \
		MACRO.MAC \
		KAIWA.ASS \
		KAIWA.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\ZOUSAN.obj : ZOUSAN.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \
		ZOUSAN.CG \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\MINIGAME.obj : MINIGAME.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\JANKEN.obj : JANKEN.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\KYUSHOKU.obj : KYUSHOKU.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SUIKA.obj : SUIKA.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\HATA.obj : HATA.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \
		HATA_TBL.INC \
		HATA_MES.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SHABON.obj : SHABON.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SIRI.obj : SIRI.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \
		SIRI_TBL.INC \
		SIRI_MES.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SUIE.obj : SUIE.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \
		SUIE_TBL.INC \
		SUIE_MES.INC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\NININ.obj : NININ.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\OMEKASI.obj : OMEKASI.asm \
		EQU.ASS \
		EXTERN.ASS \
		MINIGAME.ASS \
		MACRO.MAC \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SYM.obj : SYM.asm \
		A:\M5\SHINCHAN\EQU.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました

obj\SYM2.obj : SYM2.asm \
		SIN2.ASS \

	@echo/
	@echo $(*F).ASM をアセンブル中です
	@x68k $(*F) A:\TEMP\$(*F) -ed
	@copy A:\TEMP\$(*F).obj obj\$(*F).obj>nul
	@del A:\TEMP\$(*F).obj>nul
	@del A:\TEMP\$(*F).lst>nul
	@echo 終了しました



:ED
ECHO ON
