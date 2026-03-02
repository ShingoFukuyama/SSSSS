import SwiftUI

// MARK: - Logic（ステートレスな振る舞い定義）

/// Stateを@Bindingで受け取り、振る舞いをクロージャとして公開するステートレスなLogic層。
/// インスタンスは使い捨て（computed propertyで都度生成）。
/// Viewは logic.increment() のようにクロージャを直接呼び出す。
struct CustomViewLogic {
    @Binding var state: CustomViewState

    var incrementCount: () -> Void {
        { state.count += 1 }
    }

    var fetchPosts: () -> Void {
        {
            state.isLoading = true
            Task { @MainActor in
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
