**Crash at f_100d401a8 right after "a stale actor in the target manager was ignored" (0.9.2, Mali-G720, 1.9.0, Recompiled)**

POCO X7 Pro (Mali-G720 MC7, 12 GB), Android 17, stock driver r49p1. 0.9.2, game 1.9.0, 30 fps mode. The crash came ~25 minutes into the session, in an ordinary scene (~25 fps, nothing unusual in the frame lines).

The stale-actor check catches an actor, and a few microseconds later the game crashes in another function, with a garbage pointer in x0:
```
19:57:28.355 [game] a stale actor in the target manager was ignored (1 so far)
19:57:28.356 *** SIGSEGV code 1 (not mapped), write 0
19:57:28.373 *** signal 11 accessing 0x384ab43f800064
    host pc 7a3089f3bc (f_100d401a8+278)
    host lr 7a3089f3b4 (f_100d401a8)
guest: sp=33ffffa40 lr=100d402c0
  x0  ec384ab43f800000
guest frames: 100c54264 100c43c0c 100c5e624 100c55a9c 100e95b44 100e95b5c 100e95b5c 100e95b5c 100e95afc 101126900 101126690 100e95398 100c61e0c 104110f34
```

- **Same function as before:** I hit a crash at `f_100d401a8`, also right after a stale-actor line, on 0.5.3 (after ~2 h, using the Sheikah Slate). The nine guarded sites of 0.5.4 (`STALE_ACTOR_SITES`, 1.9.0: `…120bc40`, `…120c740`, `…120ccdc`, `…0dea400`, `…120c780/7f0/80c/830`, `…0bbb670`) don't include `100d40xxx`. So this looks like one more site of the same family, reading the stale actor's link after the target manager has already been guarded.
- I didn't see a newer fix for this address in 0.9.3–0.9.5's notes. Sorry if I missed one.

Log attached (`botwrecomp-log.txt`, 0.9.2).
