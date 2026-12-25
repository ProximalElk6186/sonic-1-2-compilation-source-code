echo off
papa
papakey
mapping
ld acttbl
ld tbl
ld data\data
ld sound\hegbnk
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