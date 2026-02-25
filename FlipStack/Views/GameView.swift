import SwiftUI
import SpriteKit

struct GameView: View {
    @StateObject private var engine = GameEngine(
        puzzle: Puzzle(colorCount: 3, tilesPerColor: 2, optimalMoves: 3)
    )

    var body: some View {
        VStack {
            HStack {
                Label("\(engine.moveCount)", systemImage: "arrow.triangle.swap")
                    .font(.title2.monospacedDigit())

                Spacer()

                if engine.isSolved {
                    Label("\(engine.stars) stars", systemImage: "star.fill")
                        .foregroundStyle(.yellow)
                }

                if engine.canUndo {
                    Button {
                        engine.undo()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                }
            }
            .padding(.horizontal)

            SpriteView(scene: makeScene())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(edges: .bottom)
        }
        .navigationTitle("Puzzle")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func makeScene() -> GameScene {
        let scene = GameScene(size: CGSize(width: 400, height: 600))
        scene.scaleMode = .aspectFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        scene.tiles = engine.stack.tiles
        return scene
    }
}

#Preview {
    NavigationStack {
        GameView()
    }
}
