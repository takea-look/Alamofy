import SwiftUI
import Macro

struct ContentView: View {
    @State private var text = ""
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world! \(text)")
        }
        .padding()
        .task {
            do {
                let api = #alamofyCreate(TklApi.self)
                let response = try await api.getPictures()
                text = "\(response)"
                print(response)
            } catch {
                print(error)
            }
        }
    }
}

#Preview {
    ContentView()
}

