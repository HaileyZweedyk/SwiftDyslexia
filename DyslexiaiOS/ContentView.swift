//
//  ContentView.swift
//  DyslexiaiOS
//
//  Created by Hailey Zweedyk on 3/12/26.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = AppViewModel()

    var body: some View {

        NavigationStack {

            WordView(viewModel: viewModel)
        }
    }
}

#Preview {

    ContentView()
}
