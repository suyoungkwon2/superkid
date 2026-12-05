import SwiftUI

// B3 "Level 1 cleared!" and B4 "Badges", drawn by ONE view so the big badge can glide into the first card.
// Figma (file 1hygQarzh0D71Tm6hz2QyY): 1191:12826 (level cleared, mint sky) and 1191:12921 (badge list).
//
// What happens:
//  1. The badge pops in (starts a bit small, grows past its size, settles). The clouds drift slowly from the
//     left and right edges toward the middle, so the screen feels like "level clear".
//  2. After Tuning.levelClearSeconds the mission switches to `.badges` inside withAnimation.
//     The badge shrinks into the first card (matchedGeometryEffect) while the screen changes to the blue list.
struct B3LevelClear: View {
    @ObservedObject var mission: DemoMission
    @Namespace private var badgeSpace

    private var isCleared: Bool { mission.step == .levelClear }

    var body: some View {
        ZStack {
            if isCleared {
                LevelClearScene(marbles: mission.marbles, badgeSpace: badgeSpace)
                    .transition(.opacity)
            } else {
                BadgeListScene(mission: mission, badgeSpace: badgeSpace)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - B3 · Level 1 cleared!

private struct LevelClearScene: View {
    let marbles: Int
    let badgeSpace: Namespace.ID

    @State private var popped = false     // the badge has popped in
    @State private var gathered = false   // the clouds have drifted to the middle
    @State private var textShown = false

    var body: some View {
        ZStack {
            Color(hex: 0xC2EEDC).ignoresSafeArea()      // Figma mint sky
            warmGlow
            ClearSparkles()
            ClearClouds(gathered: gathered)

            VStack(spacing: 0) {
                Spacer().frame(height: 106)
                Image("badge_pan")
                    .resizable().scaledToFit()
                    .frame(width: 331, height: 356)
                    .matchedGeometryEffect(id: "badge", in: badgeSpace)
                    // Pop: starts small and soft, grows a little past its size, then settles.
                    .scaleEffect(popped ? 1 : 0.55)
                    .opacity(popped ? 1 : 0)
                    .accessibilityHidden(true)
                Spacer().frame(height: 46)
                VStack(spacing: 6) {
                    Text("Level 1 cleared!")
                        .font(.custom("Nunito-Black", size: 44))
                        .foregroundStyle(Theme.Colors.textPrimary)
                    Text("You earned the Pan fire badge and \(marbles) marbles.")
                        .font(.custom("Nunito-Bold", size: 22))
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                .opacity(textShown ? 1 : 0)
                .offset(y: textShown ? 0 : 12)
                Spacer(minLength: 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.55)) { popped = true }
            withAnimation(.easeOut(duration: 0.6).delay(0.5)) { textShown = true }
            withAnimation(.easeOut(duration: Tuning.cloudGatherSeconds)) { gathered = true }
        }
    }

    // The soft yellow-white light behind the badge (Figma "Light · Broad warm bloom").
    private var warmGlow: some View {
        RadialGradient(colors: [Color(hex: 0xFFF6D6).opacity(0.95), Color(hex: 0xFFF6D6).opacity(0)],
                       center: .center, startRadius: 0, endRadius: 400)
            .frame(width: 880, height: 720)
            .scaleEffect(popped ? 1 : 0.6)
            .opacity(popped ? 1 : 0)
            .offset(y: -40)
    }
}

private struct ClearSparkles: View {
    // Figma: six tiny white four-point stars (x, y, size).
    private let stars: [(CGFloat, CGFloat, CGFloat)] = [
        (330, 170, 16), (860, 190, 14), (300, 380, 10), (900, 360, 12), (520, 120, 10), (700, 110, 12),
    ]
    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / 1194, sy = geo.size.height / 834
            ForEach(stars.indices, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: stars[i].2 * 1.4))
                    .foregroundStyle(.white.opacity(0.9))
                    .position(x: (stars[i].0 + stars[i].2 / 2) * sx, y: (stars[i].1 + stars[i].2 / 2) * sy)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Clouds

// Soft clouds from the Figma frame. Distant ones are faint, the two big ones at the bottom corners are white.
// Every cloud starts pushed away from the middle (left ones to the left, right ones to the right) and
// glides in a little while the "gathered" flag turns true. Positions are in Figma points (1194 x 834).
private struct ClearClouds: View {
    let gathered: Bool

    private struct Cloud { let x: CGFloat; let y: CGFloat; let w: CGFloat; let h: CGFloat; let opacity: Double }
    private let distant: [Cloud] = [
        Cloud(x: 77, y: 97, w: 197, h: 77, opacity: 0.38),
        Cloud(x: 853, y: 69, w: 251, h: 102, opacity: 0.38),
        Cloud(x: 120, y: 472, w: 215, h: 87, opacity: 0.30),
        Cloud(x: 820, y: 432, w: 225, h: 89, opacity: 0.30),
        Cloud(x: 450, y: 45, w: 145, h: 65, opacity: 0.25),
    ]

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / 1194
            let pull = CGFloat(Tuning.cloudGatherDistance)
            ZStack(alignment: .topLeading) {
                ForEach(distant.indices, id: \.self) { i in
                    let c = distant[i]
                    let side: CGFloat = (c.x + c.w / 2) < 597 ? -1 : 1     // which side of the middle
                    let far: CGFloat = c.w > 200 ? 1 : 0.7                  // bigger clouds travel a bit more
                    CloudShape()
                        .fill(Color.white.opacity(c.opacity))
                        .frame(width: c.w * s, height: c.h * s)
                        .offset(x: c.x * s + (gathered ? 0 : side * pull * far * s),
                                y: c.y * s * geo.size.height / (834 * s))
                }
                foreground(side: -1, pull: pull, s: s, height: geo.size.height)
                foreground(side: 1, pull: pull, s: s, height: geo.size.height)
            }
        }
        .allowsHitTesting(false)
    }

    // The big white clouds in the bottom corners, built from the Figma "billow" ellipses.
    @ViewBuilder private func foreground(side: CGFloat, pull: CGFloat, s: CGFloat, height: CGFloat) -> some View {
        // (x, y, w, h) of the ellipses, in Figma points.
        let billows: [CGRect] = side < 0
            ? [CGRect(x: -98, y: 713, width: 205, height: 94), CGRect(x: -24, y: 637, width: 179, height: 155),
               CGRect(x: 116, y: 698, width: 161, height: 91), CGRect(x: -15, y: 751, width: 273, height: 61),
               CGRect(x: -61, y: 590, width: 161, height: 172)]
            : [CGRect(x: 918, y: 704, width: 194, height: 84), CGRect(x: 1011, y: 626, width: 184, height: 155),
               CGRect(x: 1150, y: 684, width: 151, height: 100), CGRect(x: 983, y: 751, width: 308, height: 57),
               CGRect(x: 1120, y: 570, width: 159, height: 182)]
        ZStack(alignment: .topLeading) {
            ForEach(billows.indices, id: \.self) { i in
                Ellipse().fill(Color.white)
                    .frame(width: billows[i].width * s, height: billows[i].height * s)
                    .offset(x: billows[i].minX * s, y: billows[i].minY * s + (height - 834 * s))
            }
        }
        .offset(x: gathered ? 0 : side * pull * 1.3 * s)
    }
}

// A simple cumulus: a flat base with three round bumps on top.
private struct CloudShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let baseH = r.height * 0.45
        p.addRoundedRect(in: CGRect(x: r.minX, y: r.maxY - baseH, width: r.width, height: baseH),
                         cornerSize: CGSize(width: baseH / 2, height: baseH / 2))
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.12, y: r.minY + r.height * 0.30, width: r.width * 0.34, height: r.height * 0.62))
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.30, y: r.minY, width: r.width * 0.40, height: r.height * 0.85))
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.56, y: r.minY + r.height * 0.28, width: r.width * 0.32, height: r.height * 0.64))
        return p
    }
}

