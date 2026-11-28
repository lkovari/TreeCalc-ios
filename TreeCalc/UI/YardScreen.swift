import SwiftUI

struct YardWalk {
    var playback = PostfixPlayback()
    var userStep = false
}

struct YardScreen: View {
    var state: EvaluationResult
    @Binding var playback: PostfixPlayback
    @Binding var userStep: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            controls
            if steps.isEmpty {
                Text(L10n.text(
                    "Evaluate an expression with = to see the conversion.",
                    "Az = után itt látszik, hogyan lesz a képletből postfix."
                ))
                .font(.body)
                .foregroundStyle(chrome.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("yard.empty")
            } else {
                incoming
                output
                Text(L10n.text("Operator stack", "Operátorverem"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(chrome.ink)
                operatorStack
                Text(sentence)
                    .font(.body)
                    .foregroundStyle(chrome.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("yard.sentence")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .task(id: playbackClock) {
            if stepped {
                if playback.running {
                    playback.running = false
                }
                return
            }
            guard playback.running else { return }
            do {
                try await Task.sleep(for: .milliseconds(700))
            } catch {
                return
            }
            guard !Task.isCancelled, playback.running, !stepped else { return }
            playback.tick(count: steps.count)
        }
    }

    private var controls: some View {
        HStack(alignment: .center, spacing: 4) {
            HStack(spacing: 4) {
                Toggle(isOn: stepBinding) {}
                    .labelsHidden()
                    .controlSize(.small)
                    .disabled(!switchEnabled)
                    .accessibilityIdentifier("yard.step")
                    .accessibilityLabel(L10n.text("Step by step", "Lépésenként"))
                Text(L10n.text("Step by step", "Lépésenként"))
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .foregroundStyle(chrome.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showStop {
                playbackKey(
                    title: L10n.text("Stop", "Megállítás"),
                    enabled: true,
                    identifier: "yard.playback.stop"
                ) {
                    playback.stop()
                }
            }
            playbackKey(
                title: playbackLabel,
                enabled: playbackEnabled,
                identifier: "yard.playback"
            ) {
                if stepped {
                    playback.step(count: steps.count)
                } else {
                    playback.toggle(count: steps.count, stepByStep: false)
                }
            }
        }
    }

    private var incoming: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(L10n.text("Incoming", "Bejövő"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(chrome.ink)
            ScrollView {
                Text(incomingText)
                    .font(.body.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .animation(motion, value: playback.index)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 120, alignment: .topLeading)
            .modifier(WellChrome())
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier("yard.incoming")
            .accessibilityLabel(incomingLabel)
        }
    }

    private var output: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(L10n.text("Output", "Kimenet"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(chrome.ink)
                Text(L10n.text("input of the expression tree", "a kifejezésfa bemenete"))
                    .font(.caption)
                    .foregroundStyle(chrome.muted)
                    .lineLimit(1)
            }
            ScrollView {
                Text(outputText)
                    .font(.body.weight(.medium))
                    .foregroundStyle(chrome.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(outputText)
                    .transition(reduceMotion ? .identity : .opacity)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 120, alignment: .topLeading)
            .modifier(WellChrome())
            .animation(outputMotion, value: outputText)
            .accessibilityElement(children: .ignore)
            .accessibilityIdentifier("yard.output")
            .accessibilityLabel(outputText)
        }
    }

    private var operatorStack: some View {
        ScrollView {
            if plates.isEmpty {
                Text(L10n.text("empty", "üres"))
                    .font(.body.weight(.medium))
                    .foregroundStyle(chrome.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(spacing: 4) {
                    ForEach(Array(plates.enumerated().reversed()), id: \.offset) { index, plate in
                        let top = index == plates.count - 1
                        let label = plateLabel(plate)
                        Text(label)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(top ? chrome.selectedInk : chrome.ink)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                top ? chrome.selectedFill : chrome.chipFill,
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(top ? chrome.selectedLine : chrome.chipLine, lineWidth: top ? 2 : 1)
                            }
                            .transition(reduceMotion ? .identity : .move(edge: .top).combined(with: .opacity))
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .modifier(WellChrome())
        .animation(stackMotion, value: plateKey)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("yard.stack")
        .accessibilityLabel(stackLabel)
    }

    private func playbackKey(
        title: String,
        enabled: Bool,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
        }
        .buttonStyle(PlaybackKeyStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.38)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(title)
    }

    private var steps: [YardStep] {
        state.yardSteps
    }

    private var selected: YardStep? {
        guard let index = playback.index, steps.indices.contains(index) else { return nil }
        return steps[index]
    }

    private var formula: String {
        steps.first?.formula ?? ""
    }

    private var tokens: [String] {
        formula.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
    }

    private var incomingText: AttributedString {
        let parts = displayedTokens
        var text = AttributedString()
        for (index, token) in parts.enumerated() {
            if index > 0 {
                var space = AttributedString(" ")
                space.foregroundColor = chrome.ink
                text.append(space)
            }
            var piece = AttributedString(token)
            if index == selected?.focus {
                piece.backgroundColor = chrome.selectedFill
                piece.foregroundColor = chrome.selectedInk
            } else {
                piece.foregroundColor = chrome.ink
            }
            text.append(piece)
        }
        return text
    }

    private var displayedTokens: [String] {
        guard let focus = selected?.focus, tokens.indices.contains(focus) else { return tokens }
        var parts = tokens
        if let precedence = selected?.focusPrecedence {
            parts[focus] = tokens[focus] + precedenceSubscript(precedence)
        }
        return parts
    }

    private var incomingLabel: String {
        guard let focus = selected?.focus, displayedTokens.indices.contains(focus) else { return formula }
        let slice = displayedTokens[focus]
        return L10n.text("Expression highlight: \(slice)", "Kifejezés kiemelés: \(slice)")
    }

    private var outputText: String {
        guard let output = selected?.output, !output.isEmpty else {
            return L10n.text("empty", "üres")
        }
        return output.joined(separator: ", ")
    }

    private var plates: [YardPlate] {
        selected?.stack ?? []
    }

    private var plateKey: String {
        plates.map { plateLabel($0) }.joined(separator: "|")
    }

    private var stackLabel: String {
        guard let top = plates.last else { return L10n.text("empty", "üres") }
        return L10n.text("Stack top: \(plateLabel(top))", "Verem teteje: \(plateLabel(top))")
    }

    private var sentence: String {
        guard let selected else { return "—" }
        return yardSentenceText(selected.sentence, hungarian: L10n.hungarian)
    }

    private func plateLabel(_ plate: YardPlate) -> String {
        guard let precedence = plate.precedence else { return plate.symbol }
        return plate.symbol + precedenceSubscript(precedence)
    }

    private var stepped: Bool {
        reduceMotion || userStep
    }

    private var switchEnabled: Bool {
        !reduceMotion
    }

    private var stepBinding: Binding<Bool> {
        Binding(
            get: { stepped },
            set: { checked in
                guard switchEnabled else { return }
                userStep = checked
                if checked {
                    playback.running = false
                }
            }
        )
    }

    private var onLastStep: Bool {
        guard stepped, let index = playback.index, !steps.isEmpty else { return false }
        return index == steps.count - 1
    }

    private var playbackEnabled: Bool {
        !steps.isEmpty && !onLastStep
    }

    private var showStop: Bool {
        stepped && playback.index != nil
    }

    private var playbackLabel: String {
        if !stepped && playback.running {
            return L10n.text("Pause", "Szünet")
        }
        if stepped, playback.index != nil {
            return L10n.text("Next", "Következő")
        }
        return L10n.text("Play", "Lejátszás")
    }

    private var playbackClock: String {
        "\(playback.running)-\(playback.index ?? -1)-\(stepped)-\(steps.count)"
    }

    private var motion: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.22)
    }

    private var outputMotion: Animation? {
        guard !reduceMotion, selected?.motion == .toOutput || selected?.motion == .vanish else { return nil }
        return .easeInOut(duration: 0.22)
    }

    private var stackMotion: Animation? {
        guard !reduceMotion, selected?.motion == .toStack || selected?.motion == .vanish else { return nil }
        return .easeInOut(duration: 0.28)
    }

    private var chrome: TreeChrome {
        TreeChrome.make(scheme)
    }
}
