echo off
papa
papakey
mapping
ld h:ac
ed *.*
l h:ac.evt
rw
e 338=4e71
e 33a=4e71
e 33c=4e71
ro
b 0xxxxx,mw
