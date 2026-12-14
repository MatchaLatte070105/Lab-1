import SwiftUI

struct ContentView: View {
    @State private var input_n = ""
    @State private var result = ""
    @State private var is_error = false
    @State private var cat_happy = false
    @State private var cat_tilt: Double = 0
    @State private var paw_pop = false

    // Color palette matching the mockup vibe: clean white, ink black, peach accent
    private let bg_color = Color(red: 0.99, green: 0.985, blue: 0.975)
    private let ink_color = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let accent_peach = Color(red: 0.96, green: 0.65, blue: 0.38)
    private let soft_peach = Color(red: 0.99, green: 0.92, blue: 0.85)

    var body: some View {
        ZStack {
            bg_color.ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 8)

                // Black cat area + small doodle-style paw print
                ZStack {
                    if paw_pop {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(accent_peach)
                            .rotationEffect(.degrees(18))
                            .offset(x: 56, y: -34)
                            .transition(.scale.combined(with: .opacity))
                    }

                    BlackCatDoodleView(isHappy: cat_happy, isError: is_error)
                        .frame(width: 112, height: 96)
                        .rotationEffect(.degrees(cat_tilt))
                }

                VStack(spacing: 4) {
                    Text("Number Calculator")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(ink_color)

                    Text("n² · n³ · double n")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ink_color.opacity(0.6))
                }

                // Pill-shaped number input box with border
                HStack(spacing: 10) {
                    Image(systemName: "number")
                        .foregroundStyle(ink_color.opacity(0.65))

                    TextField("Enter a number", text: $input_n)
                        .keyboardType(.numberPad)
                        .foregroundStyle(ink_color)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(ink_color, lineWidth: 1.8)
                )

                // Action buttons: 2 primary peach buttons + 1 secondary black-bordered button
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Button {
                            calculate { n in n * n }
                        } label: {
                            Text("Calculate n²")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                        }
                        .buttonStyle(DoodleButtonStyle(
                            fill: accent_peach,
                            stroke: ink_color,
                            foreground: ink_color
                        ))

                        Button {
                            calculate { n in n * n * n }
                        } label: {
                            Text("Calculate n³")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                        }
                        .buttonStyle(DoodleButtonStyle(
                            fill: accent_peach,
                            stroke: ink_color,
                            foreground: ink_color
                        ))
                    }

                    Button {
                        calculate { n in n * 2 }
                    } label: {
                        Text("Double n")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                    }
                    .buttonStyle(DoodleButtonStyle(
                        fill: .white,
                        stroke: ink_color,
                        foreground: ink_color
                    ))
                }

                // Result display box
                VStack(alignment: .leading, spacing: 6) {
                    Text("RESULT")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(ink_color.opacity(0.55))

                    Text(result.isEmpty ? "Waiting for input..." : "Result: \(result)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(is_error ? Color(red: 0.78, green: 0.22, blue: 0.22) : ink_color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(18)
                .background(is_error ? Color(red: 1.0, green: 0.93, blue: 0.93) : soft_peach.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(ink_color, lineWidth: 1.8)
                )

                Spacer()
            }
            .padding(.horizontal, 22)
        }
    }

    // Helper to reuse valid integer checking logic for every calculation
    private func calculate(operation: (Int) -> Int) {
        if let n = Int(input_n) {
            let value = operation(n)
            result = "\(value)"
            is_error = false
            trigger_happy_reaction()
        } else {
            result = "Please enter a valid number."
            is_error = true
            trigger_error_reaction()
        }
    }

    private func trigger_happy_reaction() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.55)) {
            cat_happy = true
            paw_pop = true
            cat_tilt = -5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.easeOut(duration: 0.25)) {
                cat_happy = false
                paw_pop = false
                cat_tilt = 0
            }
        }
    }

    private func trigger_error_reaction() {
        cat_happy = false
        withAnimation(.easeInOut(duration: 0.08).repeatCount(4, autoreverses: true)) {
            cat_tilt = 7
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            cat_tilt = 0
        }
    }
}

