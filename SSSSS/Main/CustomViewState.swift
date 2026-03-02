import Foundation
import Observation

// =============================================================================
// Capability Pattern（ケイパビリティパターン）について
// =============================================================================
//
// 【概要】
// Capability Patternは、TCA（The Composable Architecture）のような
// Action enum + Reducer パターンの代替として提案されたアーキテクチャです。
// 「振る舞い（behavior）をクロージャとしてデータのように扱う」ことが核心です。
//
// 【従来のパターン（TCA / Redux風）との違い】
//
//   従来: View → send(Action) → mutate() → Observable<Mutation> → reduce() → State
//     - Action enumで操作を定義し、Reducerで解釈・実行する（間接的な呼び出し）
//     - 新しいアクション追加のたびにenum, switch文, reducerを全て修正する必要がある
//
//   Capability Pattern: View → capability() → State（直接実行）
//     - 各操作をクロージャ（= Capability）として定義する
//     - enumによるディスパッチやReducerによる解釈が不要
//     - Viewはクロージャを直接呼び出すだけ
//
// 【メリット】
//   - enumのswitch文やReducerが不要になり、ボイラープレートが大幅に減る
//   - クロージャは差し替え可能なので、テスト時にモックを注入しやすい
//   - Swiftのクロージャ・関数を活用した、言語に自然なアプローチ
//   - SwiftUIの@Observableと相性が良い（Combine不要）
//
// 【このファイルの構造】
//   - 状態プロパティ: count, isLoading, posts, errorMessage（UIが参照するデータ）
//   - Capabilities: incrementCount, fetchPosts（振る舞いを表すクロージャ）
//   - init()内でCapabilityの実装を定義（差し替え可能な設計）
//
// 参考: https://medium.com/@redhotbits/tca-architecture-a-glorified-antipattern-5ad356ea39c8
// =============================================================================

@MainActor
@Observable
final class CustomViewState {
    // 状態プロパティ: Viewが参照する表示用データ
    var count = 0
    var isLoading = false
    var posts: [JsonPlaceholder.Post] = []
    var errorMessage: String?

    // MARK: - Capabilities（ケイパビリティ）
    // 振る舞いをクロージャとして公開する。
    // Viewはこれらを直接呼び出すだけでよく、Actionの種類を知る必要がない。
    // テスト時にはクロージャを差し替えることでモック化が容易になる。

    var incrementCount: () -> Void = {}
    var fetchPosts: () -> Void = {}

    init() {
        incrementCount = { [weak self] in
            guard let self else { return }
            self.count += 1
        }
        fetchPosts = { [weak self] in
            guard let self else { return }
            self.isLoading = true
            Task { @MainActor [weak self] in
                guard let self else { return }
                try? await Task.sleep(for: .seconds(1))
                let result = await JsonPlaceholder.fetchPosts()
                switch result {
                case let .success(posts):
                    self.posts = posts
                case let .failure(error):
                    self.errorMessage = error.errorDescription
                }
                self.isLoading = false
            }
        }
    }
}
