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
key 3="l h:ac.evt\n"
key 4="h/d 100\n"
key 5="step 300\n"
key 6="intdi\n"
key 7="b *=off\n"
key 8="d 0ff"
key 9="g\n"
key 10="stop\n"
ed *.*
ld h:ac
l h:ac.evt
ld tbl
ld acttbl
ld data\data
ld sound\hegbnk
wd
b mdiceret
r res
g
b 0XXXXX,mw
g
exec rc
