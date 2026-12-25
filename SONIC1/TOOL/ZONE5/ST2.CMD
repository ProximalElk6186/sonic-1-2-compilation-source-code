echo kill
stop
echo off
cput "SA ST2,0FFA600H,0FFA7FFH\n"
sa st2.s28,0ffa600,0ffa7ff
r res
g
