import SwiftUI

struct DyslexiaiOSRoot: App {

    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {

        WindowGroup {

            NavigationStack {

                WordView(
                    viewModel: viewModel
                )
            }
        }
    }
}

