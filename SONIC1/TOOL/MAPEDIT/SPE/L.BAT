echo off
ren %1.bin %1.com
comtoexe %1.com
lzexe %1
dellze %1.exe %1.tbl %1.com
ren %1.com %1.bin
del %1.exe
del %1.old
