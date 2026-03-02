import Foundation

// MARK: - State（純粋なデータのみ）

/// Viewが参照する状態を保持する純粋なデータ型。
/// 振る舞い（behavior）は一切含まない。
/// Data-Oriented Programmingの原則に従い、データとロジックを完全に分離する。
struct CustomViewState {
    var count = 0
    var isLoading = false
    var posts: [JsonPlaceholder.Post] = []
    var errorMessage: String?
}
