import Observation
import UIKit

/// UIKit版のデモ。
/// UIKitでは@State/@Bindingが使えないため、@Observableクラスで状態をホストし、
/// Logic層は同じパターンでBindingを受け取る。
@MainActor
@Observable
final class AAViewState {
    var state = CustomViewState()
}

@MainActor
struct AAViewLogic {
    let viewState: AAViewState

    var incrementCount: () -> Void {
        { viewState.state.count += 1 }
    }
}

final class AAViewController: UIViewController {
    private let viewState = AAViewState()

    private lazy var logic: AAViewLogic = {
        AAViewLogic(viewState: viewState)
    }()

    private lazy var countLabel: UILabel = {
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: 300, height: 60))
        label.text = "Count: 0"
        label.textColor = .white
        label.isUserInteractionEnabled = true
        label.textAlignment = .center
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapCountLabel))
        label.addGestureRecognizer(tap)
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .orange

        view.addSubview(countLabel)
        countLabel.center = CGPoint(x: view.center.x, y: 100)

        observeState()
    }

    private func observeState() {
        withObservationTracking {
            _ = viewState.state.count
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.countLabel.text = "Count: \(self.viewState.state.count)"
                self.observeState()
            }
        }
    }

    @objc private func didTapCountLabel() {
        logic.incrementCount()
    }
}
