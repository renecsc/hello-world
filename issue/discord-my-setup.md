**My setup: POCO X7 Pro (Mali-G720 MC7, 12 GB)**

**Phone:** Dimensity 8400 Ultra, Mali-G720 MC7, 12 GB RAM (11.3 GB usable), HyperOS, Android 17. Stock Arm driver r49p1. 10 preinstalled apps removed with adb (~+1.4 GB free).

**BOTWRecompAndroid** (game 1.9.0, stock driver)
• Frame rate **30**, RAM saving on, shadows on
• Internal resolution **1x**, Output **1080**, Upscaler **SGSR1**, aspect **16:9** (on full-screen 20:9 I'd use 75 %)
• Driver variables: `LARECOMP_WT_FAULT_RUN_KB=256` and `LARECOMP_VK_SPLIT_US=0`
• Result (0.6.5, 2 h): **29.6 fps mean**, 10th percentile 28.6, no crash. At 60 fps + 20:9 it drops to ~27 mean with frequent dips to 20, so 30 locked feels much smoother.

**Swap2-Native: Ocarina of Time** (0.2.4.1)
• GPU driver **PanVK faux123 v1.1.8** (stock r49p1 has no BC, so decoded textures run out of RAM)
• Additional environment:
```
DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67
DM_VK_PREWARM=0
```
(the first one skips a compute shader that costs ~186 ms of GPU per frame on PanVK; the second one is only after the pipeline warm finished)
• Scene 480p preset, foliage off, RAM saver on
• Pipeline warm with the game closed: ~5 h on PanVK. Keep it charging with the screen on, and don't touch the screen.
• Status: title and intro at 30 fps. Link's house / Kokiri Forest still runs out of memory on 12 GB (images ~2.5–2.8 GB), waiting on smaller textures.
