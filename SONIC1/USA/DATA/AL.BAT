echo off
rem ----------------------------------------------------------
rem     Assemble-link batch program Ver1.0 (1989.7.14)
rem ----------------------------------------------------------

if "%1"=="" goto help
if "%1"=="all" goto allasm
if "%1"=="ALL" goto allasm
if "%1"=="l" goto link
if "%1"=="L" goto link
if "%1"=="-" goto asmlink

:start
if not exist %1.asm goto error
echo Now assemble... [ %1.asm ]
x68k -q %1 obj\%1
if ERRORLEVEL 1 goto end
:next
shift
if "%1"=="" goto link
goto start

:allasm
rem à»â∫Ç…Ç`ÇrÇlÉtÉ@ÉCÉãÇí«â¡ÇµÇƒÇ≠ÇæÇ≥Ç¢ÅB
echo on
x68k -q data0 obj\data0
x68k -q data1 obj\data1
x68k -q data2 obj\data2
x68k -q data3 obj\data3
x68k -q data4 obj\data4
x68k -q data5 obj\data5
x68k -q data6 obj\data6
echo off
goto end
goto link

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

:link
rem al.lnkÇ…ÇnÇaÇiÉtÉ@ÉCÉãÇí«â¡ÇµÇƒÇ≠ÇæÇ≥Ç¢ÅB
echo Now link....... [ data.lnk ]
l68 data
:link2
if ERRORLEVEL 1 goto end
cf -eb data.sym data.equ
del data.sym
copy data.s28 c:
copy data.equ c:
:end
