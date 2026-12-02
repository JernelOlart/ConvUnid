import Cocoa

final class AboutWindowController: NSWindowController {

    private var onShowHelp: (() -> Void)?

    init(onShowHelp: @escaping () -> Void) {
        self.onShowHelp = onShowHelp
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 420),
                              styleMask: [.titled, .closable],
                              backing: .buffered,
                              defer: false)
        window.title = "Acerca de ConvUnid"
        window.isReleasedWhenClosed = false
        window.center()
        super.init(window: window)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) no implementado")
    }

    private func setupUI() {
        guard let content = window?.contentView else { return }

        let logo = NSImageView(frame: NSRect(x: 28, y: 282, width: 180, height: 122))
        logo.image = Branding.companyLogo() ?? NSApp.applicationIconImage
        logo.imageScaling = .scaleProportionallyUpOrDown
        logo.tag = 101
        content.addSubview(logo)

        let title = NSTextField(labelWithString: "ConvUnid")
        title.frame = NSRect(x: 232, y: 372, width: 340, height: 28)
        title.font = .boldSystemFont(ofSize: 22)
        content.addSubview(title)

        let version = NSTextField(labelWithString: "Versión 2.0 para macOS")
        version.frame = NSRect(x: 232, y: 346, width: 340, height: 20)
        version.font = .systemFont(ofSize: 13)
        content.addSubview(version)

        let description = NSTextField(labelWithString:
            "Conversión de unidades para ingeniería y ciencias.")
        description.frame = NSRect(x: 232, y: 320, width: 340, height: 20)
        description.font = .systemFont(ofSize: 13)
        content.addSubview(description)

        let separator = NSBox(frame: NSRect(x: 28, y: 264, width: 544, height: 1))
        separator.boxType = .separator
        content.addSubview(separator)

        let copyright = NSTextField(labelWithString:
            "© 1995–1998 Carlos Castillo. Todos los derechos reservados.")
        copyright.frame = NSRect(x: 28, y: 234, width: 544, height: 18)
        copyright.font = .systemFont(ofSize: 11)
        copyright.textColor = .secondaryLabelColor
        content.addSubview(copyright)

        let developer = NSTextField(labelWithString:
            "Adaptación para macOS: Elian Olart · Núcleo Sepec")
        developer.frame = NSRect(x: 28, y: 204, width: 310, height: 20)
        developer.font = .systemFont(ofSize: 12)
        content.addSubview(developer)

        let gitHub = NSButton(title: Branding.gitHubLabel,
                              target: self,
                              action: #selector(openGitHub))
        gitHub.frame = NSRect(x: 336, y: 200, width: 170, height: 24)
        gitHub.isBordered = false
        gitHub.font = .systemFont(ofSize: 12)
        gitHub.contentTintColor = .linkColor
        gitHub.attributedTitle = NSAttributedString(
            string: Branding.gitHubLabel,
            attributes: [
                .font: NSFont.systemFont(ofSize: 12),
                .foregroundColor: NSColor.linkColor,
                .underlineStyle: NSUnderlineStyle.single.rawValue,
            ])
        gitHub.toolTip = Branding.gitHubURL.absoluteString
        gitHub.tag = 102
        content.addSubview(gitHub)

        let note = NSTextField(wrappingLabelWithString:
            "Reimplementación nativa para macOS basada en ConvUnid 2.0 para Windows. "
            + "Se conservan las magnitudes, unidades y factores de la versión original.")
        note.frame = NSRect(x: 28, y: 120, width: 544, height: 42)
        note.font = .systemFont(ofSize: 11)
        note.textColor = .secondaryLabelColor
        content.addSubview(note)

        let helpButton = NSButton(title: "Descripción", target: self,
                                  action: #selector(showHelp))
        helpButton.frame = NSRect(x: 360, y: 24, width: 110, height: 30)
        helpButton.bezelStyle = .rounded
        content.addSubview(helpButton)

        let closeButton = NSButton(title: "Cerrar", target: self,
                                   action: #selector(closeWindow))
        closeButton.frame = NSRect(x: 478, y: 24, width: 94, height: 30)
        closeButton.bezelStyle = .rounded
        closeButton.keyEquivalent = "\r"
        content.addSubview(closeButton)
    }

    @objc private func openGitHub() {
        NSWorkspace.shared.open(Branding.gitHubURL)
    }

    @objc private func showHelp() {
        onShowHelp?()
    }

    @objc private func closeWindow() {
        window?.close()
    }
}

final class HelpWindowController: NSWindowController {

    init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 520),
                              styleMask: [.titled, .closable, .resizable],
                              backing: .buffered,
                              defer: false)
        window.title = "Descripción de ConvUnid"
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 480, height: 340)
        window.center()
        super.init(window: window)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) no implementado")
    }

    private func setupUI() {
        guard let content = window?.contentView else { return }

        let scroll = NSTextView.scrollableTextView()
        scroll.frame = NSRect(x: 16, y: 64, width: 568, height: 440)
        scroll.autoresizingMask = [.width, .height]
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .bezelBorder
        content.addSubview(scroll)

        if let textView = scroll.documentView as? NSTextView {
            textView.isEditable = false
            textView.isSelectable = true
            textView.textContainerInset = NSSize(width: 12, height: 12)
            textView.textStorage?.setAttributedString(helpText())
        }

        let closeButton = NSButton(title: "Cerrar", target: self,
                                   action: #selector(closeWindow))
        closeButton.frame = NSRect(x: 500, y: 16, width: 84, height: 30)
        closeButton.autoresizingMask = [.minXMargin, .maxYMargin]
        closeButton.bezelStyle = .rounded
        closeButton.keyEquivalent = "\r"
        content.addSubview(closeButton)
    }

    private func helpText() -> NSAttributedString {
        let result = NSMutableAttributedString()
        let bodyFont = NSFont.systemFont(ofSize: 13)
        let headingFont = NSFont.boldSystemFont(ofSize: 14)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 3
        paragraph.paragraphSpacing = 10

        let blocks = ConvData.helpText.components(separatedBy: "\n\n")
        for (index, block) in blocks.enumerated() {
            let isHeading = (block == "Detalles de uso")
            let attributes: [NSAttributedString.Key: Any] = [
                .font: isHeading ? headingFont : bodyFont,
                .paragraphStyle: paragraph,
            ]
            result.append(NSAttributedString(string: block, attributes: attributes))
            if index < blocks.count - 1 {
                result.append(NSAttributedString(string: "\n\n", attributes: attributes))
            }
        }
        return result
    }

    @objc private func closeWindow() {
        window?.close()
    }
}
