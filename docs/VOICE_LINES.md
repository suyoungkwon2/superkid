> The current lines are in `VOICE_SCRIPT.md` (Dec 5). This file is the older list.
# Voice lines to record (teacher)

Source: Figma page "7.Demo" → section "Acting". Text is copied exactly from the frames.
Put the finished files in `SuperKid/Resources/Voice/` using the file name in the first column.
Format: `.m4a` or `.wav` (any is fine, keep the same format for all). One file per line.
If a file is missing, the app falls back to the iPad's built-in voice (AVSpeechSynthesizer).

| File name | Screen | Line (shown in the bubble) |
|---|---|---|
| `m0_intro` | M0 Safety check | Let's check your space first. Remember, the fire is not real. |
| `scan_door` | Home scan, front door | Point at the front door. (Figma A6) |
| `scan_door_hold` | Home scan, scanning the door | Hold still… scanning the front door. (Figma A6) |
| `scan_door_saved` | Home scan, door saved | Front door saved! Next, the kitchen. (Figma says "living room"; changed to kitchen, confirm) |
| `scan_kitchen` | Home scan, stove | Now point at the stove. Stay back! (my wording, confirm) |
| `scan_kitchen_hold` | Home scan, scanning the kitchen | Hold still… scanning the kitchen. (my wording, confirm) |
| `scan_done` | Home scan, finished | All done! Let's practice in your home. (Figma A6 says "build your home"; confirm) |
| `m1_find_fire` | M1 Fire signs | Move the iPad. Find all 3 fires! Put each one in the circle. (Figma has one fire; changed, confirm) |
| `m1_find_smoke` | M1 Fire signs (ceiling) | TODO: line for "look up at the smoke" (not in Figma yet) |
| `m1_smoke_found` | M1 smoke found | TODO: confirm. Screen shows the label "Smoke found!" |
| `m1_fire_found` | M1 → M2 (all 3 fires found) | You found all the fires! (my wording, confirm) |
| `m1_fire_more` | M1, one of the 3 fires found | Found one! Keep looking for more fire. (my wording, confirm) |
| `m2_shout` | M2 Shout | Shout "Fire!" (shown as the card title) |
| `m2_louder` | M2 Shout (child is quiet) | Louder! Like someone is in the next room. |
| `m3_stay_low` | M3 Stay low & go | Stay low. Follow the path to the door. |
| `m3_great_job` | M3 (child is low) | Great job! Stay low and keep going. |
| `m3_one_hand` | M3 card before the walk | Hold the iPad with one hand. Use your other hand to crawl! (my wording, confirm) |
| `m3_low_enough` | M3 voice mode starts (bent very low) | That's low enough! Keep going. I'll guide you. (my wording, confirm) |
| `m3_lower` | M3 voice mode, child rises a bit | Lower! Get a little lower. (my wording, confirm) |
| `m3_door_ahead` | M3, the door is in front | The door is straight ahead. Keep going! |
| `m3_door_left` | M3, the door is to the left | The door is on your left. Turn left. |
| `m3_door_right` | M3, the door is to the right | The door is on your right. Turn right. |
| `m3_door_behind` | M3, the door is behind | The door is behind you. Turn around slowly. |
| `m3_almost_there` | M3, door within 2 m (once) | Almost there! Stay low. |
| `m4_outside` | Door opens, you are safe | You made it out! Never go back in. (not in Figma yet, from the PoC; also shown on the success screen) |
| `m5_before_call` | M5 Before you call | You're about to make a practice call. Tap the green button to call 911. |
| `m5_q1` | M5 Question 1 of 3 | What's your emergency? |
| `m5_q2` | L5a Question 2 of 3 | Where are you? |
| `m5_q3` | L5a Question 3 of 3 | Who are you? |
| `m5_done` | L5a Call complete | You told 911 all three things! |

Lines still missing from Figma (tell me the text, or add the frames): shout feedback
("Louder!"), fire spreads / rewind ("Let's go back to that moment"), result screen.
