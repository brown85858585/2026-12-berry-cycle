@echo off
rem Превращает розовый фон спрайт-листа в прозрачный.
rem Положите оба файла в корень проекта и запустите двойным кликом.
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_transparent.ps1" -Path "%~dp0assets\Gum Bot sprites.png"
pause
