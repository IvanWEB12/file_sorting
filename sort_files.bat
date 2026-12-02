@echo off
setlocal
rem === Сортировка файлов по папкам-форматам ===
rem Скрипт обрабатывает ту папку, где лежит сам. Себя и .cmd не трогает.

cd /d "%~dp0"

echo Сортируем папку: %CD%
echo.
echo Нажмите любую клавишу для начала (Ctrl+C - отмена).
pause >nul
echo.

set /a moved=0
for /f "delims=" %%F in ('dir /b /a-d 2^>nul') do call :move "%%F"

echo.
if "%moved%"=="0" (
    echo Перемещать было нечего.
) else (
    echo Готово. Перемещено файлов: %moved%
)
pause
exit /b

:move
rem Пропускаем скрипты и служебные файлы
if /i "%~x1"==".bat" goto :eof
if /i "%~x1"==".cmd" goto :eof
if /i "%~nx1"=="desktop.ini" goto :eof
if /i "%~nx1"=="Thumbs.db" goto :eof
if /i "%~nx1"==".DS_Store" goto :eof

rem Расширение без точки; если его нет - папка no_extension
set "ext=%~x1"
if not "%ext%"=="" set "ext=%ext:~1%"
if "%ext%"=="" set "ext=no_extension"

rem Частые форматы приводим к нижнему регистру, чтобы JPG и jpg попадали в одну папку
for %%X in (jpg jpeg png gif bmp webp heic mp3 wav flac ogg mp4 avi mkv mov pdf doc docx xls xlsx ppt pptx txt rtf csv epub zip rar 7z iso exe msi) do if /i "%ext%"=="%%X" set "ext=%%X"

rem Папка формата создаётся здесь и только здесь
if not exist "%ext%" md "%ext%"

rem Если файл с таким именем уже есть - добавляем номер: файл (1).txt
set "newpath=%ext%\%~nx1"
set /a n=1
:check
if not exist "%newpath%" goto :domove
set "newpath=%ext%\%~n1 (%n%)%~x1"
set /a n+=1
goto :check

:domove
move "%~1" "%newpath%" >nul
if errorlevel 1 (
    echo ОШИБКА: не удалось переместить "%~nx1" - файл занят или нет прав
) else (
    echo Перемещено: "%~nx1" -^> "%ext%\"
    set /a moved+=1
)
goto :eof
