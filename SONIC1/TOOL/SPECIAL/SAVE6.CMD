echo kill
stop
let @1=mw(0ffab40)
let @2=@1*200h
let @2=@2-1
let @2=@2+0ff0000h
echo off
cput "SA MAPSP6.S28,0FF0000H,",@2,"\n"
sa mapsp6.s28,0ff0000,@2
r res
g
