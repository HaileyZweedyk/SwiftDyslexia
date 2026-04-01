import SwiftUI

struct WordView: View {

    @ObservedObject var viewModel: AppViewModel

    @State private var dragOffset = CGSize.zero

    @State private var startLocation = CGPoint.zero

    @State private var blankIndex: Int?

    var body: some View {

        GeometryReader { geo in

            let size =
                geo.size.width * 0.8 /
                CGFloat(viewModel.letters.count)

            VStack {

                HStack {

                    Button("New Word") {

                        viewModel.selectNewWord()
                    }

                    NavigationLink(

                        "History",

                        destination:

                            HistoryView(
                                viewModel: viewModel
                            )
                    )

                    NavigationLink(

                        "Settings",

                        destination:

                            SettingsView(
                                viewModel: viewModel
                            )
                    )
                }

                HStack {

                    Text("Moves \(viewModel.moveCount)")

                    Text("Score \(viewModel.totalScore)")

                    Text("Time \(viewModel.elapsedTime)")
                }

                Spacer()

                ZStack {

                    if let removed =
                        viewModel.removedLetter {

                        BigLetterView(

                            letter: removed,

                            size: size,

                            color: viewModel.letterColor
                        )

                        .offset(dragOffset)
                    }

                    HStack {

                        ForEach(

                            Array(
                                viewModel.letters.enumerated()
                            ),

                            id: \.offset
                        ) { _, letter in

                            BigLetterView(

                                letter: letter,

                                size: size,

                                color: viewModel.letterColor
                            )
                        }
                    }

                    .gesture(

                        DragGesture()

                            .onChanged { value in

                                if blankIndex == nil {

                                    startLocation = value.startLocation

                                    blankIndex = getIndex(

                                        x: value.startLocation.x,

                                        width: geo.size.width
                                    )

                                    viewModel.removeLetterAt(pos: blankIndex!)
                                }

                                // FIX OFFSET
                                dragOffset = CGSize(

                                    width:
                                        value.location.x
                                        - geo.size.width / 2,

                                    height:
                                        value.location.y
                                        - geo.size.height / 2
                                )

                                let newIndex =
                                    getIndex(

                                        x: value.location.x,

                                        width: geo.size.width
                                    )

                                if let blankIndex,
                                   newIndex != blankIndex {

                                    viewModel.swapLetters(

                                        a: newIndex,

                                        b: blankIndex
                                    )

                                    self.blankIndex = newIndex
                                }
                            }

                            .onEnded { _ in

                                viewModel.unremoveLetter()

                                dragOffset = .zero

                                blankIndex = nil
                            }
                    )
                }

                Spacer()
            }
        }
    }

    func getIndex(
        x: CGFloat,
        width: CGFloat
    ) -> Int {

        let pct =
            min(max(x/width, 0), 1)

        return min(

            Int(
                pct *
                CGFloat(viewModel.letters.count)
            ),

            viewModel.letters.count - 1
        )
    }
}

struct BigLetterView: View {

    let letter: AppViewModel.Letter?
    let size: CGFloat
    let color: Color

    var body: some View {

        ZStack {

            RoundedRectangle(cornerRadius: 4)

                .fill(letter == nil ? Color.white : color)

                .frame(width: size, height: size)

                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.black)
                )

            // CENTER LETTER
            Text(letter == nil ? "" : String(letter!.character))

                .font(.system(size: size * 0.6))

                .foregroundColor(.white)

                .frame(width: size, height: size)

                .multilineTextAlignment(.center)


        }

        // POINT VALUE IN CORNER
        .overlay(alignment: .topTrailing) {

            if let letter {

                Text("\(letter.point)")

                    .font(.system(size: size * 0.22))

                    .foregroundColor(.white)

                    .padding(4)
            }
        }
    }
}
