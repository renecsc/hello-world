**0.6.4 on the Mali-G720 (POCO X7 Pro, r49p1): 3 hours at 29.2 fps with no crash. The memory growth is mostly gone. One thing worth a look: the learned global-memory ranges cycle all session**

Thanks for 0.6.x. This is a 3 h 2 min session (23:47 to 02:51) on the system driver, 30 fps mode, RAM saving on, with `LARECOMP_WT_FAULT_RUN_KB=256` and `LARECOMP_VK_SPLIT_US=0`. `BC -> ASTC 4x4: BC1=on BC3=on BC5u=on`.

**Against my 0.5.3 session (1 h 50 min):**

| | 0.5.3 | 0.6.4 |
|---|---|---|
| fps mean / median / 10th percentile | 25.8 / 25.4 / 21.3 | **29.2 / 29.9 / 27.1** |
| `[framepace] 20 fps … trying 30 again` | 81 episodes | **15** |
| malloc in use | 520 → 962 MB in 1 h 20 min (~290 MB/h) | 415 → 651 MB in 2 h 55 min (**~80 MB/h**) |
| command shadow pages | 77 → 190 | 67 → 92 |
| live compute programs | 25 → 307 | 44 → 191 (now capped at 1000) |

Memory mappings level off at ~15.4k. Stale actors were ignored 8 times, with no crash.

**1. Learned global-memory ranges cycle all session (`gres_learn`, `GL_MAX 16`).** This driver has neither placed maps nor host import, so it runs in gcopy mode.
- The log has **2,973** `global memory: shaders reach heap … goes in every table` lines, for only **200 distinct ranges**. The top ones are learned again 130–165 times each, for example `979e0000+50000` ×165 and `97aa0000+50000` ×155.
- So the 16-entry list keeps pushing out ranges the game still needs. According to the comment in `gres_learn`, each relearn means a miss first (zeros read: dark lighting, wrong shadows) and then a new arena slot.
- A larger list (64–256), or dropping the least recently missed range instead of the oldest, might remove most of these misses on Mali and Xclipse.

**2. The slow spots are GPU-bound and heavy on dispatches.**
- 521 of the 5,436 two-second windows are under 27 fps. In those, the render thread waits for the GPU for **362 ms per 2 s** (14 ms in the windows at 29.5+), and there are about **2× the dispatches**: ~50 a frame against ~28. Draws and passes are about the same.
- The 20 fps episodes report 35–45 ms of work.
- I can run `LARECOMP_GPUPROF_AT` in a heavy area if a per-pass profile helps.

**3. Heap through CPU copies on this driver.** Swap2-Native 0.2.1 measured this same driver (r49p1, Mali-G720):
- the opaque-fd export fails: `export allocation failed (-8)`;
- an **Android hardware buffer** alias passes their checks with "CPU use rarely": a fixed alias both ways, mprotect, and 8 GPU copies, with a device address. With "CPU use often", the GPU didn't see the CPU's writes.

`vk_heap_place` only tries an opaque fd, or a dma-buf with `LARECOMP_VK_MEMFD_DMABUF=1`. An AHB variant might let the "game memory through a shared file" option work on r49p1 Malis. Both projects are MIT. I'll try the shared-file option with the dma-buf variable and report what the log says.

Log: `botwrecomp-log.txt`, 0.6.4, 3 h (attached).
