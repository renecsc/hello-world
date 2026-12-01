**0.5.3 on the Mali-G720 (POCO X7 Pro): a 1 h 50 min session with no crash, but malloc grows ~290 MB/h, mostly outside what the runtime counts**

Thanks for picking up the earlier notes. This is a follow-up from a long session on 0.5.3 with the system driver (r49p1). Settings: `LARECOMP_WT_FAULT_RUN_KB=256` and `LARECOMP_VK_SPLIT_US=0`, RAM saving on, 30 fps, SGSR 1 to 720p (scene 1500x675).

**It is stable.** 1 h 50 min, closed by me. Mean 25.8 fps, median 25.4, 10th percentile 21.3. Mappings level off at ~16.5k (4,933 → 11,452 at 27 min → 16,578 at 1 h 42 min), far from the 65k limit.

**But malloc keeps growing at a steady rate, mostly in memory the runtime's own counters don't cover.** From the 5-minute `[android] malloc …` lines:

| Time | malloc in use | shader modules + pipelines + images (grown) | buffer cache | command shadow pages (×512 KB) | **not accounted** |
|---|---|---|---|---|---|
| 0:22 | 520 MB | 100 + 120 − 27 | 113 | 77 (~39 MB) | ~175 MB |
| 0:42 | 549 MB | 144 + 128 + 6 | 119 | 84 (~42 MB) | ~110 MB |
| 1:02 | 635 MB | 142 + 134 + 28 | 107 | 113 (~57 MB) | ~167 MB |
| 1:22 | 808 MB | 163 + 145 + 39 | 118 | 150 (~75 MB) | ~268 MB |
| 1:42 | 962 MB | 150 + 155 + 42 | 112 | 190 (~95 MB) | **~408 MB** |

- After the first ~40 minutes, the counted parts are almost flat: graphics pipelines stay at the 1,200 cap and the buffer cache at ~110 MB. The unaccounted part grows by **~290 MB per hour**. The driver's own allocations would show up this way (command pools, descriptor pools, per-pipeline state), but I can't tell which from the log.
- Live compute programs grow without a limit: 25 at 7 min, 139 at 42 min, 307 at 1 h 50 min. `pipe_evict` only trims graphics pipelines, and the compute cache is emptied only on reset. The `compute` malloc counter stays near 0 (−5 to +3 MB), so this may not be the source. Still, it's the only cache here with no bound.
- Command shadow pages (512 KB each, never freed) go from 84 to 193, i.e. ~95 MB at the end. That's not much, but it also only grows.

**Why it matters.** In the session before this one, I left the game in the background for a while. HyperOS killed it 27 min later (`normal_mem_pressure`, PSS 3,059 MB; it was 3,162 MB when it went to the background). At the rate above, a 3–4 hour session in the foreground would probably reach the same point. A trim of the driver's pools (for example, resetting command pools periodically, or `vkTrimCommandPool`), and a cap for compute programs like `pipe_keep`, might be worth trying. I can run a build with more counters if that helps.

**Frame pacing, for reference.** In the 30 fps mode, the game spent **825 s of 6,640 (12 %) at interval 3 (20 fps)**, over 81 `[framepace] 20 fps … trying 30 again` episodes, with frame work averaging **41.4 ms** in them. The escape works as intended (every episode tried 30 again). The heavy areas simply don't fit 33 ms on this GPU.

I'll move to 0.5.4 next for the stale-actor fixes (I hit the Sheikah Slate one on 0.5.3 after ~2 h, at `f_100d401a8`, right after `[game] a stale actor in the target manager was ignored`), and report whether it holds over a long session.

Log: `botwrecomp-log.txt`, 0.5.3, 1 h 50 min (attached).