// Rounded/pill button style with black border and subtle press sink effect
private struct DoodleButtonStyle: ButtonStyle {
    let fill: Color
    let stroke: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .background(fill)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(stroke, lineWidth: 1.8)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// Minimalist black cat in flat illustration style + white outline inside
private struct BlackCatDoodleView: View {
    let isHappy: Bool
    let isError: Bool

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let black = Color(red: 0.10, green: 0.10, blue: 0.12)
            let cream = Color(red: 0.99, green: 0.985, blue: 0.975)

            // Left ear
            var leftEar = Path()
            leftEar.move(to: CGPoint(x: w * 0.22, y: h * 0.42))
            leftEar.addLine(to: CGPoint(x: w * 0.26, y: h * 0.12))
            leftEar.addLine(to: CGPoint(x: w * 0.45, y: h * 0.30))
            leftEar.closeSubpath()

            // Right ear
            var rightEar = Path()
            rightEar.move(to: CGPoint(x: w * 0.55, y: h * 0.30))
            rightEar.addLine(to: CGPoint(x: w * 0.74, y: h * 0.12))
            rightEar.addLine(to: CGPoint(x: w * 0.78, y: h * 0.42))
            rightEar.closeSubpath()

            // Large rounded cat head
            let headRect = CGRect(x: w * 0.18, y: h * 0.24, width: w * 0.64, height: h * 0.58)
            let head = Path(ellipseIn: headRect)

            context.fill(leftEar, with: .color(black))
            context.fill(rightEar, with: .color(black))
            context.fill(head, with: .color(black))

            // Cat eyes: wide open normally, curved when happy, slightly squinted on error
            if isHappy {
                var leftArc = Path()
                leftArc.addArc(
                    center: CGPoint(x: w * 0.37, y: h * 0.54),
                    radius: w * 0.065,
                    startAngle: .degrees(190),
                    endAngle: .degrees(350),
                    clockwise: false
                )
                context.stroke(leftArc, with: .color(cream), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))

                var rightArc = Path()
                rightArc.addArc(
                    center: CGPoint(x: w * 0.63, y: h * 0.54),
                    radius: w * 0.065,
                    startAngle: .degrees(190),
                    endAngle: .degrees(350),
                    clockwise: false
                )
                context.stroke(rightArc, with: .color(cream), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
            } else {
                let eyeW = w * 0.12
                let eyeH = isError ? h * 0.11 : h * 0.15
                let leftEye = Path(ellipseIn: CGRect(x: w * 0.31, y: h * 0.43, width: eyeW, height: eyeH))
                let rightEye = Path(ellipseIn: CGRect(x: w * 0.57, y: h * 0.43, width: eyeW, height: eyeH))

                context.fill(leftEye, with: .color(cream))
                context.fill(rightEye, with: .color(cream))

                // Small pupils
                let pupilSize = w * 0.045
                let leftPupil = Path(ellipseIn: CGRect(x: w * 0.345, y: h * 0.48, width: pupilSize, height: pupilSize))
                let rightPupil = Path(ellipseIn: CGRect(x: w * 0.605, y: h * 0.48, width: pupilSize, height: pupilSize))
                context.fill(leftPupil, with: .color(black))
                context.fill(rightPupil, with: .color(black))
            }

            // Small peach nose
            let nose = Path(ellipseIn: CGRect(x: w * 0.47, y: h * 0.60, width: w * 0.06, height: h * 0.045))
            context.fill(nose, with: .color(Color(red: 0.96, green: 0.65, blue: 0.38)))

            // Cute little mouth
            var mouth = Path()
            if isError {
                mouth.move(to: CGPoint(x: w * 0.43, y: h * 0.70))
                mouth.addQuadCurve(
                    to: CGPoint(x: w * 0.57, y: h * 0.70),
                    control: CGPoint(x: w * 0.50, y: h * 0.65)
                )
            } else {
                mouth.move(to: CGPoint(x: w * 0.44, y: h * 0.67))
                mouth.addQuadCurve(
                    to: CGPoint(x: w * 0.50, y: h * 0.67),
                    control: CGPoint(x: w * 0.47, y: h * 0.72)
                )
                mouth.addQuadCurve(
                    to: CGPoint(x: w * 0.56, y: h * 0.67),
                    control: CGPoint(x: w * 0.53, y: h * 0.72)
                )
            }
            context.stroke(mouth, with: .color(cream), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
    }
}

#Preview {
    ContentView()
}
