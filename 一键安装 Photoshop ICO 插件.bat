@echo off
setlocal
chcp 65001 >nul
title Photoshop ICO 插件安装工具

set "PSHOST="

for /f "delims=" %%P in ('where.exe pwsh.exe 2^>nul') do (
    set "PSHOST=%%P"
    goto :found
)

:found
if not defined PSHOST (
    for /d %%D in ("%ProgramFiles%\WindowsApps\Microsoft.PowerShell_*_x64__8wekyb3d8bbwe") do (
        if exist "%%~fD\pwsh.exe" set "PSHOST=%%~fD\pwsh.exe"
    )
)

if not defined PSHOST (
    echo 无法找到 PowerShell 7（pwsh.exe）。
    echo 请确认 PowerShell 7 已安装，或从 PowerShell 7 中运行本脚本。
    pause
    exit /b 1
)

if not exist "%~dp0_internal\Install-Photoshop-ICO.ps1" (
    echo 缺少内部安装脚本：Install-Photoshop-ICO.ps1
    pause
    exit /b 1
)

"%PSHOST%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0_internal\Install-Photoshop-ICO.ps1"
endlocal