// MARK: - B4 · Badges

private struct BadgeListScene: View {
    @ObservedObject var mission: DemoMission
    let badgeSpace: Namespace.ID

    private struct Card: Identifiable {
        enum State { case earned, playing(Double), locked }
        let id: String
        let title: String
        let detail: String
        let art: String
        let state: State
    }
    private struct BadgeGroup: Identifiable {
        let id: String
        let title: String
        let count: String
        let cards: [Card]
    }
    // Same text as Figma frame 1191:12921.
    private let groups: [BadgeGroup] = [
        BadgeGroup(id: "kitchen", title: "Fire in the kitchen", count: "1 / 3", cards: [
            Card(id: "pan", title: "Pan fire", detail: "Level 1 · Find the fire and get out.", art: "badge_pan", state: .earned),
            Card(id: "microwave", title: "Microwave fire", detail: "Level 2 · Close the door and call for help.", art: "badge_locked_microwave", state: .playing(0.34)),
            Card(id: "oven", title: "Oven fire", detail: "Level 3 · Keep it shut and get out.", art: "badge_locked_oven", state: .locked),
        ]),
        BadgeGroup(id: "dad", title: "Dad collapsed!", count: "0 / 3", cards: [
            Card(id: "fell", title: "Fell down", detail: "Level 1 · Check on Dad and call 911.", art: "badge_locked_dad", state: .locked),
            Card(id: "choking", title: "Choking", detail: "Level 2 · Tell 911 what happened.", art: "badge_locked_dad", state: .locked),
            Card(id: "wake", title: "Won't wake up", detail: "Level 3 · Open the door for helpers.", art: "badge_locked_dad", state: .locked),
        ]),
        BadgeGroup(id: "tornado", title: "Tornado", count: "0 / 3", cards: [
            Card(id: "siren", title: "Siren", detail: "Level 1 · Find the safe room.", art: "badge_locked_tornado", state: .locked),
            Card(id: "night", title: "Night siren", detail: "Level 2 · Go low and cover your head.", art: "badge_locked_tornado", state: .locked),
            Card(id: "lights", title: "Lights out", detail: "Level 3 · Stay put until it is safe.", art: "badge_locked_tornado", state: .locked),
        ]),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text("Badges").font(Theme.Fonts.title).foregroundStyle(Theme.Colors.textPrimary)
                HStack {
                    Button { mission.restart() } label: {
                        Image(systemName: "house.fill")
                            .font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(Theme.Colors.accent))
                    }
                    Spacer()
                }
            }
            .padding(.top, 48).padding(.horizontal, Theme.Layout.edge)

            VStack(spacing: 14) {
                ForEach(groups) { group in
                    VStack(spacing: 6) {
                        HStack {
                            Text(group.title).font(.custom("Nunito-Black", size: 22))
                            Spacer()
                            Text(group.count).font(.custom("Nunito-ExtraBold", size: 16)).foregroundStyle(Theme.Colors.textSecondary)
                        }
                        .foregroundStyle(Theme.Colors.textPrimary)
                        HStack(spacing: 24) {
                            ForEach(group.cards) { card in cardView(card) }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Layout.edge)
            .padding(.top, 14)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.primarySubtle.ignoresSafeArea())
    }

    @ViewBuilder private func cardView(_ card: Card) -> some View {
        let isPan = card.id == "pan"
        let locked: Bool = { if case .locked = card.state { return true } else { return false } }()
        let playing: Bool = { if case .playing = card.state { return true } else { return false } }()

        HStack(alignment: .top, spacing: 20) {
            // The Pan badge is the one that arrives from the big "Level 1 cleared!" badge.
            badgeArt(card: card, isPan: isPan)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.title).font(.custom("Nunito-Black", size: 20))
                    .foregroundStyle(locked ? Theme.Colors.textSecondary : Theme.Colors.textPrimary)
                Text(card.detail).font(.custom("Nunito-Bold", size: 14))
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                progressBar(card.state)
                    .padding(.bottom, 10)
                statusChip(card.state)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 24).padding(.trailing, 20).padding(.vertical, 20)
        .frame(height: 164)
        .background(RoundedRectangle(cornerRadius: 28).fill(Theme.Colors.surface))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Theme.Colors.primary, lineWidth: playing ? 3 : 0))
        .overlay(alignment: .topTrailing) {
            if isPan {
                Text("NEW!").font(.custom("Nunito-Black", size: 14)).foregroundStyle(.white)
                    .frame(width: 60, height: 26)
                    .background(Capsule().fill(Color(hex: 0xFF8A3D)))
                    .offset(x: -10, y: -10)
            }
        }
    }

    private func badgeArt(card: Card, isPan: Bool) -> some View {
        Group {
            if isPan {
                Image(card.art).resizable().scaledToFit()
                    .matchedGeometryEffect(id: "badge", in: badgeSpace)
            } else {
                Image(card.art).resizable().scaledToFit()
            }
        }
        .frame(width: 115, height: 124)
        .accessibilityHidden(true)
    }

    private func progressBar(_ state: Card.State) -> some View {
        let fill: Double = {
            switch state { case .earned: return 1; case .playing(let v): return v; case .locked: return 0 }
        }()
        let color: Color = { if case .earned = state { return Theme.Colors.safe } else { return Theme.Colors.primary } }()
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.Colors.border.opacity(0.6))
                Capsule().fill(color).frame(width: geo.size.width * fill)
            }
        }
        .frame(height: 8)
    }

    @ViewBuilder private func statusChip(_ state: Card.State) -> some View {
        switch state {
        case .earned:
            Text("Earned ✓").font(.custom("Nunito-Black", size: 16)).foregroundStyle(Theme.Colors.safe)
                .frame(width: 108, height: 30).background(Capsule().fill(Theme.Colors.safeSubtle))
        case .playing:
            // Demo shortcut: "Play" goes on to the practice 911 call.
            Button { mission.startCall() } label: {
                Text("Play").font(.custom("Nunito-Black", size: 16)).foregroundStyle(.white)
                    .frame(width: 108, height: 30).background(Capsule().fill(Theme.Colors.primary))
            }
        case .locked:
            Text("Locked").font(.custom("Nunito-Black", size: 16)).foregroundStyle(Theme.Colors.textSecondary)
                .frame(width: 108, height: 30).background(Capsule().fill(Theme.Colors.primarySubtle))
        }
    }
}
