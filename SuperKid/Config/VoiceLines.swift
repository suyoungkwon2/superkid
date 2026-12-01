import Foundation

// Every teacher line: the recorded file name (without extension) and the text shown in the bubble.
// Keep this list in sync with docs/VOICE_LINES.md. Recorded files go in SuperKid/Resources/Voice/.
// If a file is missing, the iPad's built-in voice reads `text` instead.
enum VoiceLine: String {
    case m0Intro        = "m0_intro"
    case m1FindFire     = "m1_find_fire"
    case m1FindSmoke    = "m1_find_smoke"
    case m1FireFound    = "m1_fire_found"
    case m1SmokeFound   = "m1_smoke_found"
    case m2Shout        = "m2_shout"
    case m2Louder       = "m2_louder"
    case m3StayLow      = "m3_stay_low"
    case m3GreatJob     = "m3_great_job"
    case m4TapDoor      = "m4_tap_door"
    case m4Outside      = "m4_outside"

    var text: String {
        switch self {
        case .m0Intro:     return "Let’s check your space first. Remember, the fire is not real."
        case .m1FindFire:  return "Move the iPad. Put the fire in the circle!"
        case .m1FindSmoke: return "Look up! Find the smoke on the ceiling."   // TODO: confirm wording with the designer
        case .m1FireFound: return "Fire found!"                                // TODO: confirm wording with the designer
        case .m1SmokeFound: return "Smoke found!"                              // TODO: confirm wording with the designer
        case .m2Shout:     return "Shout “Fire!”"
        case .m2Louder:    return "Louder! Like someone is in the next room."   // from the PoC; confirm with the designer
        case .m3StayLow:   return "Stay low. Follow the path to the door."
        case .m3GreatJob:  return "Great job! Stay low and keep going."
        case .m4TapDoor:   return "Tap the door on your screen."
        case .m4Outside:   return "You made it out! Never go back in."   // from the PoC; not in Figma, confirm with the designer
        }
    }
}
