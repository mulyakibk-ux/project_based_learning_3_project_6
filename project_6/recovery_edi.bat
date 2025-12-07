@echo off
setlocal enabledelayedexpansion

set DESKTOP=%USERPROFILE%\Desktop
set /p SRC=masukan lokasi file yang ingin di backup
set DSTROOT=%DESKTOP%\SimulasiDrive_C
for /f "tokens=1-3 delims=/: " %%a in ("%date% %time%") do (
  rem date/time parse fallback; we'll use WMIC for reliable timestamp
)
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set TIMESTAMP=%%T

set DST=%DSTROOT%\DataRecovery_%TIMESTAMP%
set LOG=%DSTROOT%\recovery_log_%TIMESTAMP%.txt
set CHECKSUM_LOG=%DSTROOT%\checksum_%TIMESTAMP%.txt

if not exist "%SRC%" (
    echo ERROR: Sumber %SRC% tidak ditemukan. Pastikan 1_setup_simulasi.bat sudah dijalankan.
    pause
    exit /b 1
)

mkdir "%DST%"

echo Recovery dimulai pada %date% %time% > "%LOG%"
echo Source: %SRC% >> "%LOG%"
echo Destination: %DST% >> "%LOG%"
echo. >> "%LOG%"

/E=rekursif, /Z=restartable, /R:3 retry, /W:5 wait, /MT:8 multi-thread
robocopy "%SRC%" "%DST%" /E /Z /COPY:DAT /R:3 /W:5 /MT:8 /FFT /LOG+:"%LOG%" /TEE

set RC=%ERRORLEVEL%
echo Robocopy exit code: %RC% >> "%LOG%"

for /f "delims=" %%A in ('powershell -NoProfile -Command "(Get-ChildItem -Recurse -File -LiteralPath '%SRC%' | Measure-Object).Count"') do set SRC_COUNT=%%A
for /f "delims=" %%B in ('powershell -NoProfile -Command "(Get-ChildItem -Recurse -File -LiteralPath '%DST%' | Measure-Object).Count"') do set DST_COUNT=%%B

echo Source file count: %SRC_COUNT% >> "%LOG%"
echo Destination file count: %DST_COUNT% >> "%LOG%"

echo. >> "%LOG%"
if "%SRC_COUNT%"=="%DST_COUNT%" (
    echo VERIFIKASI: Jumlah file cocok. >> "%LOG%"
) else (
    echo WARNING: Jumlah file TIDAK cocok! >> "%LOG%"
)

echo Membuat checksum untuk file .pdf dan .docx... >> "%LOG%"
echo Checksum report > "%CHECKSUM_LOG%"
echo Generated: %date% %time% >> "%CHECKSUM_LOG%"
echo. >> "%CHECKSUM_LOG%"

for /r "%SRC%" %%F in (*.pdf *.docx) do (
    set SRCF=%%~fF
    set REL=!SRCF:%SRC%\=!
    rem target path:
    set DSTF=%DST%\!REL!
    if exist "!DSTF!" (
        certutil -hashfile "!SRCF!" SHA256 2>nul | findstr /v "CertUtil" >"%DST%\tmp_hash_src.txt"
        for /f "tokens=1" %%h in ('type "%DST%\tmp_hash_src.txt" ^| find /v "" ^| findstr /r /c:"[0-9A-Fa-f]"') do set SRC_HASH=%%h
        certutil -hashfile "!DSTF!" SHA256 2>nul | findstr /v "CertUtil" >"%DST%\tmp_hash_dst.txt"
        for /f "tokens=1" %%h in ('type "%DST%\tmp_hash_dst.txt" ^| find /v "" ^| findstr /r /c:"[0-9A-Fa-f]"') do set DST_HASH=%%h
        if "!SRC_HASH!"=="!DST_HASH!" (
            echo OK  : !REL! >> "%CHECKSUM_LOG%"
        ) else (
            echo MISMATCH: !REL! >> "%CHECKSUM_LOG%"
        )
        del "%DST%\tmp_hash_src.txt" >nul 2>&1
        del "%DST%\tmp_hash_dst.txt" >nul 2>&1
    ) else (
        echo MISSING: !REL! >> "%CHECKSUM_LOG%"
    )
)

echo. >> "%LOG%"
echo Checksum report saved di: %CHECKSUM_LOG% >> "%LOG%"
echo Recovery selesai pada %date% %time% >> "%LOG%"

echo.
echo ===== Rangkuman =====
type "%LOG%"
echo.
echo Untuk detail checksum: %CHECKSUM_LOG%
pause
endlocal
