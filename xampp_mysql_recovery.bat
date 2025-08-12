@echo off
setlocal enabledelayedexpansion

:: Prevent window from closing immediately
if not "%1"=="AM_ADMIN" (
    powershell -Command "Start-Process cmd -ArgumentList '/c \"%~f0\" AM_ADMIN' -Verb RunAs" 2>nul
    if errorlevel 1 (
        echo This script requires Administrator privileges.
        echo Please run as Administrator.
        pause
    )
    exit /b
)

echo ====================================================
echo            XAMPP MySQL Data Recovery
echo ====================================================
echo.
echo This script fixes MySQL startup issues by:
echo 1. Rename current 'data' folder to 'data_old'
echo 2. Copy 'backup' folder and rename to 'data' 
echo 3. Copy your databases from 'data_old' to 'data'
echo 4. Copy 'ibdata1' file from 'data_old' to 'data'
echo.
echo WARNING: Make sure MySQL is completely stopped!
echo.
pause

:: Get XAMPP path
set "defaultPath=C:\xampp"
set /p xamppPath=Enter XAMPP installation path [%defaultPath%]: 
if "%xamppPath%"=="" set xamppPath=%defaultPath%

:: Remove trailing slash if present
if "%xamppPath:~-1%"=="\" set xamppPath=%xamppPath:~0,-1%

echo.
echo Using XAMPP path: %xamppPath%

:: Validate paths
set "mysqlPath=%xamppPath%\mysql"
set "dataPath=%mysqlPath%\data"
set "backupPath=%mysqlPath%\backup"

if not exist "%xamppPath%" (
    echo ERROR: XAMPP folder not found: %xamppPath%
    goto :error_exit
)

if not exist "%mysqlPath%" (
    echo ERROR: MySQL folder not found: %mysqlPath%
    goto :error_exit
)

if not exist "%dataPath%" (
    echo ERROR: Data folder not found: %dataPath%
    goto :error_exit
)

if not exist "%backupPath%" (
    echo ERROR: Backup folder not found: %backupPath%
    echo Make sure XAMPP's backup folder exists before running recovery.
    goto :error_exit
)

echo All required folders found.
echo.

:: Check if MySQL is running
tasklist /FI "IMAGENAME eq mysqld.exe" 2>NUL | find /I "mysqld.exe" >NUL
if not errorlevel 1 (
    echo ERROR: MySQL is still running!
    echo Please stop MySQL from XAMPP Control Panel first.
    goto :error_exit
)

echo MySQL is stopped. Proceeding...
echo.

:: STEP 1: Rename data folder to data_old
echo Step 1: Renaming 'data' folder to 'data_old'...

:: Find available data_old name
set "counter=0"
set "oldPath=%mysqlPath%\data_old"

:findName
if exist "%oldPath%" (
    set /a counter+=1
    set "oldPath=%mysqlPath%\data_old!counter!"
    goto :findName
)

for %%i in ("%oldPath%") do set "oldFolderName=%%~nxi"

echo Renaming: %dataPath% → %oldFolderName%
ren "%dataPath%" "%oldFolderName%"

if errorlevel 1 (
    echo ERROR: Could not rename data folder!
    echo Make sure no files are in use and MySQL is completely stopped.
    goto :error_exit
)

echo ✓ Data folder renamed successfully
echo.

:: STEP 2: Copy backup folder and rename to data
echo Step 2: Copying 'backup' folder to 'data'...
xcopy /E /I /H /K /Q "%backupPath%" "%dataPath%"

if errorlevel 1 (
    echo ERROR: Failed to copy backup folder!
    echo Restoring original data folder...
    ren "%oldPath%" "data"
    goto :error_exit
)

echo ✓ Backup folder copied successfully
echo.

:: STEP 3: Copy user databases (skip system folders)
echo Step 3: Copying your databases from '%oldFolderName%'...

:: System folders to skip (don't copy these)
set "systemFolders=mysql performance_schema information_schema test phpmyadmin"

set /a copiedCount=0
for /d %%D in ("%oldPath%\*") do (
    set "dbName=%%~nxD"
    set "isSystem=0"
    
    :: Check if this is a system folder
    for %%S in (!systemFolders!) do (
        if /I "%%S"=="!dbName!" set "isSystem=1"
    )
    
    if !isSystem! EQU 0 (
        if exist "%%D" (
            echo Copying database: !dbName!
            xcopy /E /I /H /K /Q "%%D" "%dataPath%\!dbName!" >nul
            if not errorlevel 1 set /a copiedCount+=1
        )
    ) else (
        echo Skipping system folder: !dbName!
    )
)

echo ✓ Copied !copiedCount! user databases
echo.

:: STEP 4: Copy ibdata1 file
echo Step 4: Copying 'ibdata1' file...

if exist "%oldPath%\ibdata1" (
    copy /Y "%oldPath%\ibdata1" "%dataPath%\ibdata1" >nul
    if errorlevel 1 (
        echo WARNING: Could not copy ibdata1 file
        echo Your InnoDB tables may not work properly
    ) else (
        echo ✓ ibdata1 file copied successfully
    )
) else (
    echo WARNING: ibdata1 file not found in old data folder
    echo This is normal if you only use MyISAM tables
)

echo.
echo ====================================================
echo              MYSQL FIX COMPLETED!
echo ====================================================
echo.
echo Your old data is preserved in: %oldPath%
echo.
echo MySQL should now start properly.
echo You can now start MySQL from XAMPP Control Panel.
echo.
echo IMPORTANT: 
echo - Do NOT delete the ibdata1 file
echo - Keep the %oldFolderName% folder as backup
echo - Export your databases when convenient
echo.
goto :success_exit

:error_exit
echo.
echo MySQL fix failed! Check the error above.
echo Press any key to exit...
pause >nul
exit /b 1

:success_exit
echo Press any key to exit...
pause >nul
exit /b 0
