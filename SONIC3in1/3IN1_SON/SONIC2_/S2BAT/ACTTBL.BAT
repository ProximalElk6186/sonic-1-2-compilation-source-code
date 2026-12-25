snasm68k /g /k /l /o c+,l+,ow+,os+ acttbl.asm,obj\acttbl.o
snlink /m /o$e6800 obj\acttbl.o,acttbl.cpe,acttbl.sym,acttbl.map
map2equ acttbl.map acttbl.equ
