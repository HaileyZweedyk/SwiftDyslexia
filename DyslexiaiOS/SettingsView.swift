import SwiftUI

struct SettingsView: View {

    @ObservedObject var viewModel: AppViewModel

    @State private var red: Double = 0
    @State private var green: Double = 224
    @State private var blue: Double = 0

    var body: some View {

        VStack(alignment: .leading, spacing: 20) {

            Text("Word Length Range")

            RangeSlider(

                range: Binding<ClosedRange<Float>>(

                    get: {

                        ClosedRange<Float>(
                            uncheckedBounds: (
                                lower: viewModel.minLength,
                                upper: viewModel.maxLength
                            )
                        )
                    },

                    set: { newRange in

                        viewModel.updateLengthRange(

                            min: newRange.lowerBound,

                            max: newRange.upperBound
                        )
                    }
                ),

                bounds: 3.0...15.0
            )

            Text(
                "Min: \(Int(viewModel.minLength))   Max: \(Int(viewModel.maxLength))"
            )

            Divider()

            Text("Letter Background Color (RGB)")

            VStack(alignment: .leading) {

                Text("Red: \(Int(red))")

                Slider(value: $red, in: 0...255)

                Text("Green: \(Int(green))")

                Slider(value: $green, in: 0...255)

                Text("Blue: \(Int(blue))")

                Slider(value: $blue, in: 0...255)
            }

            RoundedRectangle(cornerRadius: 8)

                .fill(viewModel.letterColor)

                .frame(width: 80, height: 80)

                .overlay(

                    RoundedRectangle(cornerRadius: 8)

                        .stroke(Color.black)
                )

            Spacer()
        }

        .padding()

        .onChange(of: red) { _ in updateColor() }

        .onChange(of: green) { _ in updateColor() }

        .onChange(of: blue) { _ in updateColor() }
    }

    private func updateColor() {

        viewModel.updateLetterColor(

            r: Int(red),

            g: Int(green),

            b: Int(blue)
        )
    }
}
