echo off
if "%1"=="" goto end

l68k %1.lnk>list.lnk
if errorlevel 1 goto error_dsp

copy .\com\%1.sym %1.org
cf -zb .\com\%1.org .\com\%1.sym
cf -eb .\com\%1.org .\com\%1.equ

copy .\com\%1.tsk %1.com

type list.lnk
del list.lnk
goto end

:error_dsp
echo/--------------------------[[ LINK ERROR ]]--------------------------------
type list.lnk
echo/--------------------------------------------------------------------------
:end
