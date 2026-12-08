**Ocarina on Mali-G720 (POCO X7 Pro, 12 GB), Swap2 0.2.3: test results**

**Part join works on 12 GB.** No `PLACE_PART_MB`, so the 64 MiB parts are used: 2 joins (31–230 ms), no black screen, no faults.
• Pools, PanVK: 1,625 → **1,271 MiB**
• Pools, Arm r49p1: ~1,560 → **~965 MiB**

**Default prewarm keeps running during gameplay.** After the 90 s boot hold, the 4 prewarm threads keep compiling in the forest:
• `vk-prewarm` is the busiest thread in long frames
• malloc stays at 1.2–1.5 GiB, against ~0.6 GiB with `PREWARM=0`
• the purge never runs, because the prewarm never finishes
• `shader 995251acb5ff3224 not in the shader library` ×64 (only with prewarm on)
→ maybe stop it, or use 1 thread, on low-RAM phones once the hold ends?

**The forest still stalls** (PanVK, prewarm off, `IMG_IDLE=30`):
• ~2–6 fps, then frames stop after ~2.5 min
• images ~2.7 GB, ~3 GB swapped, 500–850 MiB free
• one `pipeline library (pre-rasterization) took 63448 ms`: it doesn't name the shader. Could that line include the key?

**Arm driver:** the AHB alias is fine, but decoded BC pushes images to 3.8 GB → OOM, as expected.

Waiting for the MemAvailable eviction. Happy to test it.

Logs attached:
• `-20261207-190943`: Arm driver, defaults
• `-20261207-200800`: PanVK, prewarm on
• `-20261207-215006`: PanVK, prewarm off (the stall)
