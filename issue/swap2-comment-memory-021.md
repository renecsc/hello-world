**0.2.1 + PanVK on the Mali-G720 (12 GB): Kokiri Forest runs out of memory. The 60-frame idle rule stops evictions during the load, 4 frames re-makes 91 % of what it evicts, and 30 frames is better but hits the same wall**

Four runs on 0.2.1 with PanVK faux123 v1.1.8, the same phone as in the issue (POCO X7 Pro, MemTotal 11,312 MiB, `/proc/pressure/memory` not readable). Each run loads the same Kokiri Forest save, with the profile's new rows on (`DM_VK_IMG_PARK=30`, `DM_VK_IMG_SUPERSEDE=1`). Additional environment as in the issue: `DM_VK_PLACE_PART_MB=512`, one PSO slot, one prepare slot, no prewarm, `DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67`. Scene at the 480p preset (683x384 passes).

**Run 1: defaults (idle age 60 frames).**
- The load drives fps to ~0.1, so 60 unused frames never come and almost nothing is evicted: **62 images in the whole run**.
- Images reach **2,544–2,656 MiB** against a limit of 1,029–1,280 MiB. Placed pools are at 1,618 MiB.
- Available memory falls from 4.0 GB to 0.4–0.6 GB, with ~3.1 GiB of the process in swap.
- The pressure stand-in stays at **4.5–4.6 %** (`major faults as some avg10, PSI not readable`), below the 15 % shrink mark. So the 2-frame emergency age never applies either.
- Out-of-memory kill, and the forest is never drawn.

**Run 2: `DM_VK_IMG_IDLE=4`, `DM_VK_IMG_FUTILE=0`.**
- Images stay at 1.7–2.2 GiB; 2,700 evicted, 1,730 of them made again.
- Still loading after ~2 min (fps rising from 0.1 to 1.6) when I stopped it.

**Run 3: same as run 2, after removing 10 preinstalled apps with `pm uninstall --user 0`.**
- The image cache's first line now says **available 5,319 MiB**, against ~3.8–4.0 GB before.
- The forest is reached and runs at **~4.6–5.1 fps** for a while, then drops to **~1 fps for ~15 minutes**.
- **41,660 images evicted, 37,770 of them made again (91 %).** Each re-make reads its storage back from zram, and long frames show **1,600–11,000 major faults** each.
- Steady state:

| | |
|---|---|
| Placed pools | 1,624 MiB |
| Renderer images | 2.0–2.8 GiB, of them GPU-written 0.8–1.35 GiB |
| Process resident / in swap | 60–480 MiB / 2.6–3.0 GiB |
| Available | 0.4–0.85 GB |

**Run 4: `DM_VK_IMG_IDLE=30`, `DM_VK_IMG_FUTILE=0`, after the debloat (available 6,237 MiB at start).**
- The best run so far. After the load, fps climbs to **7.8 → 10.7 → 12.6** (against a 6.2 peak with 4 frames), before falling back to 4.7–6.4.
- **5,440 evicted, 2,680 of them made again within 600 frames (49 %)**, against 91 % with 4 frames.
- Images still sit at 2.1–2.9 GiB (GPU-written 0.8–1.3). Most prunes say `the rest was used in the last 30 frames, is held, GPU-written, so it stays`. The stand-in moves between 4.6 and 7.2 %, so it never shrinks.
- After ~4 minutes of play, frames stop (last at 863.9 s). The process is down to 80–125 MiB resident with ~3 GiB in swap and ~500–600 MiB available. Major faults rise by ~53,000 in 40 s with no frame drawn, and I stopped it.

So 30 frames is a better middle point than 60 or 4 here, but the same wall is hit a few minutes later.

So, on this phone, the forest needs roughly 6 GB (the game's own memory + ~1.6 GiB of pools + 2–2.8 GiB of images). There is ~5.4 GB to give it, even after the debloat. No idle age fixes that by itself. But both ends make it worse:
- **60 frames is counted in frames.** At 0.1 fps during a load, that is ten minutes, so the cache never shrinks when it most needs to. An age in **time** (for example 2 s), or one that scales with the frame rate, would let a load stay near the limit.
- **Without readable PSI, the stand-in never reaches 15 %** here, even at 2.6–3 GiB of swap. A trigger on **MemAvailable** (for example under ~800 MB, or a share of MemTotal) might be a better emergency signal on phones that hide PSI.
- **At 4 frames the cache thrashes.** Something like "don't evict again an image re-made in the last N seconds", or the futile hold measured in time, might keep the working set without the fault storm.

**The bigger lever is still the pools.** With 512 MiB parts they hold ~1.6 GiB. With the low-RAM 64 MiB the picture goes black (ranges across two parts are skipped). Peanuts Native's part join (`DM_VK_PLACE_JOIN_MB`, `vka_mem.c` `join_cap`) would let 12 GB phones keep small parts. That should cut a good part of those 1.6 GiB, which is about the gap between what the forest needs and what is available.

I haven't tried `DM_VK_IMG_GPU_AVAIL_MB`, since the docs say GPU-written images come back empty. Tell me if a value is worth testing here.

Logs: `0400486024DEC000-20261202-154928.log` (run 1), `-20261202-160039.log` (run 2), `-20261203-002101.log` (run 3), `-20261203-005402.log` (run 4), attached.
