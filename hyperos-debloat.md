# POCO X7 Pro (HyperOS, ROM global): quitar apps con ADB para liberar RAM

Sin root y sin desbloquear el bootloader. `pm uninstall --user 0` quita la app solo
para tu usuario: el sistema la conserva, y se puede reinstalar en cualquier momento
(ver "Deshacer"). Un restablecimiento de fábrica también las devuelve todas.

## Antes de empezar

1. En el teléfono: Ajustes › Sobre el teléfono › toca 7 veces "Versión de OS"
   (activa las Opciones de desarrollador).
2. Ajustes adicionales › Opciones de desarrollador › activa **Depuración USB**.
3. En el PC, descarga **Android SDK Platform-Tools** (de developer.android.com) y abre
   una terminal en esa carpeta.
4. Conecta el teléfono por USB, acepta el aviso de "¿Permitir depuración USB?" y comprueba:

       adb devices

5. Anota la RAM libre de antes (para comparar después):

       adb shell "grep -E 'MemTotal|MemAvailable' /proc/meminfo"

## Lista A — seguras (anuncios, analíticas, telemetría, apps de Xiaomi prescindibles)

| Paquete | Qué es |
|---|---|
| `com.miui.msa.global` | Anuncios del sistema (MSA) |
| `com.miui.analytics` | Analíticas de Xiaomi |
| `com.miui.daemon` | Recogida de datos de uso |
| `com.miui.bugreport` | Envío de informes de errores |
| `com.miui.miservice` | Servicios y comentarios |
| `com.mi.globalminusscreen` | App Vault (panel a la izquierda del inicio) |
| `com.miui.hybrid` | Quick Apps |
| `com.miui.hybrid.accessory` | Complemento de Quick Apps |
| `com.mi.global.bbs` | Comunidad Xiaomi |
| `com.mi.global.shop` | Tienda Xiaomi |
| `com.xiaomi.glgm` | App "Juegos" de Xiaomi (no es Game Turbo) |
| `com.facebook.appmanager` | Servicios preinstalados de Facebook |
| `com.facebook.services` | Servicios preinstalados de Facebook |
| `com.facebook.system` | Servicios preinstalados de Facebook |

## Lista B — opcionales (solo si no las usas)

| Paquete | Qué es |
|---|---|
| `com.xiaomi.mipicks` | GetApps (tienda de Xiaomi; deja de actualizar algunas apps del sistema por esa vía) |
| `com.xiaomi.discover` | Actualizador de apps del sistema |
| `com.miui.videoplayer` | Mi Video |
| `com.miui.player` | Mi Music |
| `com.miui.yellowpage` | Páginas amarillas / identificador de llamadas de Xiaomi |
| `com.miui.weather2` | Tiempo |
| `com.miui.compass` | Brújula |
| `com.miui.notes` | Notas |
| `com.miui.cloudbackup` | Copia de seguridad en Xiaomi Cloud |

## NO quitar (rompen el teléfono o algo que usas)

`com.miui.securitycenter` (Seguridad y **Game Turbo**), `com.xiaomi.joyose` (perfiles de
rendimiento y temperatura en juegos), `com.miui.powerkeeper` (gestión de batería),
`com.miui.home` (escritorio), `com.miui.core`, `com.miui.system`, `com.xiaomi.misettings`,
`com.miui.guardprovider`, `com.xiaomi.account`, `com.xiaomi.finddevice`,
cualquier `com.android.*` o `com.google.android.gms`, y nada que no sepas qué es.

## Comandos

Uno a uno (si el paquete no existe en tu ROM, dice `Failure ... not installed` y no pasa nada):

    adb shell pm uninstall --user 0 com.miui.msa.global

Toda la lista A de una vez (Windows PowerShell, macOS o Linux):

    for p in com.miui.msa.global com.miui.analytics com.miui.daemon com.miui.bugreport com.miui.miservice com.mi.globalminusscreen com.miui.hybrid com.miui.hybrid.accessory com.mi.global.bbs com.mi.global.shop com.xiaomi.glgm com.facebook.appmanager com.facebook.services com.facebook.system; do adb shell pm uninstall --user 0 $p; done

En el **cmd** de Windows (no PowerShell), una línea por paquete, o:

    for %p in (com.miui.msa.global com.miui.analytics com.miui.daemon com.miui.bugreport com.miui.miservice com.mi.globalminusscreen com.miui.hybrid com.miui.hybrid.accessory com.mi.global.bbs com.mi.global.shop com.xiaomi.glgm com.facebook.appmanager com.facebook.services com.facebook.system) do adb shell pm uninstall --user 0 %p

(En PowerShell, en vez del `for` de bash: `foreach ($p in @("com.miui.msa.global","com.miui.analytics")) { adb shell pm uninstall --user 0 $p }` con la lista completa.)

## Deshacer

    adb shell cmd package install-existing com.miui.msa.global

(Cambia el nombre por el del paquete que quieras recuperar.)

## Después

1. Reinicia el teléfono.
2. Vuelve a mirar la RAM libre (mismo comando de arriba) recién encendido y compara.
3. Juega y manda el registro: la línea `available` del principio dirá cuánta memoria
   tiene el juego para empezar (antes eran ~4,8–5,4 GB).
