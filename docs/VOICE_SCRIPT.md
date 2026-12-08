# Teacher voice: full script (Dec 5, 2026)

One file per line, in the order of the game. Put the finished files in `SuperKid/Resources/Voice/`
with the file name in the first column (`.wav` or `.m4a`, same format for all).
The bubble text in `SuperKid/Config/VoiceLines.swift` is the same as the lines below, word for word.
If a recorded line says something different, tell Claude and the bubble text will be changed to match.
Tone: calm, warm, slow, like a kind teacher. Never scary. Each line is 2 to 6 seconds.
Recorded Dec 5 as Voice_Mel_3.wav (AI Studio): all lines below are in the app (section 0 is cut from the same recording).

## 0. Home scan (team members do it once before the demo)

No separate recording. Each file is cut from phrases already in Voice_Mel_3.wav (Dec 8), so the scan uses the same voice.

| File | When | Line |
|---|---|---|
| `scan_door` | Point at the front door | Move the iPad to look for the door. Put it in the circle. |
| `scan_door_hold` | Scanning the door | Look and hold the iPad. |
| `scan_door_saved` | Door saved | Great job! Keep going. |
| `scan_kitchen` | Point at the stove | Move the iPad to look for the fire. Never go close to it. |
| `scan_kitchen_hold` | Scanning the stove | Look and hold the iPad. |
| `scan_done` | Scan finished | Great job! |
| `scan_ready` | "Your home is ready!" screen (after the scan) | Great job! Remember, the fire is not real. |

## 1. Safety check (the demo starts here)

| File | When | Line |
|---|---|---|
| `m0_intro` | "Check 4 things" screen opens | Let's check your space first. Remember, the fire is not real. |

## 2. Step 1 · Fire signs (smoke, then the plug, then the fire on the stove)

| File | When | Line |
|---|---|---|
| `m1_find_smoke` | Smoke search starts | Look up! Find the smoke on the ceiling. Put it in the circle. |
| `m1_smoke_found` | Smoke found | Smoke is a fire sign! Breathing smoke is dangerous. |
| `m1_find_outlet` | Plug search starts | Now look at the wall. Find the smoke and sparks at the plug. Put them in the circle. |
| `m1_outlet_found` | Plug found | Sparks and smoke from a plug are a fire sign. |
| `m1_find_fire` | Stove fire search starts | The alarm is ringing. Move the iPad to look for the fire. Put the fire in the circle. |
| `m1_fire_found` | Fire found | You found the fire. Never go close to it. |

## 3. Step 2 · Shout "Fire!"

| File | When | Line |
|---|---|---|
| `m2_shout` | Shout screen opens | Now shout “Fire!” as loud as you can! |
| `m2_louder` | Child stays quiet (said again every 8 s) | Louder! Like someone is in the next room. |

## 4. Step 3 · Stay low & go

| File | When | Line |
|---|---|---|
| `m3_two_ways` | "2 ways to stay low" card | Look and hold the iPad, or tuck it in and listen to the directions! |
| `m3_stay_low` | Child taps "Got it" and starts walking; said again if the child stands up | Smoke goes up high. Stay low and follow the path to the door. |
| `m3_great_job` | Child gets low | Great job! Stay low and keep going! |
| `m3_low_enough` | Voice mode starts (iPad tucked in, screen dark) | That's low enough! Keep going. I'll guide you. |
| `m3_lower` | Voice mode, child rises a bit | Lower! Get a little lower. |

Where the front door is (Dec 8, NOT recorded yet: the iPad voice reads them until the files are added).
Said when the walk starts, when the child turns, and again every 10 s. Works with the screen on and in voice mode.

| File | When | Line |
|---|---|---|
| `m3_door_ahead` | The door is in front of the tablet | The door is straight ahead. Keep going! |
| `m3_door_left` | The door is to the left | The door is on your left. Turn left. |
| `m3_door_right` | The door is to the right | The door is on your right. Turn right. |
| `m3_door_behind` | The door is behind the child | The door is behind you. Turn around slowly. |
| `m3_almost_there` | The door is 2 m away (once) | Almost there! Stay low. |

## 5. Door opens

| File | When | Line |
|---|---|---|
| `m4_outside` | Success screen | You made it out! Never go back in. |

## 6. Step 4 · Call 911 (practice call, nothing is really dialed)

| File | When | Line |
|---|---|---|
| `m5_before_call` | Before the call | You're about to make a practice call. Tap the green button to call 911. |
| `m5_q1` | Operator question 1 | What's your emergency? |
| `m5_q2` | Operator question 2 | Where are you? |
| `m5_q3` | Operator question 3 | Who are you? |
| `m5_done` | Call complete | You told 911 all three things! |

## Not in the app yet (no screen for them)

"Too high. Smoke goes up. Get low again." · "Oh, no, the fire spread. Let's go back to that moment and try again." ·
"Amazing work! You finished the home mission!"
