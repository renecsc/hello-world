**0.2.3 on the Mali-G720 (12 GB): the part join works here and saves 350–700 MiB of pools; the prewarm keeps running through gameplay on defaults; Kokiri Forest still stalls once memory runs out**

Thanks again. Three runs on 0.2.3 with the same Kokiri Forest save, phone rebooted each time.

**1. The join on a 12 GB phone.** Without `DM_VK_PLACE_PART_MB`, so the low-RAM 64 MiB parts are used. The same two joins happen on both drivers (`2 parts joined into one … join 31–52 ms`, then `… 148–230 ms`). There is no black screen and no fault.

| | 0.2.1, 512 MiB parts | 0.2.3, 64 MiB parts + join |
|---|---|---|
| Placed pools, PanVK | 1,618–1,625 MiB | **1,271 MiB** |
| Placed pools, Arm r49p1 (with images at 3.1–3.8 GB) | 1,523–1,600 MiB | **861–1,068 MiB** |

**2. On defaults, the prewarm keeps running during gameplay.** PanVK, with only the skip key and `DM_VK_IMG_IDLE=30`:
- The boot hold let the game go on after 90 s, with 1,193 of 3,666 keys taken. The four prewarm threads then kept compiling in the forest.
- `vk-prewarm` is the busiest thread in the long frames (up to 965 of 1,158 ms), with ~200 s of CPU over 9 minutes of play.
- malloc stays at 1.2–1.5 GiB mapped, against ~0.6 GiB with `DM_VK_PREWARM=0`. Since the prewarm never finished, the new purge never ran.
- With prewarm on, both drivers also log `shader 995251acb5ff3224 (?): not in the shader library; its draws are skipped`, ×64, during the prewarm. Without prewarm, none of these lines appear.

Suggestion: on low-RAM devices, stop or pause the background prewarm once the boot hold ends, or drop it to one thread.

**3. The stall in the forest, with prewarm off** (`PSO_SLOTS=1`, `PREPARE_SLOTS=1`, `PREWARM=0`, skip key, `IMG_IDLE=30`, `IMG_FUTILE=0`; available 5,604 MiB at start):
- The forest runs at ~2–6 fps. After ~2.5 minutes, frames stop (last at 157 s), and I closed it two minutes later.
- At that point: images 2,668–2,695 MiB (GPU-written ~1.1 GiB), pools 1,271 MiB, process resident 150–310 MiB with 2.9–3.2 GiB swapped, available 520–850 MiB. The pressure stand-in reads 3.3 %.
- `graphics pipeline library (pre-rasterization) took 63448 ms`, with `compiler 2 active/1 queued` in the census, and malloc rising from 0.5 to 1.1 GiB. So a pipeline compile that thrashes in swap seems to be what the frame ended up waiting for. That line doesn't name the shader, and no `long compile:` line follows it. Could the library line carry the shader key, as the whole-pipeline line does?

So the join helps, but images are still the part over the limit. I'll test the MemAvailable eviction and time-based ageing as soon as they are out.

Logs attached:
- `0400486024DEC000-20261207-190943.log` (Arm driver, defaults)
- `-20261207-200800.log` (PanVK, prewarm on)
- `-20261207-215006.log` (PanVK, prewarm off)
