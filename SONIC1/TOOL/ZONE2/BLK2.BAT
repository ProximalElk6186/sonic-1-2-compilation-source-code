copy d:zone2_*.
cmm <cmmkey2
x68k -q st2blk
l68 -c st2blk -s
del st2blk.obj
del st2blk.sym
x68k -q st2blk2
l68 -c st2blk2 -s
del st2blk2.obj
del st2blk2.sym
