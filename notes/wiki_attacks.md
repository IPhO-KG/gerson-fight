# Hammer of Justice according to Deltarune Wiki (https://deltarune.wiki/w/Hammer_of_Justice)

Retold in my own words, with numbers. Check against the videos (notes/video2.md).

## Damage
- ceil(78 * max(0, (HP - 30) / 250) + 12), where HP is Susie's current HP; then her defense; final damage is not below 5.
- DEFEND: -33%.
- Checked against video 2: 148->116, 66->50, 52->41 (defense 8). Doesn't match: 43->11, 35->24, 24->14 (other attacks?).

## TP
- Block with the axe: 0.5% (1% if the axe was turned right before the hit). In the game: +1 per block, as the user asked.
- FIGHT always 24% TP. DEFEND 16%. Rude Buster gives no TP.
- OKHeal 85%, -1% after the first use and then every third use, at least 80%. In video 2 it is 83%.

## Stars (Gerson's "impression"), drawn above his head
- FIGHT +4, OKHeal +9, successful Rude Buster counter +8, failed counter +6 (and damage), DEFEND 0.
- Surviving attack 17 +30, 18 and 19 +24 each, 20 +20.
- Attack 21 (finale) starts as soon as stars >= 84. The fight can only be won after attack 21.
- On screen one star sprite = 2 points: FIGHT shows 2 stars (recording 77539dab 30.83 s), a successful rally shows 4 (6468f8fe 6.4-6.9 s).
- Hint lines at 25/50/75 stars (first time only).
- Losing resets the stars and HP.

## Rude Buster
- Gerson reflects it; you must hit it back (Z/Enter/X). Each new use adds +1 exchange, up to 3.

## Items
- Gerson takes any item (Susie gets nothing).

## Order of attacks (strictly in sequence; 21 comes early when stars >= 84)
1/2  first battle only: slow arrows U U U L D R (2 = repeat if hit in 1)
3    slow 3U 1L 1D, then fast 2R 2L 1R 1L 3U            = our arrows_1 (video 1 T1)
4    fast evenly spaced arrows, slow L, second volley, slow R = arrows_2
5    U-R-U-L x3 at different speeds, axe becomes 8-directional = arrows_3
6    arrows, hammer from above, soul red, Gerson slashes down the center = arrows_timer
7    shell leaves a star trail bouncing around the board, then a star cloud from below = shell_pingpong
8    board tilted diagonally, hammers from the side, then bigger, then a huge one down the center = hammer_fountain
9    green again, arrows from several sides, normal and fast = arrows_8dir
10   arrows at varied spacing, green shell needing a second hit, two shells in a row = shells_1
11   4 fast shells, shell + 5 arrows, mirrored vertically, more arrows incl. slow = shells_2
12   3 shells, hammer knocks the soul left, Gerson slashes parts of the board, feint with a second Gerson from the right = shells_timer
13   board flattened, long slash series L->R then R->L, small safe gap = clone_rows
14   repeat of 8 = hammer_fountain
15   green; CYAN shells turn 90 deg counter-clockwise on each hit; shells and arrows, ending with very fast arrows = shells_storm (TO DO)
16   green and cyan shells with arrows between hits, then 4 fast arrows and a hammer from above (video 2, 416-429 s) (TO DO)
17   arrow rings: 5 clockwise, 5 counter-clockwise, 11 clockwise, 30 counter-clockwise (no video)
18   32 arrows from random directions, slow at first then faster (no video)
19   48 slow arrows from all directions, tightly packed (no video)
20   series of cyan shells with arrows between them (no video)
21   finale: cyan, green, cyan and a fast red shell (5 hits), green shell, hammer from the left;
     then Gerson slashes the board counter-clockwise from the top right, stay near the center = finale

## Progress on copying (video 1 = no-hit, frames /home/claude/v1f/%05d.jpg = crop 480x360 x80, 0.75 scale)
Start times of the turns in video 1 (frame appears): T1 5.77, T2 17.70, T3 31.90, T4 47.40, T5 61.17 (attack 7),
T6 83.30 (8), T7 100.60, T8 118.60, T9 139.37, T10 155.63, T11 175.03 (13), T12 192.17 (14), T13 215.07 (15), T14 238.17 (21).
In video 1 attack 16 is skipped (enough stars). Attack 16 only in video 2: 416.167 (frames /home/claude/v2f).

