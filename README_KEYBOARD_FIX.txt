MARIO - debug / fix notes
=========================
Build : build.bat   (nasm mario.asm -f bin -o MARIO.COM)
Run   : DOSBox ->  MARIO
        (tip: if it feels slow in DOSBox, set  cycles=max  in dosbox.conf)

Controls: Left/Right = move, Space = jump, Shift = run, P = pause, Esc = exit,
          Enter / Space on the menus.

BUGS FIXED (all verified by running the program in an x86 emulator)
-------------------------------------------------------------------
1. Mario could not move right (main "no movement" bug)
   GetTile() already subtracts HUD_OFFSET_Y, but ResolveHorizontal and
   ResolveVertical added HUD_OFFSET_Y again. Collision looked one tile row too
   low: at the start Mario's body was "inside" the ground row, so every step to
   the right was cancelled, and after a jump Mario hovered 16px above the grass.
2. Position update used  adc [world_x], ah  (a BYTE add, no sign extension).
   Moving left added +255 instead of -1 and walking past x=255 wrapped to 0.
   Now: sign-extend (cbw) and add as a 16-bit word (world_x, world_y, death arc).
3. Wall snapping was off by one pixel/tile edge case (Mario could stick in walls).
4. FillRect stored its locals at [bp-2]/[bp-4] = the saved AX/BX slots and
   corrupted the caller's registers. Locals moved to [bp-16]/[bp-18].
5. InstallInterrupts leaked ES (INT 21h/35h returns ES:BX). ResetEnemies then
   copied into the wrong segment, so NO enemies existed in the first game.
   ES is now preserved and ResetEnemies sets ES itself.
6. After the keyboard hook is installed the BIOS never sees keys, so
   "LIFE LOST", "GAME OVER", "LEVEL COMPLETE" and the title menu (all INT 16h)
   froze the game forever. EnterBiosInput/LeaveBiosInput now hand the keyboard
   back to the BIOS for those screens and re-install the hook afterwards.
7. A premature end-of-level teleport in ResolveVertical stopped CheckFlagPole
   from ever showing LEVEL COMPLETE. Removed.
8. The pit was not deadly (row 11 was solid under it). Pit is now open.
9. Pressing P while dying could set game_state to TITLE. Pause now toggles
   only PLAYING <-> PAUSED.
10. Mario could walk off the left side of the map. Clamped at x = 0.
11. Very short taps of Space / P (shorter than one 18 Hz game tick) could be
    missed. The keyboard ISR now latches them.

ROUND 2 (jump / game over / slow PC)
------------------------------------
12. Jump: Space, Up arrow, W, Z and X all jump now (Up arrow was not mapped).
    An early release gives a medium hop (not a tiny one).
13. Timing: the game now runs one update per elapsed timer tick (up to 18 per
    drawn frame). On a slow DOSBox the game keeps its speed instead of going
    into slow motion, so jumps/movement behave the same on every PC.
14. Speed: 1x text is plotted straight into the frame buffer instead of one
    FillRect call per pixel (about 1/3 less work per frame).
15. GAME OVER scoreboard: FINAL SCORE value, BEST SCORE (this session), COINS
    and "PRESS ENTER". Before, only the words FINAL SCORE were drawn.
    LIFE LOST screen shows "LIVES LEFT" and "PRESS ENTER".
16. Score digits were printed reversed (1350 showed as 053100). Fixed.
17. Title screen: controls hint added, team line no longer overlaps the border.
