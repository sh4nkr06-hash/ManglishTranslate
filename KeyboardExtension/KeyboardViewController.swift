import UIKit

private let appGroupID = "group.com.example.manglishtranslate"
private let endpointKey = "translationEndpoint"

final class KeyboardViewController: UIInputViewController {
    private var typedBuffer = ""
    private var isTranslating = false
    private var shiftEnabled = true
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.13, green: 0.14, blue: 0.16, alpha: 1)
                : UIColor(red: 0.82, green: 0.84, blue: 0.87, alpha: 1)
        }
        buildKeyboard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        preferredContentSize = CGSize(width: 0, height: 270)
    }

    private func buildKeyboard() {
        let root = UIStackView()
        root.axis = .vertical
        root.spacing = 8
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)
        NSLayoutConstraint.activate([
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8)
        ])

        let top = UIStackView()
        top.axis = .horizontal
        top.spacing = 6
        statusLabel.text = "Manglish → English"
        statusLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        statusLabel.textColor = .secondaryLabel
        top.addArrangedSubview(statusLabel)
        let translate = makeKey("Translate", action: #selector(translateBuffer), special: true)
        translate.widthAnchor.constraint(greaterThanOrEqualToConstant: 82).isActive = true
        top.addArrangedSubview(translate)
        root.addArrangedSubview(top)

        addRow(["q","w","e","r","t","y","u","i","o","p"], to: root)
        addRow(["a","s","d","f","g","h","j","k","l"], to: root)

        let third = UIStackView()
        third.axis = .horizontal
        third.spacing = 4
        third.addArrangedSubview(makeKey("⇧", action: #selector(toggleShift), special: true))
        for letter in ["z","x","c","v","b","n","m"] {
            third.addArrangedSubview(makeKey(letter, action: #selector(insertKey(_:))))
        }
        third.addArrangedSubview(makeKey("⌫", action: #selector(backspace), special: true))
        root.addArrangedSubview(third)

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 4
        bottom.addArrangedSubview(makeKey("123", action: #selector(noop), special: true))
        bottom.addArrangedSubview(makeKey(",", action: #selector(insertKey(_:))))
        bottom.addArrangedSubview(makeKey("space", action: #selector(insertSpace), special: false))
        bottom.addArrangedSubview(makeKey(".", action: #selector(insertPunctuation(_:))))
        bottom.addArrangedSubview(makeKey("↵", action: #selector(insertReturn), special: true))
        root.addArrangedSubview(bottom)
    }

    private func addRow(_ keys: [String], to stack: UIStackView) {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 4
        keys.forEach { row.addArrangedSubview(makeKey($0, action: #selector(insertKey(_:)))) }
        stack.addArrangedSubview(row)
    }

    private func makeKey(_ title: String, action: Selector, special: Bool = false) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: title == "space" ? 14 : 18,
                                              weight: special ? .medium : .regular)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = special
            ? UIColor.secondarySystemBackground
            : UIColor { $0.userInterfaceStyle == .dark ? .darkGray : .white }
        button.layer.cornerRadius = 5
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.08
        button.layer.shadowRadius = 1
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.addTarget(self, action: action, for: .touchUpInside)
        button.heightAnchor.constraint(equalToConstant: 42).isActive = true
        if title == "space" { button.setContentHuggingPriority(.defaultLow, for: .horizontal) }
        return button
    }

    @objc private func insertKey(_ sender: UIButton) {
        guard let raw = sender.title(for: .normal) else { return }
        let value = shiftEnabled ? raw.uppercased() : raw
        textDocumentProxy.insertText(value)
        typedBuffer += value
        shiftEnabled = false
        updateShiftKeyAppearance()
    }

    @objc private func insertSpace() {
        textDocumentProxy.insertText(" ")
        typedBuffer += " "
    }

    @objc private func insertPunctuation(_ sender: UIButton) {
        guard let punctuation = sender.title(for: .normal) else { return }
        textDocumentProxy.insertText(punctuation)
        typedBuffer += punctuation
        if [".", "?", "!"].contains(punctuation) {
            translateBuffer()
        }
    }

    @objc private func insertReturn() {
        textDocumentProxy.insertText("\n")
        typedBuffer = ""
    }

    @objc private func backspace() {
        textDocumentProxy.deleteBackward()
        if !typedBuffer.isEmpty { typedBuffer.removeLast() }
    }

    @objc private func toggleShift() {
        shiftEnabled.toggle()
        updateShiftKeyAppearance()
    }

    private func updateShiftKeyAppearance() {
        // Shift state is applied to subsequently typed letters.
    }

    @objc private func noop() { }

    @objc private func translateBuffer() {
        let source = typedBuffer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !source.isEmpty, !isTranslating else { return }
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let base = defaults.string(forKey: endpointKey),
              let url = URL(string: base.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/translate") else {
            statusLabel.text = "Set server URL in app"
            return
        }

        isTranslating = true
        statusLabel.text = "Translating…"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 12
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["text": source])

        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isTranslating = false
                guard error == nil, let data,
                      let payload = try? JSONSerialization.jsonObject(with: data) as? [String: String],
                      let translated = payload["translation"], !translated.isEmpty else {
                    self.statusLabel.text = "Translation failed — tap Translate"
                    return
                }

                // Replace only the text entered in this keyboard's tracked buffer.
                for _ in source { self.textDocumentProxy.deleteBackward() }
                self.textDocumentProxy.insertText(translated)
                self.typedBuffer = translated
                self.statusLabel.text = "English inserted"
            }
        }.resume()
    }
}
