import SwiftUI

struct HistoryView: View {

    @ObservedObject var viewModel: AppViewModel

    var body: some View {

        VStack {


            HStack(spacing: 8) {

                Button("Word") {
                    viewModel.sortByWord()
                }

                Button("Score") {
                    viewModel.sortByScore()
                }

                Button("Moves") {
                    viewModel.sortByMoves()
                }

                Button("Time") {
                    viewModel.sortByTime()
                }
            }

            .padding()


            List(viewModel.gameHistory) { record in

                NavigationLink(

                    destination:
                        DetailView(
                            word: record.word,
                            viewModel: viewModel
                        )
                ) {

                    HStack {

                        Text(
                            "\(record.word) | " +
                            "Score: \(record.score) | " +
                            "Moves: \(record.moves) | " +
                            "Time: \(record.seconds)s"
                        )

                        Spacer()
                    }

                    .padding(4)

                    .background(
                        record.score > 0
                        ? Color.green.opacity(0.15)
                        : Color.red.opacity(0.15)
                    )

                    .border(Color.black)
                }
            }
        }

        .navigationTitle("History")
    }
}
