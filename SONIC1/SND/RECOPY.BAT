echo off
echo **********  変更したファイルのみコピーします  **********
ud -v b:*.asm a:
ud -v b:*.lib a:
ud -v b:*.lnk a:
ud -v b:*.bat a:
ud -v b:*.mkf a:
ud -v b:*.def a:
ud -v b:*.doc a:
ud -v b:*.mac a:
ud -v b:*.mcr a:
ud -v b:*.cmd a:
ud -v b:*.s   a:
ud -v b:pcm\*.src a:PCM
ud -v b:pcm\*.bat a:PCM
ud -v b:pcm\*.mkf a:PCM
ud -v b:pcm\*.def a:PCM
ud -v b:pcm\*.mac a:PCM
ud -v b:pcm\*.mcr a:PCM
ud -v b:pcm\*.hhh a:PCM






