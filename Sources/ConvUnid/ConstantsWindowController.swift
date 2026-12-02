import Cocoa

/// NSTableView que responde al comando estándar Copiar (⌘C).
final class CopyableTableView: NSTableView, NSMenuItemValidation {
    var copyHandler: (() -> Void)?

    @objc func copy(_ sender: Any?) {
        copyHandler?()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(CopyableTableView.copy(_:)) {
            return !selectedRowIndexes.isEmpty
        }
        return true
    }
}

final class ConstantsWindowController: NSWindowController,
                                      NSTableViewDataSource,
                                      NSTableViewDelegate {

    private let tableView = CopyableTableView()

    init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 580, height: 420),
                              styleMask: [.titled, .closable, .resizable],
                              backing: .buffered,
                              defer: false)
        window.title = "Constantes"
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: 480, height: 300)
        window.center()
        super.init(window: window)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) no implementado")
    }

    private func setupUI() {
        guard let content = window?.contentView else { return }

        let scroll = NSScrollView(frame: NSRect(x: 16, y: 62, width: 548, height: 342))
        scroll.autoresizingMask = [.width, .height]
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .bezelBorder
        content.addSubview(scroll)

        tableView.rowHeight = 20
        tableView.intercellSpacing = NSSize(width: 8, height: 2)
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.allowsMultipleSelection = true
        tableView.columnAutoresizingStyle = .lastColumnOnlyAutoresizingStyle
        tableView.dataSource = self
        tableView.delegate = self
        tableView.copyHandler = { [weak self] in self?.copySelection() }
        let tableWidth = scroll.contentSize.width > 0 ? scroll.contentSize.width : 548
        tableView.frame = NSRect(x: 0, y: 0,
                                 width: tableWidth,
                                 height: CGFloat(ConvData.constants.count) * tableView.rowHeight)
        tableView.autoresizingMask = [.width]

        let nameColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("name"))
        nameColumn.title = "Constante"
        nameColumn.width = 270
        nameColumn.minWidth = 160
        tableView.addTableColumn(nameColumn)

        let valueColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("value"))
        valueColumn.title = "Valor"
        valueColumn.width = 130
        valueColumn.minWidth = 80
        tableView.addTableColumn(valueColumn)

        let unitColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("unit"))
        unitColumn.title = "Unidad"
        unitColumn.width = 130
        unitColumn.minWidth = 60
        tableView.addTableColumn(unitColumn)

        tableView.headerView = NSTableHeaderView(frame: NSRect(x: 0, y: 0, width: 530, height: 24))
        scroll.documentView = tableView
        tableView.reloadData()

        let contextMenu = NSMenu()
        let copyItem = NSMenuItem(title: "Copiar",
                                  action: #selector(CopyableTableView.copy(_:)),
                                  keyEquivalent: "")
        copyItem.target = tableView
        contextMenu.addItem(copyItem)
        tableView.menu = contextMenu

        let copyButton = NSButton(title: "Copiar", target: self,
                                  action: #selector(copySelection))
        copyButton.frame = NSRect(x: 380, y: 16, width: 90, height: 30)
        copyButton.autoresizingMask = [.minXMargin, .maxYMargin]
        copyButton.bezelStyle = .rounded
        content.addSubview(copyButton)

        let okButton = NSButton(title: "OK", target: self,
                                action: #selector(closeWindow))
        okButton.frame = NSRect(x: 480, y: 16, width: 84, height: 30)
        okButton.autoresizingMask = [.minXMargin, .maxYMargin]
        okButton.bezelStyle = .rounded
        okButton.keyEquivalent = "\r"
        content.addSubview(okButton)
    }

    @objc private func closeWindow() {
        window?.close()
    }

    @objc private func copySelection() {
        let rows = tableView.selectedRowIndexes
        let indices = rows.isEmpty
            ? IndexSet(integersIn: 0..<ConvData.constants.count)
            : rows
        let text = indices.map { index -> String in
            let item = ConvData.constants[index]
            return [item.name, item.value, item.unit].joined(separator: "\t")
        }.joined(separator: "\n")

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    // MARK: - NSTableViewDataSource / Delegate

    func numberOfRows(in tableView: NSTableView) -> Int {
        ConvData.constants.count
    }

    func tableView(_ tableView: NSTableView,
                   viewFor tableColumn: NSTableColumn?,
                   row: Int) -> NSView? {
        guard let tableColumn, ConvData.constants.indices.contains(row) else {
            return nil
        }
        let identifier = tableColumn.identifier
        var label = tableView.makeView(withIdentifier: identifier,
                                       owner: self) as? NSTextField
        if label == nil {
            label = NSTextField(labelWithString: "")
            label?.identifier = identifier
            label?.font = .systemFont(ofSize: 12)
            label?.lineBreakMode = .byTruncatingTail
            label?.maximumNumberOfLines = 1
        }

        let item = ConvData.constants[row]
        switch identifier.rawValue {
        case "name": label?.stringValue = item.name
        case "value": label?.stringValue = item.value
        case "unit": label?.stringValue = item.unit
        default: label?.stringValue = ""
        }
        return label
    }
}
