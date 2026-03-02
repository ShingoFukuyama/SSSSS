import Foundation

// MARK: - Logic（Capabilityの具体的な実装）

/// StateにCapability（振る舞い）を配線するLogic層。
/// Stateの「何ができるか」に対して「どうやるか」を定義する。
/// Viewはこの層の存在を知らない。
@MainActor
enum CustomViewLogic {
    static func bind(to state: CustomViewState) {
        state.incrementCount = { [weak state] in
            guard let state else { return }
            state.count += 1
        }
        state.fetchPosts = { [weak state] in
            guard let state else { return }
            state.isLoading = true
            Task { @MainActor [weak state] in
                guard let state else { return }
                try? await Task.sleep(for: .seconds(1))
                let result = await JsonPlaceholder.fetchPosts()
                switch result {
                case let .success(posts):
                    state.posts = posts
                case let .failure(error):
                    state.errorMessage = error.errorDescription
                }
                state.isLoading = false
            }
        }
    }
}
