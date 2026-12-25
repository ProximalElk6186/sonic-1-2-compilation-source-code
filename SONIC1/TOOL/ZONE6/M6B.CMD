echo kill
ma 0000000,0ffffff=no
ma 0000000,007ffff=rw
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
key 2="ba save6\n"
key 3="ba ml\n"
key 4="h/d 100\n"
key 5="step 300\n"
key 6="ba st1\n"
key 7="ba st2\n"
key 8="ba st3\n"
key 9="g\n"
key 10="stop\n"
ed *.*
echo off
l edit.s28
l edit.evt
r res
g
cput "ＥＳＣを押して下さい。ＣＧデータを読み込みます。\n"
echo kill
wait
stop
echo off
l st6blk.s28
r res
g
cput "ＭＡＰＩＮＩＴを実行して下さい。\n"
cput "ＥＳＣを押して下さい。ブロックデータとマップデータを読み込みます。\n"
echo kill
wait
stop
echo off
l st6blk2.s28
l map06.abs
r res
g
cput "ＭＡＰＩＮＩＴを実行して下さい。\n"
cput "セーブする時はファンクションキーの２番を押して下さい。\n"
