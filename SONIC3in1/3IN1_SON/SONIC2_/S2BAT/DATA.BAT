cd data
snasm68k /g /k /l /o c+,l+,ow+,os+ data.asm,obj\data.o
snlink /m /o$50000 obj\data.o,data.cpe,data.sym,data.map
map2equ data.map data.equ
copy data.cpe ..
copy data.sym ..
cd ..