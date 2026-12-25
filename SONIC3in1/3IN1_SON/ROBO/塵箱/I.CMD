
ml ../../erx/erx68k2.mac
rem "--------- set up machine cycle ----------"
ems a=di
ems b=di
ems c=di
ems d=di
ems e=di
ems f=en
ems g=en
ems h=en
ems i=di
ems j=en

rem "--------- Memory mapping ----------------"
ma 0000000,0ffffff=no

rem "--------- game ROM area -----------------"
ma 0000000,00fffff=us

rem "--------- SRAM (backup RAM) area --------"
ma 0200000,023ffff=us

rem "--------- loader prog. area -------------"
rem ma 0700000,0723fff=rw

rem "--------- sound RAM ---------------"
ma 0a00000,0a01fff=us

rem "--------- YM2612 area -------------"
ma 0a04000,0a04fff=us

rem "--------- I/O area ----------------"
ma 0a10000,0a12fff=us

rem "--------- ext. I/O area -----------------"
ma 0a80000,0a8ffff=no
ma 0a82000,0a82fff=us

rem "--------- VDP port ----------------"
ma 0c00000,0c00fff=us

rem "--------- work RAM for development ------"
ma 0fc0000,0feffff=us

rem "--------- work RAM ----------------"
ma 0ff0000,0ffffff=us

e/n 0a82000=12

rem "--------- bus request to z80 --------"
e/n 0a11100=100

rem "--------- z80 reset kaijo ---------------"
e/n 0a11200=0 

rom
rem "--------- ROM Board read/write ---------------"
ma 0a130f0=us
e/n 0a130f0=0
f 0,0fffff,0ffff
l fix1_all.s28
l graphmd.s28
l puyomus.s28
l robo.s28
l puyo.s28

rem "--------- ROM Board read only ---------------"
e/n 0a130f0=3
ma 0a130f0=no

r res

rem "--------- delete all event point ------------"
ed *

l puyo.evt

rem "------- break if write to game ROM area ---------"
b 0xxxxx,mw
rem b 200
rem "--------- int. lvl_6 enable ---------------"
pi l6=en

