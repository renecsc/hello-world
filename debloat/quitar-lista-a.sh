#!/bin/sh
# macOS / Linux: igual que quitar-lista-a.bat. Uso: ./quitar-lista-a.sh  (adb en el PATH o en esta carpeta)
cd "$(dirname "$0")"; ADB=adb; [ -x ./adb ] && ADB=./adb
$ADB wait-for-device; $ADB devices
$ADB shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"
$ADB shell pm list packages > paquetes-antes.txt
for p in com.miui.msa.global com.miui.analytics com.miui.daemon com.miui.bugreport com.miui.miservice com.mi.globalminusscreen com.miui.hybrid com.miui.hybrid.accessory com.mi.global.bbs com.mi.global.shop com.xiaomi.glgm com.facebook.appmanager com.facebook.services com.facebook.system; do
  if grep -qx "package:$p" paquetes-antes.txt; then echo "Quitando $p"; $ADB shell pm uninstall --user 0 "$p"; else echo "No esta instalada: $p"; fi
done
echo "Listo. Reinicia el telefono. Para deshacer: adb shell cmd package install-existing <paquete>"
