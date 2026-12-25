echo off
ma 0000000,0ffffff=no
ma 0000000,007ffff=us
ma 0a00000,0a01fff=us
ma 0a04000,0a04fff=us
ma 0a10000,0a11fff=us
ma 0c00000,0c00fff=us
ma 0ff0000,0ffffff=us
ems a=di
ems b=di
ems d=di
ems f=en
ems g=en
e/n 0a11100=100
e/n 0a11000=100
we
key 1="r res\n"
key 2="ed *.*\n"
key 3="l ac.evt\n"
key 4="h/d 100\n"
key 5="step 300\n"
key 6="intdi\n"
key 7="b *=off\n"
key 8="d 0ff"
key 9="g\n"
key 10="stop\n"
ed *.*
ld ac
l ac.evt
ldb -B010000 tbl.bin
ldb -B018000 data\data0.bin
ldb -B01c000 data\data1.bin
ldb -B027000 data\data2.bin
ldb -B029000 data\data3.bin
ldb -B038000 data\data4.bin
ldb -B048000 data\data8.bin
ldb -B060000 data\data9.bin
ldb -B074000 sound\sound.bin
wd
b mdiceret
r res
g
b 0XXXXX,mw
g
