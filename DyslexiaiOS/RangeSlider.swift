import SwiftUI

struct RangeSlider: View {

    @Binding var range: ClosedRange<Float>
    let bounds: ClosedRange<Float>

    var body: some View {
        VStack {

            Slider(
                value: Binding<Double>(
                    get: {
                        Double(range.lowerBound)
                    },
                    set: { newValue in
                        let proposedLower = Float(newValue)
                        let clampedLower = min(proposedLower, range.upperBound)
                        range = clampedLower...range.upperBound
                    }
                ),
                in: Double(bounds.lowerBound)...Double(bounds.upperBound)
            )

            Slider(
                value: Binding<Double>(
                    get: {
                        Double(range.upperBound)
                    },
                    set: { newValue in
                        let proposedUpper = Float(newValue)
                        let clampedUpper = max(proposedUpper, range.lowerBound)
                        range = range.lowerBound...clampedUpper
                    }
                ),
                in: Double(bounds.lowerBound)...Double(bounds.upperBound)
            )
        }
    }
}
