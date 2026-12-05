# Teacher voice: what is recorded and what is still to record

Decided Dec 5, 2026. This file replaces the "Line" column of `VOICE_LINES.md` where they differ.
The bubble text in `SuperKid/Config/VoiceLines.swift` is the same as the lines below, word for word.
Put each new file in `SuperKid/Resources/Voice/` using the file name in the first column (`.wav` or `.m4a`).
Until a file exists, the iPad's built-in voice reads the line.

Fire signs now come one at a time, in this order: **smoke on the ceiling → sparking plug → fire on the stove (one flame)** → shout.

## Already recorded (cut from "Generated Audio December 04, 2026 - 1_59AM.wav")

| File | Screen | Line |
|---|---|---|
| `m0_intro` | M0 Check 4 things | Let's check your space first. Remember, the fire is not real. |
| `m1_find_fire` | M1 step 3, fire on the stove | The alarm is ringing. Move the iPad to look for the fire. Put the fire in the circle. |
| `m1_fire_found` | M1 step 3 done | You found the fire. Never go close to it. |
| `m3_stay_low` | M3 start / child stands up | Smoke goes up high. Stay low and follow the path to the door. |
| `m3_great_job` | M3 child is low | Great job! Stay low and keep going! |

## Recorded Dec 5 (Voice_Mel_2.wav, new voice type)

m1_find_smoke, m1_smoke_found, m1_find_outlet, m1_outlet_found ("Tell a grown-up." left out), m2_shout, m4_outside. The home scan has no recorded voice (team members do it once, it is not shown in the demo); the iPad voice reads it. Still to record: the rows below that are not in this list.

## To record (in the order of the game)

Tone: calm, warm, slow, like a kind teacher. Never scary. About 2 to 5 seconds each.

| File | Screen | Line |
|---|---|---|
| `m1_find_smoke` | M1 step 1 starts | Look up! Find the smoke on the ceiling. Put it in the circle. |
| `m1_smoke_found` | M1 step 1 done | Smoke is a fire sign! Breathing smoke is dangerous. |
| `m1_find_outlet` | M1 step 2 starts | Now look at the wall. Find the smoke and sparks at the plug. Put them in the circle. |
| `m1_outlet_found` | M1 step 2 done | Sparks and smoke from a plug are a fire sign. |
| `m2_shout` | M2 Shout "Fire!" | Now shout “Fire!” as loud as you can! |
| `m2_louder` | M2, child is quiet | Louder! Like someone is in the next room. |
| `m4_outside` | M4 door opens | You made it out! Never go back in. |
| `m5_before_call` | M5 before the call | You're about to make a practice call. Tap the green button to call 911. |
| `m5_q1` | M5 operator question 1 | What's your emergency? |
| `m5_q2` | M5 operator question 2 | Where are you? |
| `m5_q3` | M5 operator question 3 | Who are you? |
| `m5_done` | M5 call complete | You told 911 all three things! |

### M3 voice mode (child crawls and cannot look at the screen)

| File | When | Line |
|---|---|---|
| `m3_two_ways` | Card "2 ways to stay low" before the walk | Look and hold the iPad, or tuck it in and listen to the directions! |
| `m3_low_enough` | Child bends very low | That's low enough! Keep going. I'll guide you. |
| `m3_lower` | Child rises a bit | Lower! Get a little lower. |

Two more (`m3_almost_there`, `m3_turn_left` / `m3_turn_right`) are switched off in `Tuning.swift`, so they are not needed.

### Home scan (the first screens, before the safety check)

| File | When | Line |
|---|---|---|
| `scan_door` | Point at the front door | Point at the front door. |
| `scan_door_hold` | Scanning the door | Hold still… scanning the front door. |
| `scan_door_saved` | Door saved | Front door saved! Next, the kitchen. |
| `scan_kitchen` | Point at the stove | Now point at the stove. Stay back! |
| `scan_kitchen_hold` | Scanning the stove | Hold still… scanning the kitchen. |
| `scan_done` | Scan finished | All done! Let's practice in your home. |

The long recording already has `scan_door` and `scan_door_hold` word for word (at about 6.8 s and 9.2 s).
The other scan lines in the recording talk about the living room and bathroom, which this demo does not scan.

## Recorded, but not used by the app yet

- `m4_safe_call911.wav`: "You're outside and safe. Never go back inside. Now call 9-1-1." (renamed from `m4_outside`). Could play after the success screen, before the call.
- In the long recording, not cut yet: "Too high. Smoke goes up. Get low again." (about 183 s), "Oh, no, the fire spread. Let's go back to that moment and try again." (about 189 s), "Amazing work! You finished the home mission!" (about 205 s). The app has no screens for them yet.
