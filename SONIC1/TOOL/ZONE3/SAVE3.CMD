echo kill
stop
let @1=mw(0ffab40)
let @2=@1*200h
let @2=@2-1
let @2=@2+0ff0200h
echo off
cput "SA MAP03,0FF0000H,",@2,"\n"
sa map03,0ff0000,@2
r res
g
