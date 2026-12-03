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
    case m1FindFire     = "m1_find_fire"
    case m1FindSmoke    = "m1_find_smoke"
    case m1FireFound    = "m1_fire_found"
    case m1FireMore     = "m1_fire_more"
    case m1SmokeFound   = "m1_smoke_found"
    case m2Shout        = "m2_shout"
    case m2Louder       = "m2_louder"
    case m3StayLow      = "m3_stay_low"
    case m3GreatJob     = "m3_great_job"
    case m3OneHand      = "m3_one_hand"
    case m3LowEnough    = "m3_low_enough"
    case m3Lower        = "m3_lower"
    case m3AlmostThere  = "m3_almost_there"
    case m3TurnLeft     = "m3_turn_left"
    case m3TurnRight    = "m3_turn_right"
    case m4Outside      = "m4_outside"
    case m5BeforeCall   = "m5_before_call"
    case m5Q1           = "m5_q1"
    case m5Q2           = "m5_q2"
    case m5Q3           = "m5_q3"
    case m5Done         = "m5_done"

    var text: String {
        switch self {
        case .m0Intro:     return "Let’s check your space first. Remember, the fire is not real."
        // Home scan lines. The door lines are from Figma A6; the kitchen and done lines are my wording. TODO: confirm with the designer.
        case .scanDoor:    return "Point at the front door."
        case .scanDoorHold: return "Hold still… scanning the front door."
        case .scanDoorSaved: return "Front door saved! Next, the kitchen."
        case .scanKitchen: return "Now point at the stove. Stay back!"
        case .scanKitchenHold: return "Hold still… scanning the kitchen."
        case .scanDone:    return "All done! Let’s practice in your home."
        case .m1FindFire:  return "Move the iPad. Find all 3 fires! Put each one in the circle."   // Figma says one fire; changed for 3 flames, confirm
        case .m1FindSmoke: return "Look up! Find the smoke on the ceiling."   // TODO: confirm wording with the designer
        case .m1FireFound: return "You found all the fires!"                   // TODO: confirm wording with the designer
        case .m1FireMore:  return "Found one! Keep looking for more fire."     // TODO: confirm wording with the designer
        case .m1SmokeFound: return "Smoke found!"                              // TODO: confirm wording with the designer
        case .m2Shout:     return "Shout “Fire!”"
        case .m2Louder:    return "Louder! Like someone is in the next room."   // from the PoC; confirm with the designer
        case .m3StayLow:   return "Stay low. Follow the path to the door."
        case .m3GreatJob:  return "Great job! Stay low and keep going."
        // Voice mode lines: the child is crawling and cannot look at the screen. TODO: confirm wording with the designer.
        case .m3OneHand:   return "Hold the iPad with one hand. Use your other hand to crawl!"
        case .m3LowEnough: return "That’s low enough! Keep going. I’ll guide you."
        case .m3Lower:     return "Lower! Get a little lower."
        case .m3AlmostThere: return "Almost there! Keep crawling."
        case .m3TurnLeft:  return "Turn a little to the left."
        case .m3TurnRight: return "Turn a little to the right."
        case .m5BeforeCall: return "You’re about to make a practice call. Tap the green button to call 911."
        case .m5Q1:        return "What’s your emergency?"
        case .m5Q2:        return "Where are you?"
        case .m5Q3:        return "Who are you?"
        case .m5Done:      return "You told 911 all three things!"
        case .m4Outside:   return "You made it out! Never go back in."   // from the PoC; not in Figma, confirm with the designer
        }
    }
}
