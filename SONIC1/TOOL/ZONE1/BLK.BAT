copy d:zone1_*
cmm <cmmkey
x68k -q st1blk
l68 -c st1blk -s
del st1blk.obj
del st1blk.sym
x68k -q st1blk2
l68 -c st1blk2 -s
del st1blk2.obj
del st1blk2.sym
