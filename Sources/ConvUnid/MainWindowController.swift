import Cocoa

final class MainWindowController: NSWindowController, NSTextFieldDelegate {

    private enum Key {
        static let magnitude = "magnitudeIndex"
        static let decimals = "decimals"
        static let scientific = "scientific"
        static let alwaysOnTop = "alwaysOnTop"
        static let frame = "ConvUnidMainWindow"
    }

    // La ventana original medía 367 x 256 px. Se escala un poco para que
    // resulte cómoda en pantallas Retina, conservando la distribución.
    private let scale: CGFloat = 1.35
    private let designHeight: CGFloat = 280
    private let contentWidth: CGFloat = 740
    private var contentHeight: CGFloat { designHeight * scale }

    private var popup: NSPopUpButton!
    private var fields: [NSTextField] = []
    private var unitLabels: [NSTextField] = []
    private var decimalsField: NSTextField!
    private var stepper: NSStepper!
    private var scientificCheck: NSButton!
    private var clearButton: NSButton!
    private var gitHubButton: NSButton!

    private var magnitudeIndex = 0
    private var lastSourceIndex = 0
    private var updating = false

    private(set) var alwaysOnTop = true

    private var constantsWC: ConstantsWindowController?
    private var aboutWC: AboutWindowController?
    private var helpWC: HelpWindowController?

