@echo off
title FFmpeg Full Lossless Merger
echo Launching script in WSL...
echo.

:: Launch WSL in the current directory and run run.bash
wsl bash -c "cd '$(wslpath '%CD%')' && bash run.bash"

echo.
echo Finished.
pause