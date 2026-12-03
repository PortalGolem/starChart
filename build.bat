if not exist build mkdir mkdir %~dp0build
odin build %~dp0src -out:%~dp0build\starChart.exe
copy %~dp0lib\raylib.dll %~dp0build\
