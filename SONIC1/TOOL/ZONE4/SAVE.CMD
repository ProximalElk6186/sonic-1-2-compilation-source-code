echo kill
stop
let @1=mw(0ffab40)
let @2=@1*200h
let @2=@2-1
let @2=@2+0ff0240h
echo off
cput "SA MAP04,0FF0000H,",@2,"\n"
sa map04,0ff0000,@2
r res
g
