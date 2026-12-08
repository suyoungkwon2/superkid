import Foundation

// Every teacher line: the recorded file name (without extension) and the text shown in the bubble.
// Keep this list in sync with docs/VOICE_LINES.md. Recorded files go in SuperKid/Resources/Voice/.
// If a file is missing, the iPad's built-in voice reads `text` instead.
enum VoiceLine: String {
    case m0Intro        = "m0_intro"
    case scanDoor       = "scan_door"
    case scanDoorHold   = "scan_door_hold"
    case scanDoorSaved  = "scan_door_saved"
    case scanKitchen    = "scan_kitchen"
    case scanKitchenHold = "scan_kitchen_hold"
    case scanDone       = "scan_done"
    case scanReady      = "scan_ready"
    case m1FindFire     = "m1_find_fire"
    case m1FindSmoke    = "m1_find_smoke"
    case m1FireFound    = "m1_fire_found"
    case m1SmokeFound   = "m1_smoke_found"
    case m1FindOutlet   = "m1_find_outlet"
    case m1OutletFound  = "m1_outlet_found"
    case m2Shout        = "m2_shout"
    case m2Louder       = "m2_louder"
    case m3StayLow      = "m3_stay_low"
    case m3GreatJob     = "m3_great_job"
    case m3TwoWays      = "m3_two_ways"
    case m3LowEnough    = "m3_low_enough"
    case m3Lower        = "m3_lower"
    case m3AlmostThere  = "m3_almost_there"
    case m3DoorAhead    = "m3_door_ahead"
    case m3DoorLeft     = "m3_door_left"
    case m3DoorRight    = "m3_door_right"
    case m3DoorBehind   = "m3_door_behind"
    case m4Outside      = "m4_outside"
    case m5BeforeCall   = "m5_before_call"
    case m5Q1           = "m5_q1"
    case m5Q2           = "m5_q2"
    case m5Q3           = "m5_q3"
    case m5Done         = "m5_done"

    var text: String {
        switch self {
        case .m0Intro:     return "Let’s check your space first. Remember, the fire is not real."
        // Home scan lines. There is no recording for these words, so each file is cut from phrases the
        // teacher already said in Voice_Mel_3.wav (same voice as the rest). The text matches the audio exactly.
        case .scanDoor:    return "Move the iPad to look for the door. Put it in the circle."
        case .scanDoorHold: return "Look and hold the iPad."
        case .scanDoorSaved: return "Great job! Keep going."
        case .scanKitchen: return "Move the iPad to look for the fire. Never go close to it."
        case .scanKitchenHold: return "Look and hold the iPad."
        case .scanDone:    return "Great job!"
        case .scanReady:   return "Great job! Remember, the fire is not real."   // Figma A7 "Your home is ready!"
        // Fire signs, in this order: smoke on the ceiling, sparks at the plug, then the flame on the stove.
        // The fire lines are the recorded ones (m1_find_fire.wav, m1_fire_found.wav). The smoke and plug lines are
        // new scripts (docs/VOICE_SCRIPT.md) and use the iPad voice until they are recorded.
        case .m1FindSmoke: return "Look up! Find the smoke on the ceiling. Put it in the circle."
        case .m1SmokeFound: return "Smoke is a fire sign! Breathing smoke is dangerous."
        case .m1FindOutlet: return "Now look at the wall. Find the smoke and sparks at the plug. Put them in the circle."
        case .m1OutletFound: return "Sparks and smoke from a plug are a fire sign."
        case .m1FindFire:  return "The alarm is ringing. Move the iPad to look for the fire. Put the fire in the circle."
        case .m1FireFound: return "You found the fire. Never go close to it."
        case .m2Shout:     return "Now shout “Fire!” as loud as you can!"   // new script, see docs/VOICE_SCRIPT.md
        case .m2Louder:    return "Louder! Like someone is in the next room."   // from the PoC; confirm with the designer
        case .m3StayLow:   return "Smoke goes up high. Stay low and follow the path to the door."
        case .m3GreatJob:  return "Great job! Stay low and keep going!"
        // The "2 ways to stay low" card and the voice mode lines (Figma frames 1123:2810, 1103:2500, 1103:2659).
        case .m3TwoWays:   return "Look and hold the iPad,\nor tuck it in and listen to the directions!"
        case .m3LowEnough: return "That’s low enough! Keep going.\nI’ll guide you."
        case .m3Lower:     return "Lower! Get a little lower."
        // Where the front door is, from where the child stands now (new script, docs/VOICE_SCRIPT.md; iPad voice until recorded).
        case .m3DoorAhead: return "The door is straight ahead. Keep going!"
        case .m3DoorLeft:  return "The door is on your left. Turn left."
        case .m3DoorRight: return "The door is on your right. Turn right."
        case .m3DoorBehind: return "The door is behind you. Turn around slowly."
        case .m3AlmostThere: return "Almost there! Stay low."
        case .m5BeforeCall: return "You’re about to make a practice call. Tap the green button to call 911."
        case .m5Q1:        return "What’s your emergency?"
        case .m5Q2:        return "Where are you?"
        case .m5Q3:        return "Who are you?"
        case .m5Done:      return "You told 911 all three things!"
        case .m4Outside:   return "You made it out! Never go back in."   // from the PoC; not in Figma, confirm with the designer
        }
    }
}
