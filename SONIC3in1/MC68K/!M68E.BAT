echo off
if "%1"=="" goto help

SET KAKUCYOU=%1
shift

:loop
if "%1"=="" goto end

echo ------------------ %1.ASM をアセンブル中… -----------------------------
if not exist %KAKUCYOU%%1.asm goto nofil

m68k -q %KAKUCYOU%%1 .\obj\%1>%1.lst
if errorlevel 1 goto error
del %1.lst>nul

:skip
shift
goto loop


:nofil
echo ファイルが見つかりません。ファイル名を確認して下さい。
goto skip


:error
echo アセンブル中にエラーが発生しました。 LIST FILE → %1.LST
goto skip


:help
echo 与えられたファイルをアセンブルします。拡張子は「.ASM」に固定です。
echo 例　　　Ａ：￥＞Ｍ６８　ＴＥＳＴ
echo example - a:＞ X68K file_1 file_2 file_3 ...
goto end


:end
echo ------------------ アセンブル終了 ----------------------------------------
