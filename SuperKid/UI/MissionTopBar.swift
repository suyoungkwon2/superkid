import SwiftUI

// The bar across the top of every AR screen (Figma "Top bar · Mission · Step N").
// Left: Pause. Middle: four step markers. Right: marble counter. No background.
struct MissionTopBar: View {
    /// Which step is active, 0 to 3. Earlier steps show a check mark.
    let currentStep: Int
    let marbles: Int
    /// A pink tag under the counter, e.g. "+1 marble". nil = hidden.
    var toast: String? = nil
    var pause: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            Button(action: pause) {
                Text("Pause")
                    .font(.custom("Nunito-ExtraBold", size: 17))
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .padding(.horizontal, 20)
                    .frame(height: 64)
                    .background(Theme.Colors.surface, in: Capsule())
            }
            Spacer().frame(width: 8)
            StepTracker(current: currentStep)
            Spacer()
            MarbleCounter(count: marbles)
                .overlay(alignment: .bottom) {
                    if let toast {
                        Text(toast)
                            .font(.custom("Baloo2-ExtraBold", size: 24))
                            .foregroundStyle(Theme.Colors.textOnAction)
                            .fixedSize()   // never squeeze the text to the width of the counter
                            .padding(.horizontal, 22)
                            .frame(height: 40)
                            .background(Theme.Colors.praise, in: Capsule())
                            .offset(y: 42)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .animation(.spring(duration: 0.35), value: toast)
        }
        .padding(.horizontal, Theme.Layout.edge)
        .frame(height: 92)
    }
}

struct StepTracker: View {
    let current: Int
    static let names = ["Fire signs", "Shout", "Stay low & go", "Call 911"]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<Self.names.count, id: \.self) { index in
                if index == current {
                    activeStep(index)
                } else if index < current {
                    doneStep
                } else {
                    futureStep(index)
                }
            }
        }
    }

    // Current step: blue pill with the number and the name.
    private func activeStep(_ index: Int) -> some View {
        HStack(spacing: 8) {
            Text("\(index + 1)")
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.Colors.primary)
                .frame(width: 32, height: 32)
                .background(Theme.Colors.surface, in: Circle())
            Text(Self.names[index])
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.Colors.textOnAction)
        }
        .padding(.leading, 10)
        .padding(.trailing, 20)
        .frame(height: 52)
        .background(Theme.Colors.primary, in: Capsule())
    }

    // Finished step: light-blue circle with a check mark.
    private var doneStep: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 20, weight: .black))
            .foregroundStyle(Theme.Colors.primary)
            .frame(width: 52, height: 52)
            .background(Theme.Colors.primarySubtle, in: Circle())
            .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 3))
    }

    // Steps still to come: white circle with a faded number.
    private func futureStep(_ index: Int) -> some View {
        Text("\(index + 1)")
            .font(Theme.Fonts.label)
            .foregroundStyle(Theme.Colors.textPrimary.opacity(0.45))
            .frame(width: 52, height: 52)
            .background(Theme.Colors.surface, in: Circle())
            .overlay(Circle().stroke(Theme.Colors.border, lineWidth: 3))
    }
}

struct MarbleCounter: View {
    let count: Int

    var body: some View {
        HStack(spacing: 10) {
            Image("marble")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
            Text("\(count)")
                .font(.custom("Nunito-ExtraBold", size: 28))
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(minWidth: 40, alignment: .leading)
        }
        .padding(.leading, 4)
        .padding(.trailing, 20)
        .frame(height: 64)
        .background(Theme.Colors.surface, in: Capsule())
    }
}
