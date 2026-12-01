# Voice lines to record (teacher)

Source: Figma page "7.Demo" → section "Acting". Text is copied exactly from the frames.
Put the finished files in `SuperKid/Resources/Voice/` using the file name in the first column.
Format: `.m4a` or `.wav` (any is fine, keep the same format for all). One file per line.
If a file is missing, the app falls back to the iPad's built-in voice (AVSpeechSynthesizer).

| File name | Screen | Line (shown in the bubble) |
|---|---|---|
| `m0_intro` | M0 Safety check | Let's check your space first. Remember, the fire is not real. |
| `m1_find_fire` | M1 Fire signs | Move the iPad. Put the fire in the circle! |
| `m1_find_smoke` | M1 Fire signs (ceiling) | TODO: line for "look up at the smoke" (not in Figma yet) |
| `m1_smoke_found` | M1 smoke found | TODO: confirm. Screen shows the label "Smoke found!" |
| `m1_fire_found` | M1 → M2 | TODO: confirm. Screen shows the label "Fire found!" |
| `m2_shout` | M2 Shout | Shout "Fire!" (shown as the card title) |
| `m2_louder` | M2 Shout (child is quiet) | Louder! Like someone is in the next room. |
| `m3_stay_low` | M3 Stay low & go | Stay low. Follow the path to the door. |
| `m3_great_job` | M3 (child is low) | Great job! Stay low and keep going. |
| `m4_tap_door` | M4a Front door | Tap the door on your screen. |
| `m4_outside` | M4b Door opened | You made it out! Never go back in. (not in Figma yet, from the PoC) |
| `m5_before_call` | M5 Before you call | You're about to make a practice call. Tap the green button to call 911. |
| `m5_no_real_call` | M5 Before you call | No real call will be placed. |
| `m5_q1` | M5 Question 1 of 3 | What's your emergency? |
| `m5_q1_answer` | M5 Question 1 of 3 | "There is a fire in my kitchen." (say this out loud) |
| `m5_q2` | L5a Question 2 of 3 | Where are you? |
| `m5_q2_answer` | L5a Question 2 of 3 | "My address is …" (say this out loud) |
| `m5_q3` | L5a Question 3 of 3 | Who are you? |
| `m5_q3_answer` | L5a Question 3 of 3 | "My name is …" (say this out loud) |
| `m5_done` | L5a Call complete | You told 911 all three things! |

Lines still missing from Figma (tell me the text, or add the frames): shout feedback
("Louder!"), fire spreads / rewind ("Let's go back to that moment"), result screen.
