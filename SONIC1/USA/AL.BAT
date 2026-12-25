echo off
rem ----------------------------------------------------------
rem     Assemble-link batch program Ver1.0 (1989.7.14)
rem ----------------------------------------------------------

if "%1"=="" goto help
if "%1"=="all" goto allasm
if "%1"=="ALL" goto allasm
if "%1"=="d" goto dirasm
if "%1"=="D" goto dirasm
if "%1"=="l" goto llink
if "%1"=="L" goto llink
if "%1"=="-" goto asmlink

if exist h:main.obj goto start
copy obj\*.obj h:
:start
if "%1"=="data" goto data
if "%1"=="DATA" goto data
if "%1"=="tbl" goto tbl
if "%1"=="TBL" goto tbl
if "%1"=="acttbl" goto acttbl
if "%1"=="ACTTBL" goto acttbl
if not exist %1.asm goto error
echo Now assemble... [ %1.asm ]
x68k -q %1 h:%1
if ERRORLEVEL 1 goto end
:next
shift
if "%1"=="" goto hlink
goto start
:data
echo Now assemble... [ data.asm ]
x68k -q data\data h:data
echo Now link....... [ al.lnk ]
l68 al
if ERRORLEVEL 1 goto end
cf -zb h:ac.sym h:ac.evt
del h:ac.sym
rem erx68k sh
goto end

:tbl
echo Now assemble... [ tbl.asm ]
x68k -q tbl
if ERRORLEVEL 1 goto end
l68 -c tbl -s
if ERRORLEVEL 1 goto end
cf -eb tbl.sym tbl.equ
del tbl.obj
del tbl.sym
echo Now assemble... [ data.asm ]
x68k -q data\data h:data
echo Now link....... [ al.lnk ]
l68 al
if ERRORLEVEL 1 goto end
cf -zb h:ac.sym h:ac.evt
del h:ac.sym
rem erx68k bt
goto end

:acttbl
echo Now assemble... [ acttbl.asm ]
x68k -q acttbl
if ERRORLEVEL 1 goto end
l68 -c acttbl -s
if ERRORLEVEL 1 goto end
cf -eb acttbl.sym acttbl.equ
del acttbl.obj
del acttbl.sym
echo Now assemble... [ data.asm ]
x68k -q data\data h:data
echo Now link....... [ al.lnk ]
l68 al
if ERRORLEVEL 1 goto end
cf -zb h:ac.sym h:ac.evt
del h:ac.sym
rem erx68k bt
goto end

:allasm
rem à»â∫Ç…Ç`ÇrÇlÉtÉ@ÉCÉãÇí«â¡ÇµÇƒÇ≠ÇæÇ≥Ç¢ÅB
echo on
x68k -q main h:main
x68k -q int h:int
x68k -q io h:io
x68k -q color h:color
x68k -q etc h:etc
x68k -q logo h:logo
x68k -q adva h:adva
x68k -q game h:game
x68k -q spgame h:spgame
x68k -q cont h:cont
x68k -q ending h:ending
x68k -q enddemo h:enddemo
x68k -q scroll h:scroll
x68k -q scrchk h:scrchk
x68k -q hashi h:hashi
x68k -q buranko h:buranko
x68k -q thashi h:thashi
x68k -q shima h:shima
x68k -q ball h:ball
x68k -q break h:break
x68k -q bgspr h:bgspr
x68k -q switch h:switch
x68k -q door h:door
x68k -q buta h:buta
x68k -q friend h:friend
x68k -q kani h:kani
x68k -q hachi h:hachi
x68k -q ring h:ring
x68k -q item h:item
x68k -q advasp h:advasp
x68k -q fish h:fish
x68k -q mogura h:mogura
x68k -q yuka h:yuka
x68k -q ochi h:ochi
x68k -q turi h:turi
x68k -q switch2 h:switch2
x68k -q box h:box
x68k -q zone h:zone
x68k -q toge h:toge
x68k -q jyama h:jyama
x68k -q brkabe h:brkabe
x68k -q action h:action
x68k -q actset h:actset
x68k -q sjump h:sjump
x68k -q kamere h:kamere
x68k -q aruma h:aruma
x68k -q kageb h:kageb
x68k -q fire h:fire
x68k -q fblock h:fblock
x68k -q signal h:signal
x68k -q bobin h:bobin
x68k -q gole h:gole
x68k -q yogan h:yogan
x68k -q musi h:musi
x68k -q usa h:usa
x68k -q yado h:yado
x68k -q ridechk h:ridechk
x68k -q bryuka h:bryuka
x68k -q dai h:dai
x68k -q bat h:bat
x68k -q dai2 h:dai2
x68k -q tekyu h:tekyu
x68k -q fetama h:fetama
x68k -q elev h:elev
x68k -q pedal h:pedal
x68k -q step h:step
x68k -q etcspr h:etcspr
x68k -q fun h:fun
x68k -q sisoo h:sisoo
x68k -q brobo h:brobo
x68k -q uni h:uni
x68k -q yari h:yari
x68k -q dai3 h:dai3
x68k -q kazari h:kazari
x68k -q kassya h:kassya
x68k -q awa h:awa
x68k -q mizu h:mizu
x68k -q player h:player
x68k -q playsub h:playsub
x68k -q fcol h:fcol
x68k -q dircol h:dircol
x68k -q mawaru h:mawaru
x68k -q haguruma h:haguruma
x68k -q belt h:belt
x68k -q pata h:pata
x68k -q noko h:noko
x68k -q dai4 h:dai4
x68k -q yukae h:yukae
x68k -q ele h:ele
x68k -q beltc h:beltc
x68k -q yukai h:yukai
x68k -q shooter h:shooter
x68k -q imo h:imo
x68k -q save h:save
x68k -q bten h:bten
x68k -q staff h:staff
x68k -q boss1 h:boss1
x68k -q boss2 h:boss2
x68k -q boss3 h:boss3
x68k -q boss4 h:boss4
x68k -q boss5 h:boss5
x68k -q boss6 h:boss6
x68k -q boss7 h:boss7
x68k -q b7etc h:b7etc
x68k -q masin h:masin
x68k -q coli h:coli
x68k -q sprscr h:sprscr
x68k -q spact h:spact
x68k -q efect h:efect
x68k -q score h:score
x68k -q edit h:edit
x68k -q devtbl h:devtbl
goto data

:dirasm
dir *.asm
goto end

:asmlink
echo Now assemble... [ %2.asm ]
x68k -q %2
if ERRORLEVEL 1 goto end
l68 -c %2 -s
if ERRORLEVEL 1 goto end
cf -eb %2.sym %2.equ
del %2.obj
del %2.sym
goto end

:error
echo Not exist [ %1.asm ]
goto end

:help
echo   Usage:
echo     al [file1] [file2] [3] [4] [5] [6] [7] [8] [9]
echo         file1 = all ( all assemble )
echo               = d   ( asmfile dir )
echo               = l   ( only link )
goto end

:llink
echo Now link....... [ al.lnk ]
l68_88 al
if ERRORLEVEL 1 goto end
cf -zb h:ac.sym h:ac.evt
del h:ac.sym
rem erx68k bh
goto end

:hlink
echo Now link....... [ al.lnk ]
l68_88 al
if ERRORLEVEL 1 goto end
cf -zb h:ac.sym h:ac.evt
del h:ac.sym
rem erx68k bh

:end
