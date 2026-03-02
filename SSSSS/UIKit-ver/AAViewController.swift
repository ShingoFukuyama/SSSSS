import UIKit

final class AAViewController: UIViewController {
    private let viewState = CustomViewState()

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

        CustomViewLogic.bind(to: viewState)
        view.addSubview(countLabel)
        countLabel.center = CGPoint(x: view.center.x, y: 100)

        observeState()
    }

    private func observeState() {
        withObservationTracking {
            _ = viewState.count
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.countLabel.text = "Count: \(self.viewState.count)"
                self.observeState()
            }
        }
    }

    @objc private func didTapCountLabel() {
        viewState.incrementCount()
    }
}
