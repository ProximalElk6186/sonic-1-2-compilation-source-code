snasm68k /g /k /l /o c+,l+,ow+,os+ ringact.asm,obj\ringact.o
snlink /m /o$e4300 obj\ringact.o,ringact.cpe,ringact.sym,ringact.map
map2equ ringact.map ringact.equ
