import SwiftUI

// A6 · Home scan. Figma: file "Melanjee Design Workplace", page with section "scanning" (frames 1111:8712 ready,
// 1111:8726 scanning, 1111:8784 saved, 1111:8762 all done).
// The child points the tablet at the front door, then at the stove, and holds still until the bar fills.
// Where the middle of the screen points is saved; the door, fire and smoke are then placed there.
// The Figma design has four rooms (front door, living room, kitchen, bathroom). The demo only needs two spots.
struct A6HomeScan: View {
    @ObservedObject var mission: DemoMission
    @ObservedObject var ar: DemoAR

    private let rooms = ["Front door", "Kitchen"]
    private var roomIndex: Int { mission.scanTarget == .door ? 0 : 1 }
    private var isDone: Bool { mission.scanTarget == .kitchen && mission.scanState == .saved }

    var body: some View {
        ZStack {
            DemoCamera(ar: ar).ignoresSafeArea()
            if ar.isSimulated { Color(white: 0.55).ignoresSafeArea() } // no camera on the Simulator

            // The four corner brackets in the middle: white when ready, blue while scanning or saved.
            ScanBrackets()
                .stroke(mission.scanState == .ready ? Color.white : Theme.Colors.primary,
                        style: StrokeStyle(lineWidth: 6, lineCap: .square))
                .frame(width: 375, height: 455)
                .position(x: 597, y: 428)
                .allowsHitTesting(false)

            if mission.scanState == .scanning { progressBar }
            if mission.scanState == .saved { savedBadge }

            VStack(spacing: 0) {
                topBar.padding(.top, 48)
                Spacer()
                bottom
                    .padding(.horizontal, Theme.Layout.edge)
                    .padding(.bottom, Theme.Layout.edge)
            }
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.2), value: mission.scanState)
    }

    // MARK: Top: Home button and the room chips

    private var topBar: some View {
        ZStack {
            HStack(spacing: 12) {
                ForEach(0..<rooms.count, id: \.self) { index in chip(index) }
            }
            HStack {
                // Home button: skips the scan (the door, fire and smoke use the fixed spots from Tuning.swift).
                RoundIconButton(systemName: "house.fill", label: "Skip the scan") { mission.finishScan() }
                Spacer()
            }
        }
        .padding(.horizontal, Theme.Layout.edge)
    }

    // One room chip: blue = now, light blue with a check = saved, white with a number = later.
    private func chip(_ index: Int) -> some View {
        let isDoneChip = index < roomIndex || (index == roomIndex && mission.scanState == .saved)
        let isNow = index == roomIndex && !isDoneChip
        return HStack(spacing: 8) {
            ZStack {
                Circle().fill(isNow ? Theme.Colors.surface : Theme.Colors.primarySubtle)
                if isDoneChip {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .black)).foregroundStyle(Theme.Colors.primary)
                } else {
                    Text("\(index + 1)").font(Theme.Fonts.label).foregroundStyle(Theme.Colors.primary)
                }
            }
            .frame(width: 32, height: 32)
            Text(rooms[index])
                .font(Theme.Fonts.label)
                .foregroundStyle(isNow ? Theme.Colors.textOnAction : Theme.Colors.primary)
        }
        .padding(.leading, 10).padding(.trailing, 18)
        .frame(height: 50)
        .background(Capsule().fill(isNow ? Theme.Colors.primary : (isDoneChip ? Theme.Colors.primarySubtle : Theme.Colors.surface)))
    }

    // MARK: Middle: scan bar and the "saved" badge

    private var progressBar: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.white.opacity(0.85))
            Capsule().fill(Theme.Colors.primary)
                .frame(width: 290 * mission.scanProgress)
        }
        .frame(width: 290, height: 14)
        .position(x: 597, y: 625)
        .allowsHitTesting(false)
    }

    private var savedBadge: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark")
                .font(.system(size: 40, weight: .black))
                .foregroundStyle(Theme.Colors.textOnAction)
                .frame(width: 96, height: 96)
                .background(Theme.Colors.primary, in: Circle())
            Text(isDone ? "Home scanned!" : "Front door saved!")
                .font(Theme.Fonts.bodyStrong)
                .foregroundStyle(Theme.Colors.textPrimary)
                .padding(.horizontal, 24).padding(.vertical, 10)
                .background(Capsule().fill(Theme.Colors.surface))
        }
        .position(x: 597, y: 428)
        .allowsHitTesting(false)
    }

    // MARK: Bottom: teacher and buttons

    private var bottom: some View {
        HStack {
            let line = mission.scanLine
            TeacherBubble(teacherImage: "teacher_look", text: line.text, replay: { mission.say(line) }) {
                buttons
            }
        }
    }

    @ViewBuilder private var buttons: some View {
        switch mission.scanState {
        case .ready:
            PillButton(title: "Start scan") { mission.startScan() }
        case .scanning:
            PillButton(title: "Stop scan") { mission.stopScan() }
        case .saved:
            HStack(spacing: 16) {
                SecondaryPillButton(title: "Scan again") { mission.scanAgain() }
                if isDone {
                    PillButton(title: "Done") { mission.completeScan() }
                } else {
                    PillButton(title: "Next") { mission.nextScanTarget() }
                }
            }
        }
    }
}

// Four white corner marks, like a camera viewfinder.
private struct ScanBrackets: Shape {
    func path(in rect: CGRect) -> Path {
        let arm: CGFloat = 52
        var path = Path()
        for (x, y, dx, dy) in [(rect.minX, rect.minY, 1.0, 1.0), (rect.maxX, rect.minY, -1.0, 1.0),
                               (rect.minX, rect.maxY, 1.0, -1.0), (rect.maxX, rect.maxY, -1.0, -1.0)] {
            path.move(to: CGPoint(x: x + dx * arm, y: y))
            path.addLine(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x, y: y + dy * arm))
        }
        return path
    }
}

// The white button next to the main one (Figma "SCAN AGAIN"): white face, light-blue edge underneath.
private struct SecondaryPillButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(Theme.Fonts.button)
                .foregroundStyle(Theme.Colors.textPrimary)
                .frame(width: 230, height: Theme.Layout.buttonHeight)
        }
        .buttonStyle(Style())
    }

    private struct Style: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .background(Capsule().fill(Theme.Colors.surface))
                .shadow(color: Theme.Colors.border, radius: 0, x: 0, y: configuration.isPressed ? 1 : 4)
                .offset(y: configuration.isPressed ? 3 : 0)
        }
    }
}
