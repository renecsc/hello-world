**v1.1.9 on Mali-G720 MC7 (POCO X7 Pro, Dimensity 8400, 12 GB, Android 16): works with Swap2-Native, fewer memory maps; some pipelines take ~1 minute to compile**

Tested with Swap2-Native 0.2.4.1 and The Legend of Zelda: Ocarina of Time (Switch 2), against v1.1.8 on the same phone and save.

**What works**
- The driver loads. Swap2's guest-memory check passes (`exported guest memory alias: on`: fixed alias both ways and mprotect), and the game draws.
- Fewer memory maps: Swap2's peak count was 33,229–34,631 of 65,530 on v1.1.9, against 38,570–38,719 on v1.1.8. The maps outside the game's memory went from ~20,400 to ~16,000. This matches the "far fewer memory mappings for large shaders" note. One caveat: the v1.1.9 runs had fewer pipelines built, because their cache wasn't warm yet.

**Slow pipeline compiles**
- Most cache-miss pipelines take 0.1–0.3 s, but a few take 47–66 s:

| Vertex / fragment shader (Swap2 keys) | Time |
|---|---|
| `f8ead72a83b146b7` / `8b9969b6e9e86fda` | **66.2 s** |
| `fe056d180ca08cc1` / `1c8c557bb8d200e6` | 61.4 s |
| `ea07a4c30eb1ff0e` / `53531d1314483cca` | 61.2 s |
| `4475744fc4d06943` / `e120c577c84435f6` | 59.2 s |
| `1e85a147a97f7ebd` / `e2f868a2799ed178` | 47.6 s |
| `86c334c437f15552` / `47eb514f6d5e9faf` | 47.4 s |
| `1d70ec9618fda007` (pre-rasterization) | ~15 s |

- **It isn't only memory pressure.** The 66 s one ran with **5.2 GB available and ~60 MB in swap**. The others ran with 1.4–4.4 GB available.
- **The vertex and fragment times are almost identical** in each case (for example 66,137 / 66,187 ms). That looks more like waiting on something shared than compiling, maybe a lock when 4 pipelines compile at once (Swap2's prewarm runs 4 in parallel).
- I saw similar times on v1.1.8 during a full pipeline warm (25–63 s; that warm took ~5 hours for 3,666 pipelines). So this may not be new in v1.1.9.

If it helps, I can rerun with one compile thread (`DM_VK_PREWARM_CONCURRENCY=1`) to check whether the long times go away, or send shader dumps for these keys. Thanks for the driver.
