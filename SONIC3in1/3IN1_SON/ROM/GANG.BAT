ECHO OFF
IF "%1" == "" GOTO HELP

CLS	
ECHO	・									・
ECHO	・		＜＜＜　ＲＯＭ焼きバッチ Ver 0.01　＞＞＞		・
ECHO	・									・
ECHO	・						1994/7/19 By KOUYOU	・
ECHO	・									・
ECHO	・									・
ECHO	・　　このバッチファイルは「ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲ」専用です。	・
ECHO	・　									・
ECHO	・　　手動で制御する為に何をどのような順番行うかが画面上に表示されます。・
ECHO	・　									・
ECHO	・　　　　　　　　表示に従って設定と確認を行ってください。		・
ECHO	・									・
ECHO	・									・
PAUSE

CLS
ECHO	・									・
ECHO	・	　　　－　ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲの接続　－		・
ECHO	・									・
ECHO	・									・
ECHO	・　　　　「ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲ」をセットしてください。	・
ECHO	・									・
ECHO	・	●コンピュータと「ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲ」をプリント	・
ECHO	・									・
ECHO	・	　ケーブルで接続してください。					・
ECHO	・									・
ECHO	・	※ＲＳ－２３２Ｃの接続は不要です。				・
ECHO	・									・
ECHO	・	●「ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲ」の電源を入れてください。	・
ECHO	・									・
ECHO	・									・
PAUSE

CLS
ECHO	・									・
ECHO	・			－　転送の設定　－				・
ECHO	・									・
ECHO	・									・
ECHO	・	●入力する容量を指定してください。				・
ECHO	・									・
ECHO	・	・スタート／ストップアドレス					・
ECHO	・									・
ECHO	・		ロムライターの読み込む為のバッファ容量を指定します。	・
ECHO	・									・
ECHO	・	FUNCTION 1	START	読み込む先頭アドレス。			・
ECHO	・	~~~~~~~~ ~							・
ECHO	・			STOP	読み込む最終アドレス。			・
ECHO	・									・
ECHO	・	●データフォーマットを設定してください。			・
ECHO	・									・
ECHO	・	FUNCTION 5	[DEC-BINARY]に指定してください。		・
ECHO	・	~~~~~~~~ ~							・
ECHO	・	●パラレル入力状態にしてください。				・
ECHO	・									・
ECHO	・	FUNCTION C	[INPUT]に指定してください。			・
ECHO	・	~~~~~~~~ ~							・
PAUSE

CLS
ECHO	・									・
ECHO	・			－　転送の実行　－				・
ECHO	・									・
ECHO	・	●転送を実行します。						・
ECHO	・									・
ECHO	・	「%1」を転送します。					・
ECHO	・									・
PAUSE

DPRINT HEAD.DEC
DPRINT %1

CLS
ECHO	・									・
ECHO	・			－　バッファの編集　－				・
ECHO	・									・
ECHO	・									・
ECHO	・	●ロムライター内のバッファの編集をしてください。		・
ECHO	・									・
ECHO	・	※ＧＧでは使用しない機能です。					・
ECHO	・									・
ECHO	・	・スプリット　－　ロムライターのバッファ中のデータをＯＤＤと	・
ECHO	・									・
ECHO	・			ＥＶＥＮに編集します。				・
ECHO	・									・
ECHO	・	EDIT 9		入力値はバッファの中間の値を指定します。	・
ECHO	・	~~~~ ~								・
ECHO	・			０００００～１ＦＦＦＦの場合			・
ECHO	・									・
ECHO	・			１００００を指定します。			・
ECHO	・									・
ECHO	・									・
PAUSE

CLS
ECHO	・									・
ECHO	・			－　ロムを焼く　－				・
ECHO	・									・
ECHO	・	●ロムの型番を指定してください。				・
ECHO	・									・
ECHO	・	ROM TYPE	[AUTO]に指定してください。			・
ECHO	・	~~~~~~~~							・
ECHO	・	●ロムの焼き方を指定してください。				・
ECHO	・									・
ECHO	・	※セットするＲＯＭは４Ｍｂｉｔで有ること！それ以外のＲＯＭを	・
ECHO	・									・
ECHO	・	　焼く場合は鈴木まで焼き方を聞きに来てください。		・
ECHO	・									・
ECHO	・									・
ECHO	・	DEVICE P.B.V							・
ECHO	・	~~~~~~ ~~~~~							・
ECHO	・		容量　４Ｍｂｉｔの場合は[GANG]を指定してください。	・
ECHO	・									・
ECHO	・		容量　８Ｍｂｉｔの場合は[2 BLOCK]を指定してください。	・
ECHO	・									・
ECHO	・		容量１６Ｍｂｉｔの場合は[4 BLOCK]を指定してください。	・
ECHO	・									・
PAUSE

CLS	
ECHO	・									・
ECHO	・			－　終了　－					・
ECHO	・									・
ECHO	・									・
ECHO	・	全ての処理は終了しました。					・
ECHO	・									・
ECHO	・	お疲れ様でした・・・。						・
ECHO	・									・
GOTO END

:HELP
CLS	
ECHO	・									・
ECHO	・		＜＜＜　ＲＯＭ焼きバッチ Ver 0.01　＞＞＞		・
ECHO	・									・
ECHO	・						1994/7/19 By KOUYOU	・
ECHO	・									・
ECHO	・									・
ECHO	・　　このバッチファイルは「ＧＡＮＧ　ＰＲＯＧＲＡＭＭＥＲ」専用です。	・
ECHO	・　									・
ECHO	・　　手動で制御する為に何をどのような順番行うかが画面上に表示されます。・
ECHO	・　									・
ECHO	・　使用方法								・
ECHO	・									・
ECHO	・　ＧＮＧ　出力ファイル名						・
ECHO	・　￣￣￣￣￣￣￣￣￣￣￣						・
ECHO	・									・
ECHO	・　※出力ファイルは、必ずバイナリデータのＲＯＭイメージで有ること。	・
ECHO	・									・
ECHO	・　　ＨＥＸファイルは転送出来ません！					・
ECHO	・									・
ECHO	・									・

:END
