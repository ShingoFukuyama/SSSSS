import SwiftUI

/// Capability Patternを使ったView。
/// stateが持つクロージャ（Capability）を直接呼び出して操作する。
/// 従来の store.send(.someAction) のようなenum経由のディスパッチは不要。
struct CustomView: View {
    var state: CustomViewState

    var body: some View {
        ZStack {
            VStack {
                Divider()

                Text("Count: \(state.count)")
                buttonView(title: "Increment!") {
                    state.incrementCount()
                }

                Divider()

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(state.posts) { post in
                            postView(id: post.id, title: post.title)
                                .frame(maxWidth: 350, alignment: .leading)
                                .padding(8)
                        }
                    }
                }
                .frame(maxHeight: 300)
                .border(Color.black, width: 2)
                buttonView(title: "Fetch Post!") {
                    state.fetchPosts()
                }

                Divider()

                if let errorMessage = state.errorMessage {
                    Text("Error: \(errorMessage)")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if state.isLoading {
                ZStack(alignment: .center) {
                    ProgressView()
                        .controlSize(.large)
                        .foregroundStyle(Color.white)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func postView(id: Int, title: String) -> some View {
        HStack(alignment: .top) {
            Text("\(id):")
            Text("\(title)")
        }
    }

    private func buttonView(title: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(title)
                .foregroundStyle(Color.white)
                .padding(8)
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .foregroundStyle(Color.green)
        )
    }
}