- Attack 15: DONE (shells_storm.lua + cyanshell.lua), blocks match to 0.07 s, positions to 5-7 px.
- Attack 16: shells interleaved in 45° steps, hits roughly: R 4.6, UR 5.1, U 5.67, UL 6.07, L 6.53, D 7.6;
  DR 8.8, R 9.25, UR 9.6, UR 9.9, U 10.25, UL 10.67, L 11.3, DL 11.8; arrows from above 12.1-12.3, then a hammer from above.
  Green shells from L (1.70, back ~2.85) and R (2.57, back ~3.7). NOT DONE.
- Attack 7 (ping-pong): Gerson flashes green (0.8-1.0), whirl, hit from the right ~1.3; the shell flies in straight lines,
  bounces off the corners/walls of the box, leaves a trail of stars that stay put (danger), Gerson as a whirl on the other
  side hits it back with a crescent (~2.2 bottom-left, ~3.6 right, ~4.4 bottom-left, 6.4 left, 7.0-7.4 right, 8.2 left, 9.0 right).
  9.2 jump up, 10.2 dive into the box, 10.4 white ring at the bottom + smoke at the sides, 10.8-12.8 star fountain from below, 13.0 end.
  The shell is white-and-green like the stars: a plain tracker gets confused. NOT DONE (needs per-frame annotation).
- Attacks 13, 21: NOT DONE. Attacks 17-20: no video, only the Wiki description.

## 1080p video (Gerson_The_Hammer_of_Justice..., frames /home/claude/v3f/%05d.jpg in GAME coordinates 640x480,
## n = round(t*30)+1; game = crop x240 w1440, scale 2.25)
Turns (frame appears): 1: 138.30, 3: 155.03, 4: 169.53, 5: 187.90, 6: 206.43 (ping-pong!) — careful: here 206.43 = attack 7,
8: 229.07, 9: 250.23, 10: 269.60, 11: 290.80, 12: 311.70, 13: 332.93, 14: 355.10, 15: 379.10, 16: 403.73, 21: 433.43.
(187.90 = attack 6 hammer-timer; 169.53 = 5; 155.03 = 4? — check: 15 turns = 1,3,4,5,6,7,8,...,16,21 → 138.3=1, 155.03=3, 169.53=4, 187.90=5?? verify by content.)
Tools: /home/claude/gridsheet.py, seg_frames.py, cmpsheet.py (mine vs original), kymo.py/kymo_ev.py (bands in the flat arena),
test/harness_cmp.lua "index,seconds" (practice, screenshots cmp_%03d at 10 fps).
Wave time offset in Kristal: an event at video time t -> timer t-0.49 (measured on the ping-pong launches).
DONE: 7 (shell_pingpong.lua), 13 (clone_rows.lua). NEXT: 21 finale (433.43), 12 columns (311.70), 16 (403.73).

## v1.11.0 (1080p re-check)
- Ping-pong (7): times/sides of bats are fixed, but each bat AIMS AT THE SOUL (1.25: soul 320,239 -> slope -0.285 vs flight -0.293;
  2.35: -0.61 vs -0.58; 5.20: -0.41 vs -0.44). Video 1 vs 1080p: same times, different Gerson spots. Bounces off top/bottom of the box.
- Dialogue: all pages transcribed from 1080p -> scripts/data/gerson_dialogue.lua (intro, 13 story scenes, finale, ending).
- Hammer fountain (8): clusters from the hand ~(440,113), vx ~-5, vy0 ~-11 px/frame, g ~0.6-0.75; each hammer its own arc;
  small (~18 px) until ~8.4 s, then ~26 px, then giant hammers.
- Rude Buster: "PRESS Z" label (red on grey) in front of Susie while the reflected beam comes in.
- Sounds: Kristal has no Gerson laugh/voice; YouTube is blocked from the workspace -> need the files from the user.
- v1.11.2 ping-pong: 2nd original video (09.51.02, offset +4.35 s): same bat times, Gerson at other spots (x 158..495).
  Shell flies at the 1080p segment speed (327,314,343,434,438,311,285,268 px/s) toward the soul, lingers ~0.3 s at
  top/bottom wall bounces (7.2-7.5, 8.0-8.33, 12.47-12.7 s), batter appears where the shell is at the bat time.
  Finale from 1080p 9.90-11.17 s: leap (sheet frames) up, slam/smash down, 2 grey ellipses, shell dunked with green trail,
  white ring R~75-100 + white clouds at the box bottom. Sprites leap_1-3, slam_1, smash_1-3 cut from the user's sheet.
