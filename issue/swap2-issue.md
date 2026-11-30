# Swap2-Native issue — Android bug form (paste each block into its field)

## Title

Ocarina of Time on Mali-G720 + PanVK: one compute shader costs 186 ms/frame, low-RAM part size blacks out the scene, ~2 GB left by parallel PSO builds, renderer images grow past the limit

## What happened

Ocarina of Time boots, plays the intro and reaches Link's house on a Mali-G720 with PanVK, which never happened before 0.2.0.x. It is slow (about 3–5 fps in the Kokiri Forest intro) and the phone is always at the edge of its memory. I measured each problem with the launcher's own diagnostics over 9 runs and found a setting that works around each one. The env lines below go in **Game settings › Additional environment**.

**1. One compute shader takes about 186 ms of GPU per frame on PanVK.**
- Shader: `1bba09ec4bc8ff67` (`AglShader.sharcb#BAHS@0x18b2d0`, local size 16×16×1).
- It is dispatched once per frame as 4×4×6 groups, which looks like a cube-map filter.
- With `DM_VK_GPUPROF=30`, `DM_VK_GPUPROF_DRAWS=1` and `DM_VK_DISPATCH_ORDER=1`, it took **178–190 ms in all 17 profiled frames**, out of 335–345 ms of GPU per frame. Without `DISPATCH_ORDER`, it sits in a batch of ~114 dispatches that measured ~151 ms in total.
- With `DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67`:
  - scene GPU time per frame drops from 250–540 ms to ~110–120 ms;
  - fps goes from ~2.5 to ~5;
  - **I saw no visual difference.** The lighting artifacts in point 6 were already there with the shader running.
- Suggestion: a profile or driver rule that skips this dispatch on PanVK, the same way the volume fog is turned off with `DM_VK_DISPATCH_OFF`.

