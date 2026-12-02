**0.2.1 on the Mali-G720 with Arm's own driver (r49p1): the hardware-buffer alias passes with CPU use rarely. Next blocker: decoded BC textures run the phone out of memory before Kokiri Forest is drawn**

Same phone as in my issue: POCO X7 Pro, Mali-G720 MC7, 12 GB (MemTotal 11,312 MiB). This run used the system driver, `v1.r49p1-03bet0`, driver version `0xc401000`. I loaded a save in Kokiri Forest. Additional environment was the same as in the issue (`DM_VK_PLACE_PART_MB=512`, one PSO slot, one prepare slot, no prewarm, `DM_VK_DISPATCH_SKIP_KEY=1bba09ec4bc8ff67`).

**The 0.2.1 fix works on a Mali.** As far as I know, this is the first log of it on one:
```
exported guest memory alias: unavailable (export allocation failed (-8); DM_VK_FD_ALIAS=0: off)
hardware buffer guest memory alias: on (passed: fixed alias both ways, mprotect, and 8 GPU copies, with a device address (CPU use rarely; with CPU use often: the GPU does not see the CPU's writes to the alias (round 0, word 0)); DM_VK_AHB_ALIAS=0: off)
```
Readiness passes, and the game boots, plays its opening and reaches the title (up to ~35 fps). Before, nothing was drawn on this driver.

**What stops it now: the BC decode.** This driver has no `textureCompressionBC`, so every BC texture is decoded on the CPU into RGBA8 / R8 / RG8, 4–8× the size of the blocks.
- Loading the save, the decode reached `32768 uploads, 969.7 MiB of texels, 2468 ms` (~390 MiB/s).
- The renderer's images went to **3,102 MiB (3,632 images), then 3,700 MiB (4,922)**, of which only **~322–327 MiB were GPU-written**. Most of it is decoded textures.
- Entering the forest, one frame took 42 s (`new pipelines 40 … 14096.4 ms`, `9615.5 waiting for the recording`). Available memory fell to 248–565 MiB, with 2.6 GiB of the process in swap.
- On screen: black, with the loading icon bottom right. Then Android closed it (digest: out of memory), so the forest was never drawn.

For comparison, with PanVK (which has BC) the forest is drawn, and images stayed around 1.3–2.3 GiB there.

The docs already name the way out (rendering.md, "BC textures on a GPU without them", Limits): **transcoding into ASTC**, which every Mali has, or **dropping the finest mip level** of decoded textures. Either would probably let the Arm driver fit in 12 GB. A launcher option to drop the top mip of decoded BC textures on Mali/Xclipse would already be something I can test. A switch to decode BC1 into a 16-bit format, accepting a slight loss, might also help.

Other red lines on this driver, for the list:
- `draw with a stage-0 shader 801831711ec757f4 that writes memory, on a device without vertexPipelineStoresAndAtomics: its writes may be lost`
- `texture pool reads: the device has no null descriptors (robustness2 nullDescriptor)`
- `ADPF graphics pipeline session of 4 threads not made (16)`

Log: `0400486024DEC000-20261202-154157.log` and its digest (attached). I'll test PanVK on 0.2.1 next, for the image-cache changes (`img_park`, `img_supersede`), and report.
