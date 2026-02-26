import SwiftUI
import SpriteKit

struct GameView: View {
    @StateObject private var coordinator = GameCoordinator()

    var body: some View {
        VStack {
            HStack {
                Label("\(coordinator.engine.moveCount)", systemImage: "arrow.triangle.swap")
                    .font(.title2.monospacedDigit())

                Spacer()

                if coordinator.engine.isSolved {
                    Label("\(coordinator.engine.stars) stars", systemImage: "star.fill")
                        .foregroundStyle(.yellow)
                }

                if coordinator.engine.canUndo {
                    Button {
                        coordinator.undo()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                }
            }
            .padding(.horizontal)

            SpriteView(scene: coordinator.scene)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(edges: .bottom)
        }
        .navigationTitle("Puzzle")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        GameView()
    }
}
