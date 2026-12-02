@echo off
setlocal
rem Devuelve las apps que quito quitar-lista-a.bat (o una sola: restaurar.bat com.paquete.nombre)
cd /d "%~dp0"
if not exist adb.exe ( echo Copia este archivo dentro de platform-tools. & pause & exit /b 1 )
adb wait-for-device
if not "%~1"=="" (
  adb shell cmd package install-existing %1
  pause & exit /b 0
)
for %%p in (com.miui.msa.global com.miui.analytics com.miui.daemon com.miui.bugreport com.miui.miservice com.mi.globalminusscreen com.miui.hybrid com.miui.hybrid.accessory com.mi.global.bbs com.mi.global.shop com.xiaomi.glgm com.facebook.appmanager com.facebook.services com.facebook.system) do (
  echo Restaurando %%p
  adb shell cmd package install-existing %%p
)
echo Listo. Reinicia el telefono.
pause
