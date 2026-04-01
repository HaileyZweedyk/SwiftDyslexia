import SwiftUI

struct DetailView: View {

    let word: String

    @ObservedObject var viewModel: AppViewModel

    var body: some View {

        let record =
            viewModel.gameHistory.first {
                $0.word == word
            }

        VStack(alignment: .leading, spacing: 12) {

            Text("Word: \(record?.word ?? "")")

            Text("Score: \(record?.score ?? 0)")

            Text("Moves: \(record?.moves ?? 0)")

            Text("Time: \(record?.seconds ?? 0)s")

            Spacer()
        }

        .padding()

        .navigationTitle("Details")
    }
}
