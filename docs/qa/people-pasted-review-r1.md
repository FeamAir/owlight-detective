# Check: do the people look "pasted in"? Review r1

Reviewer: independent visual review (UI/UX and art director). I did not make these figures.
What I looked at: `game/art_src/painted/chars/all_people_check/sheet_01..05.jpg` (51 tiles), `before_after_r6.jpg`, and the owner's phone screenshot of the hall (before the fix).

**Limits of this review.** I had no way to crop or zoom in this session, so I judged every tile at sheet size (about 780 px wide per tile). In tiles where the figure is small (kitchen, billiards, gallery, fountain), I could not judge edge halos or fringes down to the pixel. For those I judged only brightness, warmth, light direction, scale and overlaps. Before sign-off the artist should send 1:1 crops (figure plus 200 px around it) of every placement marked minor.

## Summary

| Verdict | Tiles |
|---|---|
| OK | 7 |
| minor | 31 |
| pasted | 9 |
| not visible (figure cannot be found in the tile) | 4 |
| **Total** | **51** |

What changed since the owner's screenshot: the yellow disc under Veronica's feet (the clearest "pasted" sign in that screenshot) is gone in the r6 "after" version. The kitchen, the gallery and the Doctor's figures also got darker and warmer. That helped. The main problem that is left is not the shadow disc but **flat, frontal "studio" lighting**. Almost every figure is lit evenly from the front, while the rooms have strong side light from windows and sconces. So there is no lit side and no shade side, no rim light against a window, and no cast shadow in the direction the light falls. Against the painted rooms this reads as a sticker.