    init(loadUserSettings: Bool = true) {
        let content = NSRect(x: 0, y: 0, width: contentWidth, height: designHeight * scale)
        let window = NSWindow(contentRect: content,
                              styleMask: [.titled, .closable, .miniaturizable],
                              backing: .buffered,
                              defer: false)
        window.title = "ConvUnid"
        window.isReleasedWhenClosed = false
        window.minSize = content.size
        super.init(window: window)
        setupUI()
        if loadUserSettings {
            loadSettings()
        } else {
            applyDefaultSettings()
        }
        applyMagnitude()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) no implementado")
    }

    // MARK: - Construcción de la interfaz

    private func rect(_ x: CGFloat, _ top: CGFloat,
                      _ width: CGFloat, _ height: CGFloat) -> NSRect {
        NSRect(x: x * scale,
               y: contentHeight - (top + height) * scale,
               width: width * scale,
               height: height * scale)
    }

    private func setupUI() {
        guard let content = window?.contentView else { return }

        popup = NSPopUpButton(frame: rect(16, 22, 143, 21), pullsDown: false)
        popup.addItems(withTitles: ConvData.magnitudes.map { $0.name })
        popup.font = .systemFont(ofSize: 12.5)
        popup.target = self
        popup.action = #selector(magnitudeChanged)
        content.addSubview(popup)

        let tops: [CGFloat] = [22, 46, 70, 94, 118, 142, 166, 190, 212]
        for i in 0..<9 {
            let field = NSTextField(frame: rect(184, tops[i], 105, 21))
            field.font = .systemFont(ofSize: 12.5)
            field.tag = i
            field.delegate = self
            field.isBezeled = true
            field.bezelStyle = .squareBezel
            field.drawsBackground = true
            field.cell?.wraps = false
            field.cell?.isScrollable = true
            content.addSubview(field)
            fields.append(field)

            let label = NSTextField(labelWithString: "")
            label.frame = rect(296, tops[i] + 4, 145, 16)
            label.font = .systemFont(ofSize: 12.5)
            label.textColor = .labelColor
            label.lineBreakMode = .byTruncatingTail
            content.addSubview(label)
            unitLabels.append(label)
        }

        let decimalLabel = NSTextField(wrappingLabelWithString: "Número de Decimales:")
        decimalLabel.frame = rect(30, 62, 55, 26)
        decimalLabel.font = .systemFont(ofSize: 12.5)
        decimalLabel.alignment = .left
        content.addSubview(decimalLabel)

        decimalsField = NSTextField(frame: rect(92, 64, 26, 22))
        decimalsField.font = .systemFont(ofSize: 12.5)
        decimalsField.alignment = .center
        decimalsField.isEditable = false
        decimalsField.isSelectable = false
        decimalsField.isBezeled = true
        decimalsField.bezelStyle = .squareBezel
        content.addSubview(decimalsField)

        stepper = NSStepper(frame: rect(118, 64, 19, 22))
        stepper.minValue = 0
        stepper.maxValue = 10
        stepper.increment = 1
        stepper.valueWraps = false
        stepper.target = self
        stepper.action = #selector(decimalsChanged)
        content.addSubview(stepper)

        scientificCheck = NSButton(checkboxWithTitle: "Usar notación científica",
                                   target: self,
                                   action: #selector(scientificChanged))
        scientificCheck.frame = rect(16, 102, 160, 20)
        scientificCheck.font = .systemFont(ofSize: 12)
        content.addSubview(scientificCheck)

        clearButton = makeButton("Borrar", rect(48, 136, 73, 22),
                                 #selector(clearPressed))
        clearButton.isEnabled = false
        _ = makeButton("Constantes", rect(48, 160, 73, 22),
                       #selector(showConstants))
        _ = makeButton("Acerca de...", rect(48, 184, 73, 22),
                       #selector(showAbout))
        _ = makeButton("Salir", rect(48, 208, 73, 22),
                       #selector(quitApp))

        let logo = NSImageView(frame: rect(442, 98, 100, 68))
        logo.image = Branding.companyLogo()
        logo.imageScaling = .scaleProportionallyUpOrDown
        logo.toolTip = "Núcleo Sepec"
        content.addSubview(logo)

        gitHubButton = NSButton(title: "",
                                target: self,
                                action: #selector(openGitHub))
        gitHubButton.frame = rect(258, 236, 32, 28)
        gitHubButton.bezelStyle = .rounded
        gitHubButton.image = Branding.gitHubIcon()
            ?? NSImage(systemSymbolName: "chevron.left.forwardslash.chevron.right",
                       accessibilityDescription: "GitHub")
        gitHubButton.imagePosition = .imageOnly
        gitHubButton.imageScaling = .scaleProportionallyUpOrDown
        gitHubButton.setAccessibilityLabel("Abrir GitHub de Jernel Olart")
        gitHubButton.toolTip = Branding.gitHubURL.absoluteString
        content.addSubview(gitHubButton)
    }

    @discardableResult
    private func makeButton(_ title: String, _ frame: NSRect,
                            _ action: Selector) -> NSButton {
        let button = NSButton(title: title, target: self, action: action)
        button.frame = frame
        button.font = .systemFont(ofSize: 12)
        button.bezelStyle = .rounded
        window?.contentView?.addSubview(button)
        return button
    }

    // MARK: - Ajustes persistentes

    private func loadSettings() {
        let defaults = UserDefaults.standard
        let savedMagnitude = defaults.integer(forKey: Key.magnitude)
        magnitudeIndex = min(max(savedMagnitude, 0), ConvData.magnitudes.count - 1)
        popup.selectItem(at: magnitudeIndex)

        let savedDecimals = min(max(defaults.integer(forKey: Key.decimals), 0), 10)
        stepper.integerValue = savedDecimals
        decimalsField.intValue = Int32(savedDecimals)

        scientificCheck.state = defaults.bool(forKey: Key.scientific) ? .on : .off
        alwaysOnTop = defaults.bool(forKey: Key.alwaysOnTop)
        window?.level = alwaysOnTop ? .floating : .normal

        if !window!.setFrameUsingName(Key.frame) {
            window?.center()
        }
        window?.setContentSize(NSSize(width: contentWidth, height: contentHeight))
        clampWindowToScreen()
        window?.setFrameAutosaveName(Key.frame)
    }

    /// Ajustes deterministas para las pruebas de interfaz (no tocan UserDefaults).
    private func applyDefaultSettings() {
        magnitudeIndex = 0
        popup.selectItem(at: 0)
        stepper.integerValue = 2
        decimalsField.intValue = 2
        scientificCheck.state = .off
        alwaysOnTop = true
        window?.level = .floating
        window?.center()
    }

    private func clampWindowToScreen() {
        guard let window, let screen = window.screen ?? NSScreen.main else { return }
        let visible = screen.visibleFrame
        var frame = window.frame
        frame.origin.x = min(max(frame.origin.x, visible.minX),
                             max(visible.minX, visible.maxX - frame.width))
        frame.origin.y = min(max(frame.origin.y, visible.minY),
                             max(visible.minY, visible.maxY - frame.height))
        window.setFrame(frame, display: false)
    }

    // MARK: - Magnitud y unidades

    @objc private func magnitudeChanged() {
        UserDefaults.standard.set(popup.indexOfSelectedItem, forKey: Key.magnitude)
        applyMagnitude()
    }

    private func applyMagnitude() {
        magnitudeIndex = min(max(popup.indexOfSelectedItem, 0),
                             ConvData.magnitudes.count - 1)
        let magnitude = ConvData.magnitudes[magnitudeIndex]
        let units = magnitude.units.map { $0.trimmingCharacters(in: .whitespaces) }

        for i in 0..<9 {
            let visible = i < units.count
            fields[i].isHidden = !visible
            unitLabels[i].isHidden = !visible
            unitLabels[i].stringValue = visible ? units[i] : ""
            if !visible { fields[i].stringValue = "" }
        }

        clearAll()
        if let first = fields.first(where: { !$0.isHidden }) {
            window?.makeFirstResponder(first)
        }
    }

    // MARK: - Conversión

    func controlTextDidChange(_ notification: Notification) {
        guard !updating, let field = notification.object as? NSTextField else { return }
        lastSourceIndex = field.tag
        recalculate(from: field.tag)
    }

    private func recalculate(from index: Int) {
        let magnitude = ConvData.magnitudes[magnitudeIndex]
        guard magnitude.units.indices.contains(index), fields.indices.contains(index) else {
            return
        }

        let source = fields[index]
        let trimmed = source.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            updating = true
            for j in magnitude.units.indices where j != index {
                fields[j].stringValue = ""
            }
            updating = false
            clearButton.isEnabled = false
            return
        }

        clearButton.isEnabled = true
        guard let value = NumberText.parse(trimmed) else { return }

        let decimals = stepper.integerValue
        let scientific = scientificCheck.state == .on

        updating = true
        for j in magnitude.units.indices where j != index {
            if let result = Converter.convert(value, magnitude: magnitude,
                                              from: index, to: j) {
                fields[j].stringValue = NumberText.format(result,
                                                          decimals: decimals,
                                                          scientific: scientific)
            } else {
                fields[j].stringValue = ""
            }
        }
        updating = false
        clearButton.isEnabled = true
    }

    @objc private func decimalsChanged() {
        let decimals = min(max(stepper.integerValue, 0), 10)
        stepper.integerValue = decimals
        decimalsField.intValue = Int32(decimals)
        UserDefaults.standard.set(decimals, forKey: Key.decimals)
        recalculate(from: lastSourceIndex)
    }

    @objc private func scientificChanged() {
        UserDefaults.standard.set(scientificCheck.state == .on, forKey: Key.scientific)
        recalculate(from: lastSourceIndex)
    }

    @objc private func clearPressed() {
        clearAll()
        if let first = fields.first(where: { !$0.isHidden }) {
            window?.makeFirstResponder(first)
        }
    }

    private func clearAll() {
        updating = true
        for field in fields { field.stringValue = "" }
        updating = false
        clearButton?.isEnabled = false
        lastSourceIndex = 0
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    @objc private func openGitHub() {
        NSWorkspace.shared.open(Branding.gitHubURL)
    }

    // MARK: - Ventanas auxiliares

    @objc func showConstants() {
        if constantsWC == nil { constantsWC = ConstantsWindowController() }
        constantsWC?.window?.level = window?.level ?? .normal
        constantsWC?.showWindow(nil)
        constantsWC?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func showAbout() {
        if aboutWC == nil {
            aboutWC = AboutWindowController { [weak self] in self?.showHelp() }
        }
        aboutWC?.window?.level = window?.level ?? .normal
        aboutWC?.showWindow(nil)
        aboutWC?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func showHelp() {
        if helpWC == nil { helpWC = HelpWindowController() }
        helpWC?.window?.level = window?.level ?? .normal
        helpWC?.showWindow(nil)
        helpWC?.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - Siempre visible

    @objc func toggleAlwaysOnTop(_ sender: Any?) {
        alwaysOnTop.toggle()
        if let item = sender as? NSMenuItem {
            item.state = alwaysOnTop ? .on : .off
        }
        window?.level = alwaysOnTop ? .floating : .normal
        UserDefaults.standard.set(alwaysOnTop, forKey: Key.alwaysOnTop)
    }

    // MARK: - Soporte para --uitest

    func testSelectMagnitude(_ index: Int) {
        guard ConvData.magnitudes.indices.contains(index) else { return }
        popup.selectItem(at: index)
        magnitudeIndex = index
        applyMagnitude()
    }

    func testInput(_ text: String, at index: Int) -> [String] {
        guard fields.indices.contains(index) else { return [] }
        fields[index].stringValue = text
        lastSourceIndex = index
        recalculate(from: index)
        return fields.map { $0.stringValue }
    }
}
