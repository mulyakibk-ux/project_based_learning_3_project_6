@echo off
setlocal enabledelayedexpansion

set DESKTOP=%USERPROFILE%\Desktop
set DRIVE_D=D:\drive_D\SimulasiDrive_D
set DRIVE_C=%DESKTOP%\SimulasiDrive_C
set NUM_FOLDERS=10
set SUB_PER_FOLDER=3

if exist "%DRIVE_D%" rd /s /q "%DRIVE_D%"
if exist "%DRIVE_C%" rd /s /q "%DRIVE_C%"

mkdir "%DRIVE_D%"
mkdir "%DRIVE_C%"

echo Membuat struktur folder di %DRIVE_D% ...
for /L %%i in (1,1,%NUM_FOLDERS%) do (
    set FOLDER=Folder_%%i
    set var_i=%%i
    mkdir "%DRIVE_D%\!FOLDER!"
    for %%j in (A B C) do (
        set SUB=SubFolder_%%j
	set var_j=%%j
        mkdir "%DRIVE_D%\!FOLDER!\!SUB!"
        echo Ini adalah dokumen contoh untuk !FOLDER!-!SUB! >"%DRIVE_D%\!FOLDER!\!SUB!\dokumen_!var_i!_!var_j!.pdf"
        echo id, value >"%DRIVE_D%\!FOLDER!\!SUB!\data_!var_i!_!var_j!.csv"
        echo Catatan untuk !FOLDER!-!SUB! >"%DRIVE_D%\!FOLDER!\!SUB!\catatan_!var_i!_!var_j!.txt"
        echo Ini placeholder docx >"%DRIVE_D%\!FOLDER!\!SUB!\laporan_!var_i!_!var_j!.docx"
        echo @echo off >"%DRIVE_D%\!FOLDER!\!SUB!\aplikasi_!var_i!_!var_j!.bat"
	echo DB file >"%DRIVE_D%\!FOLDER!\!SUB!\database_!var_i!_!var_j!.db"
	echo [config] >"%DRIVE_D%\!FOLDER!\!SUB!\config_!var_i!_!var_j!.ini"
	echo. >"%DRIVE_D%\!FOLDER!\!SUB!\program_!var_i!_!var_j!.py"

    )
)

echo Struktur selesai.
pause
endlocal
