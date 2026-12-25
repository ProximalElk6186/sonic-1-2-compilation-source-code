echo off
rem ----------------------------------------------------------
rem     Assemble-link batch program Ver1.0 (1988.12.23)
rem ----------------------------------------------------------

:start
if "%1"=="" goto help
if "%1"=="m" goto makeasm
if "%1"=="l" goto link
if "%1"=="f" goto groupfind
if "%1"=="c" goto ic
if "%1"=="b" goto ib
if "%1"=="s" goto is
if "%1"=="all" goto allasm
if "%1"=="data" goto batdata
if "%1"=="-" goto asmlink
if not exist %1.asm goto error
echo Now assemble... [ %1.asm ]
x68k -q %1
if ERRORLEVEL 1 goto end
:next
shift
if "%1"=="" goto link
goto start

:batdata
x68k -q %1
if ERRORLEVEL 1 goto end
l68 -c %1
del %1.obj
goto next

:makeasm
echo off
make -fedit.mkf
if ERRORLEVEL 1 goto end
goto next

:allasm
rem à»â∫Ç…Ç`ÇrÇlÉtÉ@ÉCÉãÇí«â¡ÇµÇƒÇ≠ÇæÇ≥Ç¢ÅB
echo on
for %%a in(main,action,disp,etc,io,option) do x68k -q %%a
echo off
goto next

:link
rem à»â∫Ç…ÇnÇaÇiÉtÉ@ÉCÉãÇí«â¡ÇµÇƒÇ≠ÇæÇ≥Ç¢ÅB
l68 -c main action disp etc io option -oedit -s
if ERRORLEVEL 1 goto end
cf -zb edit.sym edit.evt
del edit.sym
erx68k b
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

:is
erx68k s
goto end

:groupfind
shift
if "%1"=="" goto error1
for %%a in(main,action,disp,etc,io,option) do find "%1" %%a.asm
goto next

:error
echo Not exist... [ %1.asm ]
goto next

:error1
echo
echo Not find strings ...
goto next

:help
echo ----------------------------------------------------------
echo     Assemble-link batch program Ver1.0 (1988.4.9)
echo ----------------------------------------------------------
echo   Usage:
echo     al [file1] [file2] [3] [4] [5] [6] [7] [8] [9]
echo         file1 = all  ( all assemble )
echo               = m    ( make assemble )
echo               = f    ( string find )
echo               = l    ( link )
echo               = s    ( erx68k s )
echo               = d [filename] (data file make)

:end
