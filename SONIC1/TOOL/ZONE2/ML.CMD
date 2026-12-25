echo kill
stop
echo off
cput "load map name ? "
cget !1
let !1=!1+".s28"
l !1
r res
g
