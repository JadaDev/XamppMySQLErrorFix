@echo off
setlocal enabledelayedexpansion

echo ==== XAMPP MySQL Data Recovery Script ====
echo.

:: Ask for XAMPP path with default
set "defaultPath=C:\xampp"
set /p xamppPath=Enter XAMPP installation path [default: %defaultPath%]: 
if "%xamppPath%"=="" set xamppPath=%defaultPath%

:: Validate folder existence
if not exist "%xamppPath%" (
    echo ERROR: The folder "%xamppPath%" does not exist.
    pause
    exit /b 1
)

:: Define paths
set "mysqlPath=%xamppPath%\mysql"
set "dataPath=%mysqlPath%\data"
set "backupPath=%mysqlPath%\backup"

:: Check important folders
if not exist "%dataPath%" (
    echo ERROR: mysql\data folder not found in %mysqlPath%
    pause
    exit /b 1
)
if not exist "%backupPath%" (
    echo ERROR: mysql\backup folder not found in %mysqlPath%
    pause
    exit /b 1
)

:: Determine data_old folder name (avoid overwrite)
set "baseOldName=data_old"
set "oldPath=%mysqlPath%\%baseOldName%"

if exist "%oldPath%" (
    set /a counter=1
    :findOldName
    set "oldPath=%mysqlPath%\%baseOldName%%counter%"
    if exist "%oldPath%" (
        set /a counter+=1
        goto findOldName
    )
)

echo Renaming current mysql\data to "%oldPath%" ...
ren "%dataPath%" "%~nxoldPath%"
if errorlevel 1 (
    echo ERROR: Could not rename data folder. Make sure MySQL/XAMPP is stopped and no files are in use.
    pause
    exit /b 1
)

echo Copying mysql\backup folder to mysql\data ...
xcopy /E /I /H /K /Y "%backupPath%" "%dataPath%"
if errorlevel 1 (
    echo ERROR: Failed to copy backup folder to data folder.
    pause
    exit /b 1
)

echo Copying databases (except system db folders) from "%oldPath%" to mysql\data ...

:: List of folders to exclude
set "exclude=mysql performance_schema phpmyadmin test"

for /d %%D in ("%oldPath%\*") do (
    set "foldername=%%~nxD"
    set "skipFolder=0"
    for %%E in (%exclude%) do (
        if /I "%%E"=="!foldername!" set skipFolder=1
    )
    if !skipFolder! EQU 0 (
        echo Copying database folder: !foldername!
        xcopy /E /I /H /K /Y "%%D" "%dataPath%\!foldername!"
    ) else (
        echo Skipping system folder: !foldername!
    )
)

echo Copying ibdata1 file from "%oldPath%" to mysql\data ...
copy /Y "%oldPath%\ibdata1" "%dataPath%\ibdata1"

echo.
echo ==== Recovery Completed ====
echo Please start MySQL from the XAMPP Control Panel now.
echo IMPORTANT: Do NOT delete the ibdata1 file. Backup your databases as soon as possible.
pause
