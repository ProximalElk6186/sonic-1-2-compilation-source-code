ECHO OFF
IF "%1" == "" GOTO HELP

:LOOP
IF "%1" == "" GOTO END

ECHO 01110>TEMP
IF NOT EXIST %1.DIG GOTO ERROR
ECHO L %1.DIG>>TEMP
ECHO CS %1>>TEMP
ECHO CG_%1>>TEMP
ECHO Q>>TEMP
CHM<TEMP
SHIFT
GOTO LOOP

:HELP
ECHO.‚b‚ˆ‚‚’‚‚ƒ‚”‚…‚’@‚l‚‚‹‚…‚’@‚†‚‚’@‚l‚S^‚f‚f@‚–‚…‚’@‚PD‚O‚Q
ECHO.        ƒ ‚c‚‰‚‡‚‰‚”‚‰‚š‚…‚’ ‚r‚™‚“‚”‚…‚ ‡V ‚n‚Ž‚Œ‚™ „
ECHO.        @@@‚o‚’‚‚‡‚’‚‚‚‚…‚„ ‚a‚™ ‚xD‚m‚‚‚•‚’‚
ECHO.‚O”Ô‚ÌƒZƒ‹‚ðƒXƒy[ƒX‚É‚µ‚Ü‚·‚©H i‚OF‚¢‚¢‚¦ ‚PF‚Í‚¢j0
ECHO.ƒpƒŒƒbƒg‚ÌƒtƒH[ƒ}ƒbƒg‚ÍHi‚OF‚l‚r ‚PF‚f‚fj1
ECHO.ƒLƒƒƒ‰ƒNƒ^[ƒ\[ƒg‚ð‚µ‚Ü‚·‚©H i‚OF‚¢‚¢‚¦ ‚PF‚Í‚¢j1
ECHO.‚e‚‰‚˜‚Æ‚r‚‚’‚‰‚”‚…‚Ç‚¿‚ç‚Å‚·‚©H i‚OF‚e‚‰‚˜ ‚PF‚r‚‚’‚‰‚”‚…j1
ECHO.‚r‚‚’‚‰‚”‚…‚ÌƒTƒCƒYƒrƒbƒg‚ÍHi‚OF‚È‚µ ‚PF‚ ‚èj0
ECHO.0000>L ASCII1X1.DIG
ECHO.11               ‚gƒTƒCƒY  128 ‚uƒTƒCƒY   48
ECHO.ƒ\[ƒg’†‚Å‚·
ECHO.0094>CS
ECHO.ƒtƒ@ƒCƒ‹ƒl[ƒ€[.CS ]‚ÍH
ECHO.0094>CS ASCII
ECHO.ƒ‰ƒxƒ‹ƒl[ƒ€‚ÍHASCII
ECHO.0094>Q
GOTO END

:ERROR
ECHO NOT FIND ... %1
GOTO LOOP

:END
