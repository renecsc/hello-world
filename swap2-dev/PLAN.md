# Swap2-Native memory work for the Mali-G720 (12 GB): plan

Base: mamcjr/Swap2-Native 0.2.2 (fb87554; was 0.2.1, 55bc818). Fork: renecsc/Swap2-Native (pending). Work branch there, never main.
Build and install: the user's Arch via Remote Control (this cloud container cannot reach dl.google.com, the .NET or python.org downloads).

## Changes, in order

1. **[upstream, next version]** Image cache idle age in time (`dm/gfx/vk_android/vka_texlimit.h`, `vka_tex.c` ~1635).
   - Today `VKTL_IDLE_FRAMES=60` is counted in frames. At 0.1 fps during a load, that is 10 minutes.
   - Add a time floor/ceiling (e.g. `DM_VK_IMG_IDLE_MS`): an image goes once it is unused for N frames **or** M ms, whichever comes first, with a minimum of a few frames (`VKTL_KEEP_FRAMES`).
2. **[upstream, next version]** MemAvailable emergency trigger (evict when under the RAM reserve, 1/8 of RAM on 12 GB) (`vka_tex.c` ~1494–1503, `vktl_fault_psi`).
   - The major-fault stand-in stayed at 4.5–7.2 % with 3 GiB swapped. Its shrink mark is 15 %.
   - Add: MemAvailable under `DM_VK_IMG_AVAIL_MIN_MB` (default ~900 on 12 GB) counts as hard pressure (short idle age).
3. **Don't evict again an image remade recently** (churn guard measured in time).
4. **Drop the finest mip of large sampled textures under low RAM** (upstream has decoded BC on Arm's driver on its Mali list; PanVK textures not covered) (Hookshot's low-VRAM rule as an idea, reimplemented: Hookshot is GPL, Swap2 is MIT).
   - `img_create_` already supports `base` (an image starting at a coarser level; used for sparse textures, `vka_tex.c` ~440–560). Views already map texture levels to image levels (~2380).
   - Needed: the dense upload path (`upload_`, `upload_mt`, row re-uploads, `bc_copy`) must read guest level `lv + im->base`, not `lv`.
   - Eligible: CPU-backed sampled textures only (no COMPRESSIBLE/IMAGE/LINEAR, no render targets, not 3D), levels >= 2, size over a threshold (e.g. 4 MiB of level 0).
   - Env: `DM_VK_TEX_DROP_MB` (0 = off), `DM_VK_TEX_MAX_DIM`.
5. ~~Port the part join~~: **done upstream in 0.2.2** (Banana Native's join, `DM_VK_PLACE_JOIN_MB`, default 256). 0.2.2 also purges the allocator after prewarm (`DM_VK_PREWARM_PURGE`) and needs a kill from outside twice before a pipeline is marked deadly. First test 0.2.2 without `DM_VK_PLACE_PART_MB=512`.

## Test

- Package `com.swap2native.test` installs beside the official app. Copy the prepared pack from `com.swap2native` with adb.
- Same Kokiri Forest save. Compare against run 4 (`-20261203-005402`): images 2.1–2.9 GiB, pools 1,625 MiB, peak 12.6 fps, frames stop after ~4 min.

## Build prerequisites (Arch)

zsh, cmake, ninja, JDK 17, .NET 10 SDK, Python 3, Android SDK (compileSdk 36) + NDK 28.2.13676358. Gradle 8.14.3 comes with the wrapper.
Stage: `peanuts/scripts/ondevice-stage.sh` (from Peanuts) shows the Linux route for `android/ondevice/build.sh`.

## Status after the developer's reply (2026-12-08), next build (not out yet)

- Arm driver: texture pool feedback works there through placeholders (0.2.3 made an image for every registered texture: 4,958).
- MemAvailable eviction: RAM short → images idle 2 frames evicted, plus a 10 s bound. Covers items 1–2.
- Prewarm malloc: idle shader modules' SPIR-V given back after 30 s (`DM_VK_MOD_IDLE_S`).
- Slow pipeline library lines name the shaders.
- Still open on our side: item 3 (churn guard) and item 4 (top-mip drop on PanVK). Measure on the next build before writing code.

## Test plan for the next build

1. PanVK, rebooted, wait 3–5 min. Env: `DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67` only (try defaults for prewarm, slots and image idle).
2. If it stalls: add `PSO_SLOTS=1`, `PREPARE_SLOTS=1`, `PREWARM=0`.
3. Arm driver, defaults: images and BC decode against 3.8 GB.