### Worst 5
1. **martha_hall / martha_hall_keys @VP-HALL-1** (hall9, hall_end4, hall_end5, hall_supper, hall6). She is the biggest figure in the game and the first one the player sees. Her white apron is the brightest thing in the room apart from the windows, she is lit flat from the front, and there is no cast shadow, even though the floor has strong sun patches from the left window.
2. **ver_boud @VP-BOUD-1**. Dark, saturated red on a light, soft cream room, with hard cutout edges. She stands right in front of a door, but the sconce on the left casts no shadow of her onto the door or wall.
3. **ida_lib @VP-LIB-1** (lib11, lib10, lib6). The "desk" in front of Ida is a flat box seen straight on, with no top plane and no perspective, in a wide-angle room. Both read as a cardboard cutout.
4. **martha_porch @VP-ALLEY-1/2, veronica_fount + felix_fount @VP-ALLEY-2**. I cannot find the figures in these tiles at all (they may be hidden behind the fountain or statue, at the wrong yaw, or simply missing). This is either a broken placement or a bad check tile. Needs checking.
5. **veronica_stairs @VP-HALL-1** (the owner's screen). The disc is gone, but the figure is still cooler and greyer than the warm hall, lit evenly, with no side light from the right window. She is also about 5-8% too tall compared with the doorway to the east corridor.

## Table

| # | id (tile) | placement | verdict | issue | fix |
|---|---|---|---|---|---|
| 1 | kitchen11 | martha_kit@VP-KIT-1 | minor | She stands against two windows (backlit), but she is lit from the front and the apron is the brightest spot in the back of the room. No shadow falling toward the camera. | Figure 15% darker, apron 25% darker. Thin warm rim light on the shoulders and head from the windows. Soft shadow 0.6-0.8 of her height, falling toward the camera (slightly to the right). |
| 2 | kitchen_end10 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 3 | kitchen10 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 4 | hall9 | martha_hall@VP-HALL-1 | pasted | Flat frontal light. The apron is lighter than the light checker tiles. Her left side (toward the window) is not lighter than her right. No cast shadow, while the floor has sharp sun patches from the left window. Sharp "photo" detail against the soft painted room. | Figure 20% darker, apron 30% darker (down to the tone of the light tiles in shade). Lighting gradient: left side +10%, right side -25%. Cast shadow falling right and back from the feet (about 40° from the camera axis), 0.8-1.0 of her height, fading out. Keep the dark spot right under the soles. Soften the edge with 1-1.5 px feather plus a light painterly blur (about 0.5 px) to match the room. |
| 5 | kitchen8 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 6 | gal7 | martha_gal_bell@VP-GAL-1 | minor | Greyish and desaturated against the orange-brown panelling; she looks ghostly. Her lower body is behind the stairwell railing, which is fine if she is on the steps, but right now it is unclear whether she stands on the floor or in the stairwell. | Warmth +10% (toward orange), saturation +15%, contrast +10%. If she stands beside the railing, move her 20-30 cm toward the camera so the railing does not cover her. If she is on the steps, darken her legs below the railing line by 20% (shade of the stairwell). |
| 7 | hall6 | martha_hall_keys@VP-HALL-1 | pasted | Same sprite and lighting as #4. The right window should light her right side, but she is lit evenly. No shadow. | Same as #4, but mirrored: right side +10%, left side -25%, shadow falling left and back. |
| 8 | gal6 | martha_gal@VP-GAL-1 | minor | Same as #6 | Same as #6 |
| 9 | ida6 | martha_ida@VP-IDA-1 | OK | Small, tone close to the room. | Nothing (maybe 5% warmer). |
| 10 | kitchen6 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 11 | hall_end5 | martha_hall@VP-HALL-1 | pasted | Same as #4 | Same as #4 |
| 12 | kitchen5 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 13 | hall_end4 | martha_hall@VP-HALL-1 | pasted | Same as #4 | Same as #4 |
| 14 | kitchen4 | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 15 | hall_supper | martha_hall@VP-HALL-1 | pasted | Same as #4 | Same as #4 |
| 16 | kitchen | martha_kit@VP-KIT-1 | minor | Same as #1 | Same as #1 |
| 17 | gate | martha_gate@VP-GATE-1 | minor | Low evening sun (the trees are lit from the side), but the figure has no long shadow on the grass and she is lit from the front. Feet in grass with no shade. | Long soft shadow 1.5-2x her height in the same direction as the tree shadows. Shade side of the figure -20%. Warm rim light on the sun side. Hide the soles 2-3 px "in the grass" (grass tips over the shoes). |
| 18 | porch | martha_porch@VP-ALLEY-1 | not visible | I cannot find Martha in the tile (only the statue and the fountain). | Check the yaw/position. She may be behind the fountain or the statue. Make a new check tile centred on the figure. |
| 19 | porch | martha_porch@VP-ALLEY-2 | not visible | Same as #18 | Same as #18 |
| 20 | liv9 | veronica_liv@VP-LIV-1 | OK | After r6 the tone and warmth match the sconces, and the armchair sits on the rug. | Nothing (at most a thin warm rim from the left sconce). |
| 21 | hall_stairs | veronica_stairs@VP-HALL-1 | minor | The disc is gone (good). The figure is colder and greyer than the warm hall. The right window gives her no lit side. She is about 5-8% too tall compared with the east corridor doorway. The feet do not quite "press" into the floor. | Scale -6%. Warmth +10%, right side +10%, left side -20%. Shadow falling left and back, 0.7 of her height. Dark contact spot right under the soles (no disc, no ring). Lower her 1-2 cm so the heels touch the line of the tile. |
| 22 | hall_phone | veronica_phone@VP-HALL-1 | minor | Far away and pale, low contrast; she looks semi-transparent ("ghost"). | Contrast +20%, darken 10%, warmth +10%. Check that the alpha is 100% inside the silhouette (no half-transparent body). Small contact shadow. |
| 23 | fountain | veronica_fount + felix_fount @VP-ALLEY-1 | minor | Both figures are lit flat. The facades and steps are in warm sun, but the figures cast no shadows on the gravel. | Shadows on the gravel in the direction of the shadows from the steps and the tower (length about 1x height). Sun side +10% warm, shade side -20%. |
| 24 | fountain | veronica_fount + felix_fount @VP-ALLEY-2 | not visible | I cannot find either figure in the tile. | Check the yaw/position and whether they are hidden behind the fountain. New check tile. |
| 25 | study7 | felix_study@VP-STUDY-1 | minor | The window on the right gives no lit side; he is lit evenly. The chair and figure have no shadow on the rug. | Right side +10%, left side -20%. Soft shadow from the chair on the rug, falling left and toward the camera. |
| 26 | study7 | felix_study@VP-STUDY-2 | OK | Behind the desk, the desk covers him correctly, tone is close. | Nothing |
| 27 | fountain (felix) | felix_fount@VP-ALLEY-1 | minor | Same as #23 | Same as #23 |
| 28 | fountain (felix) | felix_fount@VP-ALLEY-2 | not visible | Same as #24 | Same as #24 |
| 29 | julian_bil11 | julian_bil@VP-BIL-1 | minor | Pale and greyish. He does not pick up the green reflected light of the room or the warm overhead lamp. Reads as a "grey cutout" against the green wall. | Darken 10%, contrast +15%, a light green tint in the shadows (about 5%), warm top light on the head and shoulders from the overhead lamp. Small dark contact shadow on the floor. |
| 30 | julian_bil11n | julian_bil@VP-BIL-1 | minor | Same as #29 | Same as #29 |
| 31 | julian_bil10b | julian_bil@VP-BIL-1 | minor | Same as #29 | Same as #29 |
| 32 | julian_bil10 | julian_bil@VP-BIL-1 | minor | Same as #29 | Same as #29 |
| 33 | julian_bil | julian_bil@VP-BIL-1 | minor | Same as #29 | Same as #29 |
| 34 | julian_gal | julian_gal@VP-GAL-1 | minor | Stands against the windows (backlit) but is lit from the front. | Front 15% darker, light rim on the outline from the windows, short shadow toward the camera. |
| 35 | lib11 | ida_lib@VP-LIB-1 | pasted | The desk in front of Ida is a flat box seen straight on, with no top plane and no perspective. The room is wide-angle, so it reads as cardboard. Ida is lighter and more orange than the library around her. No shadow of the desk on the rug. | Redraw the desk in the room's perspective (visible top plane, 3/4 view) or use a piece of furniture from the panorama itself. Ida 10% darker and 5% less orange. Soft shadow from the desk on the rug. Alternatively, remove the desk and seat her at the real table/chair in the panorama. |
| 36 | lib10 | ida_lib@VP-LIB-1 | pasted | Same as #35 | Same as #35 |
| 37 | room7 | ida_room@VP-IDA-1 | OK | At the desk by the lamp; tone and scale are fine. | Nothing (maybe a warm spot from the desk lamp on her face). |
| 38 | lib6 | ida_lib@VP-LIB-1 | pasted | Same as #35 | Same as #35 |
| 39 | cord_liv11 | cord_liv@VP-LIV-1 | minor | After r6 the tone is better. Still, the right windows throw sun patches on the floor toward the left front, while the armchair and the Doctor have no shadow in that direction and no lit side on the right. | Shadow from the armchair on the floor, falling left and toward the camera (parallel to the sun patches), 0.5-0.7 of the chair's height. Right side of the figure +10%, left side -15%. |
| 40 | cord_liv10 | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 41 | cord_liv9b | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 42 | cord_liv9 | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 43 | cord_liv8 | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 44 | cord_liv5 | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 45 | cord_liv | cord_liv@VP-LIV-1 | minor | Same as #39 | Same as #39 |
| 46 | quiet12 | tarn_quiet@VP-QUIET-1 | OK | Dark cellar; the figure sits in the same gloom. Light direction matches. | Nothing |
| 47 | ida_door_lantern | ida_door_lantern@VP-GAL-1 | minor | Tiny and faint in the doorway; if she is holding a lantern, there is no glow from it at all. Reads as a ghost. | Contrast +20%. If there is a lantern, add a warm glow (radius about 1.5x the lantern) on the doorframe, the floor and her face. Small contact shadow. |
| 48 | ver_boud | ver_boud@VP-BOUD-1 | pasted | Dark, saturated red on a light, soft cream room, with hard edges. She stands right in front of the door, but the sconce on the left casts no shadow onto the door or wall. No contact shadow. The room's lighting is soft and warm, while she has cooler, higher-contrast light. | Warmth +15%, contrast -15%, raise the shadows by 10% (the room is bright, with lots of bounce light). Soft shadow on the door/wall to the right of her, offset about 15 cm and heavily blurred. Contact shadow under the soles. Edge feather 1.5 px. Option: move her 40-60 cm away from the door toward the camera, so she no longer looks "glued" to the door. |
| 49 | felix_corr | felix_corr@VP-CORR-1 | OK | On the runner, warm tone, scale fits the doors. | Nothing (maybe a light warm spot on the right from the sconce). |
| 50 | martha_corr | martha_corr@VP-CORR-1 | OK | Close up, warm and soft; she matches the door in scale and tone. | Nothing |
| 51 | ida_maze | ida_maze@VP-MAZE-C | minor | Night scene: the figure has no cool night tint, there is no rim light from the lantern on the right, and no shadow on the gravel. | Blue-grey night tint (about -10% warmth, -15% brightness). Warm rim light on the right from the lantern. Short shadow falling left, away from the lantern. |

## General rules for the artist (so the same problem does not come back)
1. For every placement, first find the main light source in the panorama (window or lamp), then: lit side +10%, shade side -20...-25%, cast shadow pointing away from the source. A single evenly lit sprite should not be used in every room.
2. The contact shadow is a dark, soft spot right under the soles, narrower than the stance, with no light ring. The cast shadow is a separate, longer layer in the direction of the light.
3. No figure should be lighter than the lightest surface of the floor around it (the white apron in the hall is the reference case).
4. With a window behind the figure: front darker, light rim on the outline.
5. In a warm room, add a warm tint to the figure's shadows. In a green room, a little green. At night, blue-grey.
6. Match sharpness: the painted rooms are soft, so a slight blur or painterly treatment on the figure, and no photo-like detail.
7. Check tiles: the figure must be in frame and at least 1/4 of the tile's height, otherwise the check proves nothing.
