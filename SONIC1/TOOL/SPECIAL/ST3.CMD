echo kill
stop
echo off
cput "SA ST3,0FFA600H,0FFA7FFH\n"
sa st3.s28,0ffa600,0ffa7ff
r res
g
