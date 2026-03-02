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
// 【State と Logic の分離】
//   - State: 純粋なデータ（表示用プロパティ）+ Capabilityのシグネチャ（クロージャ型）
//   - Logic: Capabilityの具体的な実装（Stateへのクロージャ配線）
//   - Viewは State だけを知っていればよく、Logic の存在を意識しない
//   - テスト時は Logic を差し替えるか、State のクロージャを直接モックできる
//
// 参考: https://medium.com/@redhotbits/tca-architecture-a-glorified-antipattern-5ad356ea39c8
// =============================================================================

// MARK: - State（純粋なデータ + Capabilityのインターフェース）

/// Viewが参照する状態とCapability（クロージャ）を保持する。
/// ロジックの実装は含まず、何ができるか（シグネチャ）だけを定義する。
@MainActor
@Observable
final class CustomViewState {
    // 表示用データ
    var count = 0
    var isLoading = false
    var posts: [JsonPlaceholder.Post] = []
    var errorMessage: String?

    // Capabilities（振る舞いのインターフェース）
    // デフォルトは空実装。Logic層が具体的な振る舞いを注入する。
    var incrementCount: () -> Void = {}
    var fetchPosts: () -> Void = {}
}
