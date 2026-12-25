echo off
if "%1"=="" goto end
echo/------------------------ %1.LNK をリンク中 ----------------------------

if not exist .\LINK\%1.lnk goto nofil

l68k .\LINK\%1.lnk>.\LINK\%1.lst
if errorlevel 1 goto error_dsp

copy .\COM\%1.sym .\COM\%1.org
cf -zb .\COM\%1.org .\COM\%1.sym
cf -eb .\COM\%1.org .\LIB\%1.lib
del .\COM\%1.org

REM 岩崎のＩＣＥが読み込めるようにファイル名を変更
DEL .\com\%1.S
REN .\com\%1.S28 *.S

del .\LINK\%1.lst
goto end

:nofil
echo ファイルが見つかりません。リンクファイル名を確認して下さい。
goto end

:error_dsp
echo リンク中にエラーが発生しました。LIST FILE → .\LINK\%1.LST
type .\LINK\%1.lst
:end
echo/------------------------ リンク終了 -----------------------------------------
