@echo off
:: Toggle Real OTP Script for Windows
:: Usage: toggle_real_otp.bat [enable|disable|status]

if "%1"=="" goto usage
if "%1"=="help" goto usage

if "%1"=="enable" goto enable
if "%1"=="disable" goto disable  
if "%1"=="status" goto status

echo ❌ Unknown command: %1
goto usage

:enable
echo 🔒 Enabling Real OTP in debug mode...
dart scripts/toggle_real_otp.dart --enable
goto end

:disable
echo 🔓 Enabling Fake OTP in debug mode...
dart scripts/toggle_real_otp.dart --disable
goto end

:status
echo 🔍 Checking current OTP status...
dart scripts/toggle_real_otp.dart --status
goto end

:usage
echo.
echo 🔧 OTP Mode Toggle Script (Windows)
echo Usage:
echo   toggle_real_otp.bat enable    # Enable real OTP
echo   toggle_real_otp.bat disable   # Enable fake OTP  
echo   toggle_real_otp.bat status    # Check current status
echo   toggle_real_otp.bat help      # Show this help
echo.
goto end

:end 