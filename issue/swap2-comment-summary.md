**Follow-up on 0.2.1: the Arm driver now passes the alias, and the image cache rules on PanVK (same phone, 12 GB)**

Same POCO X7 Pro (Mali-G720 MC7, MemTotal 11,312 MiB, `/proc/pressure/memory` not readable). Kokiri Forest save, with the environment from the issue (`DM_VK_PLACE_PART_MB=512`, one PSO slot, one prepare slot, no prewarm, `DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67`) and the profile's `img_park 30` / `img_supersede` on.

**1. Arm's driver (r49p1): the hardware-buffer alias works, but decoded BC textures run out of memory.**
- `hardware buffer guest memory alias: on (passed … CPU use rarely …)`. The fd alias still fails with -8. The game reaches the title (~35 fps); before 0.2.1 nothing was drawn on this driver.
- No `textureCompressionBC`, so BC is decoded on the CPU: `969.7 MiB of texels` while loading the save. Images go to **3.1–3.7 GB, only ~0.3 GB of them GPU-written**. Entering the forest: one 42 s frame, then an out-of-memory kill.
- Suggestion: the ways out already named in rendering.md, **ASTC transcoding** or **dropping the top mip** of decoded textures, even as a launcher option.

**2. PanVK: the 60-frame idle age never evicts during a load, and 4 frames thrashes.**

| Run | Idle age | Evicted / made again | Images | Result |
|---|---|---|---|---|
| 1 | 60 (default) | 62 / – | 2.5–2.7 GiB | out-of-memory kill before the forest |
| 2 | 4 | 2,700 / 1,730 | 1.7–2.2 GiB | still loading after 2 min |
| 3 | 4, after debloat | 41,660 / 37,770 (**91 %**) | 2.0–2.8 GiB | forest at ~5 fps, then ~1 fps for 15 min |
| 4 | 30, after debloat | 5,440 / 2,680 (**49 %**) | 2.1–2.9 GiB | forest up to **12.6 fps**, then frames stop after ~4 min |

- At ~0.1 fps during a load, 60 frames is about ten minutes, so the cache never shrinks when it most needs to.
- The pressure stand-in (major faults, since PSI is not readable) stays at **4.5–7.2 %**, even with ~3 GiB of the process in swap. So the 15 % emergency mark is never reached.
- In runs 3 and 4, the end is the same: available ~0.5 GB, the process at ~100 MB resident with ~3 GiB swapped, and thousands of major faults per frame.

**Where the memory goes:** placed pools ~1.6 GiB + images 2–2.9 GiB + the game itself. That is roughly 6 GB, against the ~5.4–6.2 GB this phone can give, even after removing apps.

**Suggestions:**
- An idle age in **time** (or scaled by the frame rate) instead of frames.
- A **MemAvailable** trigger (for example under ~800 MB) when PSI can't be read.
- Don't evict again an image that was re-made in the last few seconds.
- The biggest lever: **Peanuts Native's part join** (`DM_VK_PLACE_JOIN_MB`, `vka_mem.c` `join_cap`). It would let 12 GB phones use 64 MiB parts without the black screen and cut a good part of the ~1.6 GiB of pools. That is about the gap.

Is `DM_VK_IMG_GPU_AVAIL_MB` worth trying here? The docs say GPU-written images come back empty.

Logs attached:
- `0400486024DEC000-20261202-154157.log` + digest (Arm driver)
- `-20261202-154928.log` (run 1)
- `-20261202-160039.log` (run 2)
- `-20261203-002101.log` (run 3)
- `-20261203-005402.log` (run 4)
