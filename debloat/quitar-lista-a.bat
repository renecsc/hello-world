@echo off
setlocal enabledelayedexpansion
rem POCO X7 Pro (HyperOS): quita la Lista A (anuncios, analiticas, apps prescindibles) solo para el usuario 0.
rem Copia este archivo dentro de la carpeta platform-tools (donde esta adb.exe) y hazle doble clic.
cd /d "%~dp0"
if not exist adb.exe (
  echo No encuentro adb.exe. Copia este archivo dentro de la carpeta platform-tools.
  pause & exit /b 1
)
echo == Buscando el telefono...
adb wait-for-device
adb devices
echo.
echo == RAM antes:
adb shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
echo.
echo == Copia de la lista de apps instaladas (paquetes-antes.txt)
adb shell pm list packages > paquetes-antes.txt
set LOG=quitar-lista-a-log.txt
echo Registro %date% %time% > %LOG%
for %%p in (com.miui.msa.global com.miui.analytics com.miui.daemon com.miui.bugreport com.miui.miservice com.mi.globalminusscreen com.miui.hybrid com.miui.hybrid.accessory com.mi.global.bbs com.mi.global.shop com.xiaomi.glgm com.facebook.appmanager com.facebook.services com.facebook.system) do (
  findstr /c:"package:%%p" paquetes-antes.txt >nul
  if !errorlevel! equ 0 (
    echo Quitando %%p
    adb shell pm uninstall --user 0 %%p >> %LOG% 2>&1
    echo %%p >> %LOG%
  ) else (
    echo No esta instalada: %%p
  )
)
echo.
echo Listo. Reinicia el telefono y vuelve a mirar la RAM con:
echo   adb shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
echo Para deshacer: restaurar.bat
pause
