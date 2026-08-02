import SwiftUI
import AppKit

struct CalculatorView: View {

    // MARK: - State

    @State private var displayValue = "0"

    @State private var storedValue: Double?
    @State private var pendingOperator: CalculatorOperator?

    @State private var shouldStartNewNumber = true
    @State private var isScientificMode = false
    @State private var angleMode: AngleMode = .degrees

    @State private var keyboardMonitor: Any?

    // MARK: - Keys

    private let normalKeys: [[CalculatorKey]] = [
        [.digit("7"), .digit("8"), .digit("9"), .operation(.divide)],
        [.digit("4"), .digit("5"), .digit("6"), .operation(.multiply)],
        [.digit("1"), .digit("2"), .digit("3"), .operation(.subtract)],
        [.clear, .digit("0"), .decimal, .operation(.add)]
    ]

    private let scientificKeys: [[ScientificKey]] = [
        [.angleMode, .pi, .squareRoot, .square],
        [.sin, .cos, .tan, .power],
        [.inverseSin, .inverseCos, .inverseTan, .exponential],
        [.logarithm, .naturalLogarithm, .reciprocal, .percent]
    ]

    // MARK: - Body

    var body: some View {
        VStack(spacing: 8) {

            display

            if isScientificMode {
                HStack(alignment: .top, spacing: 10) {

                    scientificKeypad

                    normalKeypad
                }
                .transition(
                    .move(edge: .leading)
                    .combined(with: .opacity)
                )
            } else {
                normalKeypad
                    .transition(.opacity)
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .padding(.bottom, 22)
        .animation(
            .spring(
                response: 0.34,
                dampingFraction: 0.88
            ),
            value: isScientificMode
        )
        .onAppear {
            installKeyboardMonitor()
        }
        .onDisappear {
            removeKeyboardMonitor()
        }
    }

    // MARK: - Display

    private var display: some View {
        HStack(spacing: 6) {

            backspaceButton

            scientificModeButton

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 1) {

                if let pendingOperator {
                    Text(pendingOperator.symbol)
                        .font(
                            .system(
                                size: 9,
                                weight: .semibold,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.white.opacity(0.35))
                }

                Text(displayValue)
                    .font(
                        .system(
                            size: isScientificMode ? 24 : 27,
                            weight: .semibold,
                            design: .rounded
                        )
                    )
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.95))
                    .lineLimit(1)
                    .minimumScaleFactor(0.42)
            }
        }
        .frame(
            width: isScientificMode ? 410 : 246,
            height: 38
        )
        .padding(.horizontal, 9)
        .background {
            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .fill(Color.white.opacity(0.035))
        }
        .overlay {
            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .stroke(
                Color.white.opacity(0.055),
                lineWidth: 0.7
            )
        }
    }

