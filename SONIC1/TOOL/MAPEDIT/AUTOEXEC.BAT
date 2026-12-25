path a:\;a:\sys;a:\sys\ems;a:\zaxbin;a:\sys\drv;a:\msc\ctool;d:\
lu /B40
set include=a:\msc\include
set lib=a:\msc\lib
set tmp=a:\msc
set help=a:\sys
set profile=a:\sys
speed r0 4800 bits-8 stop-2 xon
prompt $p$g
verify on
cd \yama1
vz -z -Ew- -WD255 -GV1 -Bt32 -As13 -Sn- -SW3
chkdsk
copy a:\ddrive\*.* d:
