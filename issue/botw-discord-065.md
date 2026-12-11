**BOTW 0.6.5 on POCO X7 Pro (Mali-G720 MC7, 12 GB), Android 17, stock r49p1: ~30 fps at 1x + 1080 output**

Settings: 30 fps mode, Internal resolution 1x (scene 1600x900, the game's own DRS dips to 1280x720), Output 1080, SGSR1, RAM saving on.

• Session 1 (2 h): mean 29.6 fps, median 30.0, 10th percentile 28.6. Only 3 `20 fps … trying 30 again` episodes. GPU wait 3.5 % of the time.
• Session 2 (16 min, heavier scenes, 120–200k draws per 2 s): mean 29.3, 10th percentile 26.1, 1 episode.
• On 0.6.4 the same settings gave ~25–27 fps with drops to ~20. Android 17 brought a new r49p1 driver build too, so I can't split the gain between the two.
• Memory is steady: malloc +~65 MB/h. No crash.
• Learned global-memory ranges were relearned 204 times in 2 h (2,973 in 3 h on 0.6.4).

Thanks! Next I'll try the AnTuTu APK in the same area. Logs attached.
