:=======================================================:
:	    HEGZ.BAT  (Sound PCM Control Batch File)	:
:  			ORG. MDDR.SRC			:
:		'HEDGEHOG'				:
:		 for Mega Drive (68K)			:
:			Ver  1.1 / 1990.7.3		:
:				      By  Y.Makino	:
:=======================================================:

echo off

if "%1"=="a" goto asm
if "%1"=="A" goto asm
if "%1"=="h" goto hhh
if "%1"=="H" goto hhh
if "%1"=="z" goto ice
if "%1"=="Z" goto ice
if "%1"=="d" goto loaddrum
if "%1"=="D" goto loaddrum
if "%1"=="v" goto loadvoice
if "%1"=="V" goto loadvoice
if "%1"=="PRG" goto prg
if "%1"=="prg" goto prg
	goto usage

:asm
	make -f HEGZ.MKF pcm
	zsym HEGDR.SYM > HEGDRZ.SYM
	goto end
:hhh
	echo/
	echo ***************  HEGDR.HEX Å® HEGDR.HHH  ***************
	cf -d HEGDR.hex HEGDR.HHH
	echo/
	echo ***************  HEGVT.HEX Å® HEGVT.HHH  ***************
	cf -d HEGVT.hex HEGVT.HHH
	goto end
:ice
	ZICE HEGZZ.BAT -C A:\SYS\Z80\ZICEZ80
:	ICEZM
	goto end
:loaddrum
	icd_ldr HEGDR.hex
	goto end
:loadvoice
	icd_ldr HEGVT.hex
	goto end
:prg
	LNK HEGDR,HEGDT,HEGDR/N,/P:0
	LZ HEGDR
	goto end
:usage
	echo Usage: %0 [option]
	echo  [option]  A : PCM Control or Data Assemble & Link
	echo            H : Make HHH File
	echo            Z : ICE
	echo            D : Drum Hex File Send
	echo            V : Voice Hex File Send

:end
