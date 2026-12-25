snasm68k /g /k /l /o c+,l+,ow+,os+ tbl.asm,obj\tbl.o
snlink /m /o$42d50 obj\tbl.o,tbl.cpe,tbl.sym,tbl.map
map2equ tbl.map tbl.equ
