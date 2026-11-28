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