**2. With the 12 GB low-RAM part size (64 MiB), the picture goes black after the intro.**
- Buffers that land across two placed parts are skipped (`vka_mem.c`: "across two of its parts … draws that need it in one piece are skipped").
- `DM_VK_PLACE_PART_MB=1024` brings the picture back, but placed pools then take ~1.2 GB.
- `DM_VK_PLACE_PART_MB=512` also works, with no black screen, and saves some of that memory.
- Peanuts Native already solves this by **joining the parts** at the next submission:
  - `vka_mem.c` `join_cap`, `DM_VK_PLACE_JOIN_MB`, default 256 MiB;
  - a per-game `place_join_mb` key; NieR:Automata uses 512 (their issues #394 and #651);
  - write-up in their `docs/reference/memory.md`, "A range given to the GPU across two placed parts of a pool".
- Porting that would let 12 GB phones keep small parts and still have a picture.

**3. Parallel pipeline builds leave ~2 GB of malloc memory reserved for the rest of the session.**
- Defaults, 4 slots plus prewarm of 3,666 pipelines:
  - `malloc in use` peaks at **2,374.8 MiB** during prewarm (PanVK's compiler);
  - `mapped by the allocator` then stays at **~2,680–2,700 MiB** for the whole session, even when in-use memory falls to ~580 MiB;
  - 1,367 pipelines live;
  - Android killed the game (out of memory) after the forest scene.
- With `DM_VK_PSO_SLOTS=1`, `DM_VK_PREPARE_SLOTS=1` and `DM_VK_PREWARM=0`:
  - `mapped by the allocator` stays at **342–497 MiB**;
  - 663 pipelines live;
  - no out-of-memory kill.
- Suggestion: on PanVK and on devices with 12 GB or less, use one compile slot by default and/or skip prewarm, or trim the allocator after prewarm.

**4. Renderer images grow well past the image-cache limit.**
- The low-RAM limit is 1,280 MiB, but renderer images reach **2.0–3.0 GiB** (~900–1,000 MiB of them GPU-written).
- In the scene, many frames make **50–70 first texture uploads (~35 MB, 45–55 ms)**. Frames with only 3–10 uploads take ~160–170 ms instead of ~300 ms.
- One summary line reads: `556 slots made for a read (556 images made, 17086.4 MiB, 532 of them for an ID made before: evicted and read again)`.
- `DM_VK_IMG_LIMIT_MB=2048` gave a small gain (up to 6 fps) but left even less free RAM, so it is not a fix.

**5. Loading Link's house takes 6 minutes and looks like a hang.**
- At the end of the intro (Navi enters the house), one frame took **359 s** (`longframe frame 5385 … whole frame 359106.0 ms`). The game then continued normally.
- At that point the process had ~2.7–3.4 GiB in swap, ~100–800 MiB resident, and the system had ~400–1,000 MiB available.
- In the earlier runs I closed it after ~30 s, thinking it had hung.

**6. Visual: white silhouettes and white shards.**
- Link, Navi's path, the fence and the house entrance are drawn as overexposed white shapes, with broken white triangles and lightning-like lines (screenshots attached). It looks like an effect or bloom input saturating to white or NaN on PanVK.
- Separately, these pipelines fail with `-3` every run because an earlier run marked them as having "crashed or killed this driver". Several of those earlier runs ended in an Android out-of-memory kill, so the mark may come from the low-memory killer rather than a real driver crash:
  - `41413fdd0a263228`/`ce41e4e6a872c92d`
  - `a52459449817e3fd`/`0ce03a06a179691d`
  - `e8510b5a96b22faf`/`ad5e7431a6a24c04`
  - `62c61c32f7ec0676`/`da5ea9f68e0a46ef`
  - `edb60020a3616b09`/`d9fc94aa3e668661`
  - `dcc71f7918022647`/`7feb0d5497a5c748`
  - pre-rasterization `b1f06157308e3b22`
- Suggestion: if an LMK kill can mark a pipeline this way, do not count a low-memory kill as a driver crash, or retry the build once.

**7. Lowering the scene resolution does not help on this GPU.**
- Going from the 720p preset (976×549 passes) to 480p (683×384) did not change fps (~5 → ~5, then ~3.5 once memory fills).
- After point 1, this GPU is not limited by pixel work but by memory and uploads.

**8. Smaller launcher issues.**
- The scene-resolution message, and the overlay folder `overlay/<id>/scene_720p`, always say "720p", whatever preset is chosen. The real scale is applied (the pass sizes change), so only the label is wrong.
- The readiness check / self-test does not pass the selected custom driver (`DM_VK_DRIVER` is not set in `SelftestActivity`), so it always tests the system driver.
- With the system Arm driver (r49p1), the memory alias fails: `exported guest memory alias: unavailable (export allocation failed (-8))`. `vka_fd_alias.h` only tries `OPAQUE_FD`. A `DMA_BUF` export fallback might make the system driver usable.
- `nvnCommandBufferShadingRateImagePalette` and `nvnCommandBufferBindShadingRateImage` are unimplemented and are called hundreds of times per run (323 in the last log).

**Best working set so far (Additional environment):**
```
DM_VK_PLACE_PART_MB=512
DM_VK_PSO_SLOTS=1
DM_VK_PREPARE_SLOTS=1
DM_VK_PREWARM=0
DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67
```
Settings: Foliage off, RAM saver on.

## Phone

POCO X7 Pro

## Chip and RAM

MediaTek Dimensity 8400 Ultra, Mali-G720 MC7, 12 GB (MemTotal 11,312 MiB)

## Android version

Android 16 (SDK 36), HyperOS

## GPU driver

Custom

## Driver version, if custom

PanVK faux123 v1.1.8 (Mesa 26.3.0-devel, git-b50c318cbc), Vulkan 1.4.363, driver ID 20

## Game title ID and version

0400486024DEC000 (The Legend of Zelda: Ocarina of Time), v131072

## Swap2-Native release

0.2.0.2-beta (4579e76)

## Readiness check result

PASS (with PanVK faux123 v1.1.8)

## Log

(attach `0400486024DEC000-20261130-182640.log`: the run that reaches Link's house, with the 359 s frame; and `0400486024DEC000-20261130-171039.log`: the GPU profile with DM_VK_DISPATCH_ORDER=1 that isolates 1bba09ec4bc8ff67)

## Anything else

Other logs I can attach on request:
- `-135152`: defaults; prewarm malloc peak and out-of-memory kill.
- `-143657`: one compile slot, no prewarm.
- `-150249`: GPU profile without DISPATCH_ORDER.
- `-172325`: with the dispatch skipped.
- `-174749`: 480p scene.
- `-180951`: DM_VK_IMG_LIMIT_MB=2048.

Thanks for the port. It is the first time this game runs on a Mali phone at all.
