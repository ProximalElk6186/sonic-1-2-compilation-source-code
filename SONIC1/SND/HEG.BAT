:=======================================================:
:	    HEG.BAT  (Sound Control Batch File)		:
:			ORG. MD11.BAT			:
:		'HEDGEHOG'				:
:		 for Mega Drive (68K)			:
:			Ver  1.1 / 1990.7.3		:
:				      By  Y.Makino	:
:=======================================================:

echo off

if "%1"=="A" goto asm
if "%1"=="a" goto asm
if "%1"=="B" goto bnk
if "%1"=="b" goto bnk
if "%1"=="va" goto voice
if "%1"=="VA" goto voice
if "%1"=="Z" goto ice
if "%1"=="z" goto ice

if "%1"=="BL" goto bnklnk
if "%1"=="bl" goto bnklnk
if "%1"=="LIB" goto lib
if "%1"=="lib" goto lib
if "%1"=="PRG" goto prg
if "%1"=="prg" goto prg
if "%1"=="BK" goto bkup
if "%1"=="bk" goto bkup

if "%1"=="c" goto loadcnt
if "%1"=="C" goto loadcnt
if "%1"=="S" goto loadsng
if "%1"=="s" goto loadsng
if "%1"=="SE" goto loadse
if "%1"=="se" goto loadse
if "%1"=="BS" goto loadbnk
if "%1"=="bs" goto loadbnk
if "%1"=="v" goto loadvoice
if "%1"=="V" goto loadvoice
if "%1"=="d" goto loadpcm
if "%1"=="D" goto loadpcm
if "%1"=="fm1" goto loadfm1
if "%1"=="FM1" goto loadfm1
if "%1"=="fm2" goto loadfm2
if "%1"=="FM2" goto loadfm2
if "%1"=="c2" goto loadcnt2
if "%1"=="C2" goto loadcnt2
if "%1"=="l" goto loadall
if "%1"=="L" goto loadall
	goto	usage

:asm
	make -f HEG.MKF song
	goto end
:voice
	make -f HEG.MKF voice
	goto end
:bnk
	make -f HEG.MKF bank
:bnklnk
	echo/
	echo ****************  Link → Bank S28 File Making  ****************
	l68 all
	echo *******************  Bank Event File Making  *******************
	cf -zb HEGBNK.sym HEGBNK.evt
:lib
	echo/
	echo ******************  Sound Address File Making  ******************
	grep -h -w sound HEGBNK.evt > temp
	grep -h pcm HEGBNK.evt >> temp
	sed -e s/HEGBNK.evt:" "// -e s/" "/\tequ\t/ temp > HEGSOUND.LIB
	del temp
	echo/
	echo/
	echo ****  HEGSOUND.LIB  ****
	type	HEGSOUND.lib
	goto end
:bkup
	echo/
	echo *******　バックアップのディスクをＢドライブへ入れて下さい　*******
	echo/
	pause
	ud -v *.asm B:\HEG
	ud -v *.lib B:\HEG
	ud -v *.lnk B:\HEG
	ud -v *.bat B:\HEG
	ud -v *.mkf B:\HEG
	ud -v *.def B:\HEG
	ud -v *.doc B:\HEG
	ud -v *.mac B:\HEG
	ud -v *.mcr B:\HEG
	ud -v *.cmd B:\HEG
	ud -v *.s   B:\HEG
	ud -v pcm\*.src B:\HEG\PCM
	ud -v pcm\*.bat B:\HEG\PCM
	ud -v pcm\*.mkf B:\HEG\PCM
	ud -v pcm\*.def B:\HEG\PCM
	ud -v pcm\*.mac B:\HEG\PCM
	ud -v pcm\*.mcr B:\HEG\PCM
	ud -v pcm\*.hhh B:\HEG\PCM
	goto end
:prg
	echo/
	echo ****************  HEGBNK.S28  *****************
	copy HEGBNK.ABS B:\HEGBNK.S28
	echo/
	echo ****************  HEGSOUND.LIB ****************
	copy HEGSOUND.LIB B:\
	echo/
	echo ******************  HEG.DOC  ******************
	copy HEG.DOC B:\
	goto end
:loadcnt
	icd_ldr HEGCNT.s28
	goto end
:loadsng
	icd_ldr HEGSNG.s28
	goto end
:loadse
	icd_ldr HEGSE.s28
	goto end
:loadbnk
	icd_ldr HEGBNK.s28
	goto end
:loadvoice
	icd_ldr HEGVDT.s28
	goto end
:loadpcm
	icd_ldr PCM\HEGDR.HEX
	goto end
:loadfm1
	icd_ldr FMDATA1.S28
	goto end
:loadfm2
	icd_ldr FMDATA2.S28
	goto end
:loadcnt2
	icd_ldr HEGCNT2.S28
	goto end
:loadall
	icd_ldr HEGCNT.S28
	icd_ldr HEGSNG.S28
	icd_ldr HEGSE.S28
	icd_ldr PCM\HEGDR.HEX
	goto end
:ice
	erx68k z
	goto end
:usage
	echo Usage: %0 [option]
	echo  [option]  A : Control,Song,S.E File Make ( Assemble & Link )
	echo            B : Bank File Make ( Assemble & Link )
	echo            V : Voice File Make ( Assemble & Link )
	echo            Z : ERX68K Z
	echo           BL : Bank File Make ( Link Only )
	echo          PRG : Copy HEGBNK.S28 HEGSOUND.LIB HEG.DOC HEGVDT.S28 → B Drive
	echo           BK : Back Up
	echo            C : Control File Send
	echo            S : Song File Send
	echo           SE : S.E. File Send
	echo           BS : Bank File Send
	echo           VS : Voice File Send

:end

