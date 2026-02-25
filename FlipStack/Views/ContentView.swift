import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Text("FlipStack")
                    .font(.system(size: 48, weight: .bold, design: .rounded))

                Text("Split. Flip. Sort.")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                NavigationLink("Play") {
                    GameView()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