    private var backspaceButton: some View {
        Button {
            deleteLastDigit()
        } label: {
            Image(systemName: "delete.left")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.50))
                .frame(width: 27, height: 27)
                .background {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .fill(Color.white.opacity(0.05))
                }
        }
        .buttonStyle(CalculatorPressStyle())
        .help("Backspace")
    }

    private var scientificModeButton: some View {
        Button {
            isScientificMode.toggle()
        } label: {
            Image(
                systemName: isScientificMode
                    ? "rectangle.compress.vertical"
                    : "function"
            )
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(
                isScientificMode
                    ? .white.opacity(0.95)
                    : .white.opacity(0.50)
            )
            .frame(width: 27, height: 27)
            .background {
                RoundedRectangle(
                    cornerRadius: 8,
                    style: .continuous
                )
                .fill(
                    isScientificMode
                        ? Color.white.opacity(0.15)
                        : Color.white.opacity(0.05)
                )
            }
        }
        .buttonStyle(CalculatorPressStyle())
        .help(
            isScientificMode
                ? "Close scientific calculator"
                : "Open scientific calculator"
        )
    }

    // MARK: - Normal Keypad

    private var normalKeypad: some View {
        VStack(spacing: 5) {

            ForEach(normalKeys, id: \.self) { row in
                HStack(spacing: 5) {

                    ForEach(row, id: \.self) { key in
                        normalButton(key)
                    }
                }
            }

            equalsButton
        }
    }

    private func normalButton(
        _ key: CalculatorKey
    ) -> some View {

        let selectedOperator: Bool = {
            guard case let .operation(operation) = key else {
                return false
            }

            return pendingOperator == operation &&
                shouldStartNewNumber
        }()

        return Button {
            handleNormalKey(key)
        } label: {
            Text(key.title)
                .font(
                    .system(
                        size: key == .clear ? 12 : 15,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white.opacity(0.92))
                .frame(
                    width: isScientificMode ? 47 : 54,
                    height: 28
                )
                .background {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .fill(
                        normalKeyBackground(
                            key,
                            selected: selectedOperator
                        )
                    )
                }
                .overlay {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .stroke(
                        selectedOperator
                            ? Color.white.opacity(0.28)
                            : Color.white.opacity(0.035),
                        lineWidth: 0.7
                    )
                }
        }
        .buttonStyle(CalculatorPressStyle())
    }

    private var equalsButton: some View {
        Button {
            calculateResult()
        } label: {
            Text("=")
                .font(
                    .system(
                        size: 16,
                        weight: .bold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white)
                .frame(
                    width: isScientificMode ? 203 : 231,
                    height: 27
                )
                .background {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .fill(Color.white.opacity(0.14))
                }
                .overlay {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .stroke(
                        Color.white.opacity(0.08),
                        lineWidth: 0.7
                    )
                }
        }
        .buttonStyle(CalculatorPressStyle())
    }

    private func normalKeyBackground(
        _ key: CalculatorKey,
        selected: Bool
    ) -> Color {

        if selected {
            return Color.white.opacity(0.22)
        }

        switch key {
        case .operation:
            return Color.white.opacity(0.14)

        case .clear:
            return Color.white.opacity(0.09)

        default:
            return Color.white.opacity(0.055)
        }
    }

    // MARK: - Scientific Keypad

    private var scientificKeypad: some View {
        VStack(spacing: 5) {

            ForEach(scientificKeys, id: \.self) { row in
                HStack(spacing: 5) {

                    ForEach(row, id: \.self) { key in
                        scientificButton(key)
                    }
                }
            }

            signButton
        }
    }

    private func scientificButton(
        _ key: ScientificKey
    ) -> some View {

        Button {
            handleScientificKey(key)
        } label: {
            Text(
                key == .angleMode
                    ? angleMode.title
                    : key.title
            )
            .font(
                .system(
                    size: 11,
                    weight: .semibold,
                    design: .rounded
                )
            )
            .foregroundStyle(.white.opacity(0.90))
            .frame(width: 42, height: 28)
            .background {
                RoundedRectangle(
                    cornerRadius: 8,
                    style: .continuous
                )
                .fill(
                    key == .angleMode
                        ? Color.white.opacity(0.15)
                        : Color.white.opacity(0.075)
                )
            }
            .overlay {
                RoundedRectangle(
                    cornerRadius: 8,
                    style: .continuous
                )
                .stroke(
                    Color.white.opacity(0.04),
                    lineWidth: 0.7
                )
            }
        }
        .buttonStyle(CalculatorPressStyle())
    }

    private var signButton: some View {
        Button {
            toggleSign()
        } label: {
            Text("+/−")
                .font(
                    .system(
                        size: 12,
                        weight: .semibold,
                        design: .rounded
                    )
                )
                .foregroundStyle(.white.opacity(0.90))
                .frame(width: 183, height: 27)
                .background {
                    RoundedRectangle(
                        cornerRadius: 8,
                        style: .continuous
                    )
                    .fill(Color.white.opacity(0.085))
                }
        }
        .buttonStyle(CalculatorPressStyle())
    }

    // MARK: - Normal Calculator Logic

    private func handleNormalKey(
        _ key: CalculatorKey
    ) {
        switch key {
        case let .digit(digit):
            enterDigit(digit)

        case .decimal:
            enterDecimal()

        case .clear:
            clearCalculator()

        case let .operation(operation):
            selectOperator(operation)
        }
    }

    private func enterDigit(
        _ digit: String
    ) {
        if displayValue == "Error" {
            clearCalculator()
        }

        if shouldStartNewNumber {
            displayValue = digit
            shouldStartNewNumber = false
            return
        }

        guard displayValue.count < 15 else {
            return
        }

        if displayValue == "0" {
            displayValue = digit
        } else if displayValue == "-0" {
            displayValue = "-\(digit)"
        } else {
            displayValue += digit
        }
    }

    private func enterDecimal() {
        if displayValue == "Error" {
            clearCalculator()
        }

        if shouldStartNewNumber {
            displayValue = "0."
            shouldStartNewNumber = false
            return
        }

        guard !displayValue.contains(".") else {
            return
        }

        displayValue += "."
    }

    private func selectOperator(
        _ operation: CalculatorOperator
    ) {
        if displayValue == "Error" {
            clearCalculator()
            return
        }

        guard let currentValue = Double(displayValue) else {
            return
        }

        if let storedValue,
           let pendingOperator,
           !shouldStartNewNumber {

            guard let answer = perform(
                storedValue,
                currentValue,
                using: pendingOperator
            ) else {
                showError()
                return
            }

            self.storedValue = answer
            displayValue = formatted(answer)
        } else {
            storedValue = currentValue
        }

        pendingOperator = operation
        shouldStartNewNumber = true
    }

    private func calculateResult() {
        guard
            displayValue != "Error",
            let firstValue = storedValue,
            let operation = pendingOperator,
            let secondValue = Double(displayValue)
        else {
            return
        }

        guard let answer = perform(
            firstValue,
            secondValue,
            using: operation
        ) else {
            showError()
            return
        }

        displayValue = formatted(answer)
        storedValue = nil
        pendingOperator = nil
        shouldStartNewNumber = true
    }

    private func perform(
        _ firstValue: Double,
        _ secondValue: Double,
        using operation: CalculatorOperator
    ) -> Double? {

        switch operation {
        case .add:
            return firstValue + secondValue

        case .subtract:
            return firstValue - secondValue

        case .multiply:
            return firstValue * secondValue

        case .divide:
            guard secondValue != 0 else {
                return nil
            }

            return firstValue / secondValue

        case .power:
            let result = Foundation.pow(
                firstValue,
                secondValue
            )

            return result.isFinite ? result : nil
        }
    }

    // MARK: - Scientific Logic

    private func handleScientificKey(
        _ key: ScientificKey
    ) {
        if key == .angleMode {
            angleMode =
                angleMode == .degrees
                ? .radians
                : .degrees

            return
        }

        if key == .pi {
            displayValue = formatted(Double.pi)
            shouldStartNewNumber = true
            return
        }

        guard
            displayValue != "Error",
            let value = Double(displayValue)
        else {
            clearCalculator()
            return
        }

        if key == .power {
            storedValue = value
            pendingOperator = .power
            shouldStartNewNumber = true
            return
        }

        let answer: Double?

        switch key {
        case .angleMode, .pi, .power:
            return

        case .squareRoot:
            answer =
                value >= 0
                ? Foundation.sqrt(value)
                : nil

        case .square:
            answer = Foundation.pow(value, 2)

        case .sin:
            answer = Foundation.sin(
                angleForTrig(value)
            )

        case .cos:
            answer = Foundation.cos(
                angleForTrig(value)
            )

        case .tan:
            answer = Foundation.tan(
                angleForTrig(value)
            )

        case .inverseSin:
            guard (-1...1).contains(value) else {
                showError()
                return
            }

            answer = inverseAngle(
                Foundation.asin(value)
            )

        case .inverseCos:
            guard (-1...1).contains(value) else {
                showError()
                return
            }

            answer = inverseAngle(
                Foundation.acos(value)
            )

        case .inverseTan:
            answer = inverseAngle(
                Foundation.atan(value)
            )

        case .logarithm:
            answer =
                value > 0
                ? Foundation.log10(value)
                : nil

        case .naturalLogarithm:
            answer =
                value > 0
                ? Foundation.log(value)
                : nil

        case .exponential:
            let result = Foundation.exp(value)
            answer = result.isFinite ? result : nil

        case .reciprocal:
            answer =
                value != 0
                ? 1 / value
                : nil

        case .percent:
            answer = value / 100
        }

        guard
            let answer,
            answer.isFinite
        else {
            showError()
            return
        }

        displayValue = formatted(answer)
        shouldStartNewNumber = true
    }

    private func angleForTrig(
        _ value: Double
    ) -> Double {
        switch angleMode {
        case .degrees:
            return value * Double.pi / 180

        case .radians:
            return value
        }
    }

    private func inverseAngle(
        _ value: Double
    ) -> Double {
        switch angleMode {
        case .degrees:
            return value * 180 / Double.pi

        case .radians:
            return value
        }
    }

    // MARK: - Editing

    private func deleteLastDigit() {
        if displayValue == "Error" {
            clearCalculator()
            return
        }

        guard !shouldStartNewNumber else {
            return
        }

        displayValue.removeLast()

        if displayValue.isEmpty ||
            displayValue == "-" {

            displayValue = "0"
            shouldStartNewNumber = true
        }
    }

    private func toggleSign() {
        if displayValue == "Error" {
            clearCalculator()
            return
        }

        if displayValue.hasPrefix("-") {
            displayValue.removeFirst()
        } else if displayValue != "0" {
            displayValue = "-\(displayValue)"
        }
    }

    private func clearCalculator() {
        displayValue = "0"
        storedValue = nil
        pendingOperator = nil
        shouldStartNewNumber = true
    }

    private func showError() {
        displayValue = "Error"
        storedValue = nil
        pendingOperator = nil
        shouldStartNewNumber = true
    }

    // MARK: - Formatting

    private func formatted(
        _ value: Double
    ) -> String {

        guard value.isFinite else {
            return "Error"
        }

        if value == 0 {
            return "0"
        }

        if abs(value) >= 1_000_000_000_000 ||
            abs(value) < 0.000001 {

            return String(
                format: "%.7g",
                value
            )
        }

        if value.rounded() == value {
            return String(
                format: "%.0f",
                value
            )
        }

        return String(
            format: "%.9f",
            value
        )
        .replacingOccurrences(
            of: #"0+$"#,
            with: "",
            options: .regularExpression
        )
        .replacingOccurrences(
            of: #"\.$"#,
            with: "",
            options: .regularExpression
        )
    }

    // MARK: - Keyboard

    private func installKeyboardMonitor() {
        removeKeyboardMonitor()

        keyboardMonitor = NSEvent.addLocalMonitorForEvents(
            matching: .keyDown
        ) { event in

            guard handleKeyboardEvent(event) else {
                return event
            }

            return nil
        }
    }

    private func removeKeyboardMonitor() {
        guard let keyboardMonitor else {
            return
        }

        NSEvent.removeMonitor(keyboardMonitor)
        self.keyboardMonitor = nil
    }

    private func handleKeyboardEvent(
        _ event: NSEvent
    ) -> Bool {

        guard
            !event.modifierFlags.contains(.command),
            !event.modifierFlags.contains(.option),
            !event.modifierFlags.contains(.control)
        else {
            return false
        }

        switch event.keyCode {
        case 36, 76:
            calculateResult()
            return true

        case 51, 117:
            deleteLastDigit()
            return true

        case 53:
            clearCalculator()
            return true

        default:
            break
        }

        guard
            let characters =
                event.charactersIgnoringModifiers
        else {
            return false
        }

        var handled = false

        for character in characters {
            switch character {
            case "0"..."9":
                enterDigit(String(character))
                handled = true

            case ".":
                enterDecimal()
                handled = true

            case "+":
                selectOperator(.add)
                handled = true

            case "-":
                selectOperator(.subtract)
                handled = true

            case "*", "x", "X":
                selectOperator(.multiply)
                handled = true

            case "/":
                selectOperator(.divide)
                handled = true

            case "^":
                selectOperator(.power)
                handled = true

            case "=":
                calculateResult()
                handled = true

            case "%":
                handleScientificKey(.percent)
                handled = true

            default:
                break
            }
        }

        return handled
    }
}

// MARK: - Calculator Operator

private enum CalculatorOperator: Hashable {
    case add
    case subtract
    case multiply
    case divide
    case power

    var symbol: String {
        switch self {
        case .add:
            return "+"

        case .subtract:
            return "−"

        case .multiply:
            return "×"

        case .divide:
            return "÷"

        case .power:
            return "xʸ"
        }
    }
}

// MARK: - Normal Calculator Key

private enum CalculatorKey: Hashable {
    case digit(String)
    case decimal
    case clear
    case operation(CalculatorOperator)

    var title: String {
        switch self {
        case let .digit(value):
            return value

        case .decimal:
            return "."

        case .clear:
            return "AC"

        case let .operation(operation):
            return operation.symbol
        }
    }
}

// MARK: - Scientific Key

private enum ScientificKey: Hashable {
    case angleMode
    case pi

    case squareRoot
    case square
    case power

    case sin
    case cos
    case tan

    case inverseSin
    case inverseCos
    case inverseTan

    case logarithm
    case naturalLogarithm
    case exponential

    case reciprocal
    case percent

    var title: String {
        switch self {
        case .angleMode:
            return "DEG"

        case .pi:
            return "π"

        case .squareRoot:
            return "√x"

        case .square:
            return "x²"

        case .power:
            return "xʸ"

        case .sin:
            return "sin"

        case .cos:
            return "cos"

        case .tan:
            return "tan"

        case .inverseSin:
            return "sin⁻¹"

        case .inverseCos:
            return "cos⁻¹"

        case .inverseTan:
            return "tan⁻¹"

        case .logarithm:
            return "log"

        case .naturalLogarithm:
            return "ln"

        case .exponential:
            return "eˣ"

        case .reciprocal:
            return "1/x"

        case .percent:
            return "%"
        }
    }
}

// MARK: - Angle Mode

private enum AngleMode {
    case degrees
    case radians

    var title: String {
        switch self {
        case .degrees:
            return "DEG"

        case .radians:
            return "RAD"
        }
    }
}

// MARK: - Button Press Animation

private struct CalculatorPressStyle: ButtonStyle {

    func makeBody(
        configuration: Configuration
    ) -> some View {

        configuration.label
            .scaleEffect(
                configuration.isPressed ? 0.94 : 1
            )
            .opacity(
                configuration.isPressed ? 0.76 : 1
            )
            .animation(
                .easeOut(duration: 0.08),
                value: configuration.isPressed
            )
    }
}
