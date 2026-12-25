echo off
cf -hb %1.abs %1_.bin
naka %1_ %1 %12
ren %1.bin %1.com
comtoexe %1.com
lzexe %1
dellze %1.exe %1.tbl %1.com
cf -bs1 %12.bin %1.s28 000000
cf -d %1.s28 %1.map
del %1_.bin
del %1.com
del %1.exe
del %12.bin
del %1.s28
