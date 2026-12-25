echo off
papa
papakey
mapping
rw
f 0,07fffe,0ffff
ro
ld acttbl
ld tbl
ld data\data
ld sound\hegbnk
ld h:ac
ed *.*
l h:ac.evt
r res
g ,cs_error
