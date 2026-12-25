ECHO OFF

IF "%IDEB3_ST%" == "ON" GOTO ERROR
SET IDEB3_ST=ON

SET HELP=A:\!\MC68K

LH IDEB3 -BEMS,9 -TSR

SET IDEB3_ST=OFF
GOTO END
:ERROR
CLS
ECHO -			現在「ＩＤＥＢ３」は、起動中です。
ECHO -
ECHO -			　２重起動を行うとハングします。
ECHO -
ECHO -			　　気を付けてください！！
:END
