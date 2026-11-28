import SwiftUI

enum CalcStation: Int, CaseIterable {
    case calculator
    case yard
    case tree

    func moved(by delta: Int) -> CalcStation {
        let count = Self.allCases.count
        let raw = (rawValue + delta % count + count) % count
        return CalcStation(rawValue: raw) ?? .calculator
    }

    var identifier: String {
        switch self {
        case .calculator: "station.calculator"
        case .yard: "station.yard"
        case .tree: "station.tree"
        }
    }

    var title: String {
        switch self {
        case .calculator:
            return L10n.text("Calculator", "Számológép")
        case .yard:
            return L10n.text("Infix to Postfix", "Infixből postfix")
        case .tree:
            return L10n.text("Expression tree", "Kifejezésfa")
        }
    }
}

struct TreeCalcRoot: View {
    @State private var model = CalculatorModel()
    @State private var theme = ThemeStore()
    @State private var station = CalcStation.calculator
    @State private var walk = TreeWalk()
    @State private var yard = YardWalk()
    @State private var path = NavigationPath()
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                stationDots
                Group {
                    switch station {
                    case .calculator:
                        CalculatorScreen(model: model)
                    case .yard:
                        YardScreen(state: model.state, playback: $yard.playback, userStep: $yard.userStep)
                    case .tree:
                        TreeScreen(
                            state: model.state,
                            playback: $walk.playback,
                            userStep: $walk.userStep,
                            collapsed: $walk.collapsed
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { CalcBackground() }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    TreeCalcMark(
                        caption: station == .calculator ? "" : station.title,
                        captionColor: screenInk(scheme),
                        captionUnderlined: station == .yard
                    )
                }
                if station == .calculator {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            station = .tree
                        } label: {
                            Image(systemName: "point.3.connected.trianglepath.dotted")
                                .font(.body.weight(.semibold))
                        }
                        .accessibilityIdentifier("tree.open")
                        .accessibilityLabel(L10n.text("Expression tree", "Kifejezésfa"))
                    }
                } else {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            station = .calculator
                        } label: {
                            Image(systemName: "chevron.backward")
                                .font(.body.weight(.semibold))
                        }
                        .accessibilityIdentifier(station == .tree ? "tree.back" : "yard.back")
                        .accessibilityLabel(L10n.text("Back", "Vissza"))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(L10n.text("Help", "Súgó")) { path.append("help") }
                        Button(L10n.text("About", "Névjegy")) { path.append("about") }
                        Menu(L10n.text("Theme", "Téma")) {
                            themeButton(.auto, L10n.text("Auto", "Automatikus"))
                            themeButton(.light, L10n.text("Light", "Világos"))
                            themeButton(.dark, L10n.text("Dark", "Sötét"))
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityIdentifier("mainMenu")
                    .accessibilityLabel(L10n.text("More options", "További lehetőségek"))
                }
            }
            .modifier(StationSwipe(station: $station))
            .navigationDestination(for: String.self) { route in
                if route == "help" {
                    HelpScreen()
                } else {
                    AboutScreen()
                }
            }
        }
        .onChange(of: model.state.postfix) { _, _ in
            walk.playback = PostfixPlayback()
            walk.collapsed = []
            yard.playback = PostfixPlayback()
            yard.userStep = false
        }
        .preferredColorScheme(theme.preferredScheme)
        .tint(CalcColor.title)
    }

    private var stationDots: some View {
        HStack(spacing: 8) {
            ForEach(CalcStation.allCases, id: \.self) { item in
                let selected = item == station
                Button {
                    station = item
                } label: {
                    Capsule()
                        .fill(selected ? CalcColor.magenta : CalcColor.magenta.opacity(0.35))
                        .frame(width: selected ? 18 : 6, height: 6)
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(item.identifier)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.top, 4)
        .frame(maxWidth: .infinity)
    }

    private func themeButton(_ choice: ThemeChoice, _ title: String) -> some View {
        Button {
            theme.mode = choice
        } label: {
            if theme.mode == choice {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
}

func shouldSwitchTree(width: CGFloat, height: CGFloat) -> Bool {
    abs(width) > 48 && abs(width) > abs(height) * 1.4
}

func stationStep(width: CGFloat, height: CGFloat) -> Int {
    guard shouldSwitchTree(width: width, height: height) else { return 0 }
    return width < 0 ? 1 : -1
}

struct StationSwipe: ViewModifier {
    @Binding var station: CalcStation

    func body(content: Content) -> some View {
        content.gesture(
            DragGesture(minimumDistance: 48).onEnded { value in
                let delta = stationStep(width: value.translation.width, height: value.translation.height)
                if delta != 0 {
                    station = station.moved(by: delta)
                }
            }
        )
    }
}
