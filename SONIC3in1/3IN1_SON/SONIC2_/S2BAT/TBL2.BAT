snasm68k /g /k /l /o c+,l+,ow+,os+ tbl2.asm,obj\tbl2.o
snlink /m /o$f0160 obj\tbl2.o,tbl2.cpe,tbl2.sym,tbl2.map
map2equ tbl2.map tbl2.equ
