import AppKit

func parsePath(_ input: String) -> URL? {
    let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
    guard !text.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains) else { return nil }
    let encoded = text.lowercased().hasPrefix("smb://")
    let path = text.replacingOccurrences(of: "\\", with: "/")
    guard encoded || path.hasPrefix("//") else { return nil }
    let parts = path.dropFirst(encoded ? 6 : 2).split(separator: "/", omittingEmptySubsequences: false)
    guard parts.count >= 2, !parts[1].isEmpty else { return nil }
    let host = String(parts[0])
    guard host.range(of: #"^[A-Za-z0-9_][A-Za-z0-9._-]*$"#, options: .regularExpression) != nil else { return nil }
    var folders = [String]()
    for part in parts.dropFirst() where !part.isEmpty {
        guard let name = encoded ? String(part).removingPercentEncoding : String(part),
              name != ".", name != "..", !name.contains("/"), !name.contains("\\"),
              !name.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains) else { return nil }
        folders.append(name)
    }
    var url = URLComponents()
    url.scheme = "smb"
    url.host = host
    url.path = "/" + folders.joined(separator: "/")
    return url.url
}

func unc(_ url: URL) -> String {
    "\\\\" + url.host! + url.path.replacingOccurrences(of: "/", with: "\\")
}

struct HistoryRow: Codable {
    var count: Int
    var label: String { "访问 \(count) 次" }
    let path: String
    var pieces: [String] { path.split(separator: "\\").map(String.init) }
    var name: String { pieces.last ?? path }
    var location: String { pieces.dropLast().joined(separator: " / ") }
}
final class MainWindow: NSWindow {
    var escape: (() -> Void)?
    override func cancelOperation(_ sender: Any?) { escape?() }
}
final class HistoryTable: NSTableView {
    var submit: (() -> Void)?
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 36 || event.keyCode == 76 { submit?() }
        else { super.keyDown(with: event) }
    }
}
final class Controller: NSObject, NSApplicationDelegate, NSWindowDelegate, NSTextFieldDelegate, NSSearchFieldDelegate, NSTableViewDataSource, NSTableViewDelegate {
    let store: UserDefaults
    let board: NSPasteboard
    let parents = NSPopUpButton(frame: .zero, pullsDown: true)
    init(store: UserDefaults, board: NSPasteboard) {
        self.store = store
        self.board = board
        super.init()
    }
    let window = MainWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 620), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    let input = NSTextField(), search = NSSearchField(), preview = NSTextField(labelWithString: "")
    let server = NSTextField(labelWithString: ""), destination = NSTextField(labelWithString: "")
    let status = NSTextField(wrappingLabelWithString: "读取历史记录…")
    let table = HistoryTable(), spinner = NSProgressIndicator()
    let tabs = NSSegmentedControl(labels: ["最近访问", "常用 · 按次数"], trackingMode: .selectOne, target: nil, action: nil)
    let openButton = NSButton(title: "打开", target: nil, action: nil)
    let copyButton = NSButton(title: "复制完整路径", target: nil, action: nil)
    let details = NSButton(title: "错误详情", target: nil, action: nil)
    var recent: [HistoryRow] = [], frequent: [HistoryRow] = [], visible: [HistoryRow] = []
    var busy = false, errorText = "", loading = true, changingSelection = false
    func applicationDidFinishLaunching(_ notification: Notification) {
        setup()
        if let clip = board.string(forType: .string), parsePath(clip) != nil {
            input.stringValue = clip.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        updatePreview()
        window.center(); window.makeKeyAndOrderFront(nil); window.makeFirstResponder(input)
        NSApp.activate(ignoringOtherApps: true)
        loadHistory()
    }
    func label(_ text: String, size: CGFloat = 13, weight: NSFont.Weight = .regular) -> NSTextField {
        let field = NSTextField(labelWithString: text); field.font = .systemFont(ofSize: size, weight: weight); return field
    }
    func setup() {
        window.title = "SMB 路径打开器 · 轻巧版"
        window.minSize = NSSize(width: 540, height: 560); window.delegate = self
        window.escape = { NSApp.terminate(nil) }
        let menu = NSMenu(); let appItem = NSMenuItem(); menu.addItem(appItem)
        let appMenu = NSMenu(); appMenu.addItem(withTitle: "退出", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"); appItem.submenu = appMenu
        let editItem = NSMenuItem(); menu.addItem(editItem); let editMenu = NSMenu(title: "编辑"); editItem.submenu = editMenu
        for (title, action, key) in [("撤销", "undo:", "z"), ("剪切", "cut:", "x"), ("复制", "copy:", "c"), ("粘贴", "paste:", "v"), ("全选", "selectAll:", "a")] { editMenu.addItem(withTitle: title, action: Selector(action), keyEquivalent: key) }
        NSApp.mainMenu = menu
        let root = NSStackView(); root.orientation = .vertical; root.alignment = .leading; root.spacing = 12
        root.translatesAutoresizingMaskIntoConstraints = false
        window.contentView!.addSubview(root)
        NSLayoutConstraint.activate([root.leadingAnchor.constraint(equalTo: window.contentView!.leadingAnchor, constant: 24), root.trailingAnchor.constraint(equalTo: window.contentView!.trailingAnchor, constant: -24), root.topAnchor.constraint(equalTo: window.contentView!.topAnchor, constant: 22), root.bottomAnchor.constraint(equalTo: window.contentView!.bottomAnchor, constant: -20)])
        let heading = label("打开共享文件夹", size: 20, weight: .semibold); root.addArrangedSubview(heading)
        input.placeholderString = "粘贴 Windows UNC 或 smb:// 路径"; input.font = .systemFont(ofSize: 14); input.controlSize = .large
        input.delegate = self; input.target = self; input.action = #selector(submit)
        input.setAccessibilityLabel("路径输入"); input.heightAnchor.constraint(equalToConstant: 36).isActive = true
        root.addArrangedSubview(input)
        let card = NSStackView(); card.orientation = .vertical; card.alignment = .leading; card.spacing = 5; card.wantsLayer = true
        card.layer?.cornerRadius = 10; card.edgeInsets = NSEdgeInsets(top: 12, left: 14, bottom: 12, right: 14)
        server.font = .systemFont(ofSize: 12, weight: .medium); server.textColor = .secondaryLabelColor
        destination.font = .systemFont(ofSize: 15, weight: .semibold); destination.lineBreakMode = .byTruncatingMiddle
        preview.font = .systemFont(ofSize: 11); preview.textColor = .secondaryLabelColor; preview.lineBreakMode = .byTruncatingMiddle
        preview.isSelectable = true
        card.addArrangedSubview(server); card.addArrangedSubview(destination); card.addArrangedSubview(preview)
        root.addArrangedSubview(card)
        copyButton.bezelStyle = .inline; copyButton.font = .systemFont(ofSize: 11); copyButton.target = self; copyButton.action = #selector(copyPath)
        parents.addItem(withTitle: "上级目录")
        parents.target = self
        parents.action = #selector(chooseParent(_:))
        parents.bezelStyle = .inline
        let actions = NSStackView(views: [copyButton, parents])
        root.addArrangedSubview(actions)
        let pathItem = NSMenuItem()
        menu.addItem(pathItem)
        let paths = NSMenu(title: "路径")
        pathItem.submenu = paths
        for (name, action) in [("复制 Windows 路径", #selector(copyWindows)), ("复制 SMB 链接", #selector(copySMB)), ("清空历史记录…", #selector(confirmClear))] {
            paths.addItem(withTitle: name, action: action, keyEquivalent: "").target = self
        }
        let formats = NSMenu()
        for item in paths.items.prefix(2) { formats.addItem(item.copy() as! NSMenuItem) }
        copyButton.menu = formats
        copyButton.toolTip = "单击复制原文，右键选择 Windows 或 SMB 格式"
        tabs.selectedSegment = 0; tabs.target = self; tabs.action = #selector(filterHistory); root.addArrangedSubview(tabs)
        search.placeholderString = "搜索文件夹、服务器或路径"; search.delegate = self; search.setAccessibilityLabel("搜索历史"); root.addArrangedSubview(search)
        let scroll = NSScrollView(); scroll.hasVerticalScroller = true; scroll.borderType = .bezelBorder; scroll.autohidesScrollers = true
        table.addTableColumn(NSTableColumn(identifier: NSUserInterfaceItemIdentifier("path")))
        table.headerView = nil; table.rowHeight = 56; table.intercellSpacing = NSSize(width: 0, height: 2); table.usesAlternatingRowBackgroundColors = true
        table.style = .fullWidth; table.dataSource = self; table.delegate = self
        table.target = self; table.doubleAction = #selector(submit); table.submit = { [weak self] in self?.submit() }
        table.setAccessibilityLabel("历史文件夹"); scroll.documentView = table; root.addArrangedSubview(scroll)
        scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 150).isActive = true
        let footer = NSStackView(); footer.orientation = .horizontal; footer.spacing = 10; footer.distribution = .fill; footer.alignment = .centerY
        spinner.style = .spinning; spinner.controlSize = .small; spinner.isDisplayedWhenStopped = false
        status.font = .systemFont(ofSize: 12); status.textColor = .secondaryLabelColor
        details.bezelStyle = .inline; details.target = self; details.action = #selector(showDetails); details.isHidden = true
        openButton.bezelStyle = .rounded; openButton.controlSize = .large; openButton.keyEquivalent = "\r"; openButton.target = self; openButton.action = #selector(submit)
        footer.addArrangedSubview(spinner); footer.addArrangedSubview(status); footer.addArrangedSubview(details); footer.addArrangedSubview(openButton)
        status.setContentHuggingPriority(.defaultLow, for: .horizontal); openButton.setContentHuggingPriority(.required, for: .horizontal)
        root.addArrangedSubview(footer)
        let hint = label("回车打开 · Esc 关闭 · 连接结果由 Finder 显示", size: 11); hint.textColor = .tertiaryLabelColor; root.addArrangedSubview(hint)
        for view in [input, card, tabs, search, scroll, footer] { view.widthAnchor.constraint(equalTo: root.widthAnchor).isActive = true }
        for view in [server, destination, preview] { view.widthAnchor.constraint(equalTo: card.widthAnchor, constant: -28).isActive = true }
        window.initialFirstResponder = input
        input.nextKeyView = copyButton; copyButton.nextKeyView = tabs; tabs.nextKeyView = search; search.nextKeyView = table; table.nextKeyView = openButton; openButton.nextKeyView = input
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func controlTextDidChange(_ obj: Notification) {
        if obj.object as? NSTextField === input {
            changingSelection = true; table.deselectAll(nil); changingSelection = false
            details.isHidden = true; errorText = ""; updatePreview()
            if !busy { status.stringValue = "可修改路径后回车打开" }
        } else { filterHistory() }
    }
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        if commandSelector == #selector(NSResponder.cancelOperation(_:)) { NSApp.terminate(nil); return true }
        if commandSelector == #selector(NSResponder.moveDown(_:)), !visible.isEmpty {
            window.makeFirstResponder(table); table.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false); return true
        }
        return false
    }
    func updatePreview() {
        let path = parsePath(input.stringValue).map(unc) ?? ""
        let p = path.split(separator: "\\").map(String.init)
        parents.removeAllItems()
        parents.addItem(withTitle: "上级目录")
        for depth in (2..<max(2, p.count)).reversed() {
            let item = NSMenuItem(title: p[1..<depth].joined(separator: " / "), action: #selector(chooseParent(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = "\\\\" + p.prefix(depth).joined(separator: "\\")
            parents.menu?.addItem(item)
        }
        parents.isHidden = p.count < 3
        parents.isEnabled = !busy
        server.stringValue = p.count >= 2 ? "服务器  \(p[0])     /     共享盘  \(p[1])" : "目标预览"
        destination.stringValue = p.count >= 2 ? (p.count > 2 ? p.dropFirst(2).joined(separator: " / ") : p[1]) : "输入共享路径以开始"
        preview.stringValue = input.stringValue.isEmpty ? "启动时自动读取剪贴板中的路径" : input.stringValue
        preview.toolTip = input.stringValue; destination.toolTip = input.stringValue
        copyButton.isEnabled = !input.stringValue.isEmpty && !busy
        openButton.isEnabled = !input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !busy
    }
    @objc func chooseParent(_ sender: Any) {
        let item = sender as? NSMenuItem ?? parents.selectedItem
        guard let path = item?.representedObject as? String else { return }
        input.stringValue = path
        controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: input))
        window.makeFirstResponder(input)
    }
    func loadHistory() {
        let data = store.data(forKey: "history") ?? Data()
        recent = (try? JSONDecoder().decode([HistoryRow].self, from: data)) ?? []
        frequent = recent.sorted { $0.count > $1.count }
        loading = false
        filterHistory()
        status.stringValue = "就绪 · \(recent.count) 个历史文件夹"
    }
    func remember(_ url: URL) {
        let path = unc(url)
        var rows = recent
        let count = rows.first { $0.path == path }?.count ?? 0
        rows.removeAll { $0.path == path }
        rows.insert(HistoryRow(count: count + 1, path: path), at: 0)
        store.set(try? JSONEncoder().encode(Array(rows.prefix(50))), forKey: "history")
        loadHistory()
    }
    @objc func confirmClear() {
        let alert = NSAlert()
        alert.messageText = "清空最近访问和常用次数？"
        alert.addButton(withTitle: "取消")
        alert.addButton(withTitle: "清空")
        alert.beginSheetModal(for: window) { [self] result in
            if result == .alertSecondButtonReturn { clearHistory() }
        }
    }
    func clearHistory() {
        store.removeObject(forKey: "history")
        loadHistory()
    }
    @objc func filterHistory() {
        let query = search.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        visible = (tabs.selectedSegment == 0 ? recent : frequent).filter { query.isEmpty || $0.path.localizedCaseInsensitiveContains(query) }
        changingSelection = true; table.deselectAll(nil); table.reloadData(); changingSelection = false
        if !loading && !busy { status.stringValue = visible.isEmpty ? (query.isEmpty ? "暂无历史，可在上方输入路径" : "没有匹配的历史路径") : "\(visible.count) 个文件夹 · \(tabs.selectedSegment == 0 ? "最近访问排序" : "访问次数排序")" }
    }
    func numberOfRows(in tableView: NSTableView) -> Int { visible.count }
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let record = visible[row], view = NSTableCellView()
        let icon = NSImageView(image: NSImage(systemSymbolName: "folder.fill", accessibilityDescription: "文件夹")!); icon.contentTintColor = .controlAccentColor
        let count = String(record.count)
        let name = label(record.name + (tabs.selectedSegment == 1 ? "   ·   " + count + " 次" : ""), size: 13, weight: .medium); name.lineBreakMode = .byTruncatingMiddle
        let location = label(record.location, size: 11); location.textColor = .secondaryLabelColor; location.lineBreakMode = .byTruncatingMiddle
        let text = NSStackView(views: [name, location]); text.orientation = .vertical; text.alignment = .leading; text.spacing = 3
        for child in [icon, text] { child.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(child) }
        NSLayoutConstraint.activate([icon.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12), icon.centerYAnchor.constraint(equalTo: view.centerYAnchor), icon.widthAnchor.constraint(equalToConstant: 22), text.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 12), text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12), text.centerYAnchor.constraint(equalTo: view.centerYAnchor), name.widthAnchor.constraint(equalTo: text.widthAnchor), location.widthAnchor.constraint(equalTo: text.widthAnchor)])
        view.toolTip = record.path + "\n" + record.label
        view.setAccessibilityLabel(record.name + ", " + record.location + ", " + record.label)
        return view
    }
    func tableViewSelectionDidChange(_ notification: Notification) {
        guard !changingSelection, visible.indices.contains(table.selectedRow) else { return }
        input.stringValue = visible[table.selectedRow].path; details.isHidden = true; updatePreview()
        status.stringValue = "已选历史路径 · 回车或双击打开"
    }
    func copy(_ text: String) {
        guard !text.isEmpty else { return }
        board.clearContents()
        status.stringValue = board.setString(text, forType: .string) ? "已复制完整路径" : "复制失败"
    }
    @objc func copyPath() { copy(input.stringValue) }
    @objc func copyWindows() {
        guard let url = parsePath(input.stringValue) else { status.stringValue = "请输入有效共享路径"; return }
        copy(unc(url))
    }
    @objc func copySMB() {
        guard let url = parsePath(input.stringValue) else { status.stringValue = "请输入有效共享路径"; return }
        copy(url.absoluteString)
    }
    @objc func submit() {
        guard !busy else { return }
        guard let url = parsePath(input.stringValue) else {
            status.stringValue = "请检查服务器和共享名，地址中不能包含账号或密码。"
            return
        }
        if NSWorkspace.shared.open(url) {
            remember(url)
            NSApp.terminate(nil)
        } else {
            status.stringValue = "未能打开，请修改路径后重试"
            errorText = "请检查网络或 VPN，并在访达按 ⌘K 测试共享连接。"
            details.isHidden = false
        }
    }
    @objc func showDetails() {
        let alert = NSAlert(); alert.messageText = "打开失败"; alert.informativeText = String(errorText.prefix(5000)); alert.addButton(withTitle: "继续修改")
        alert.beginSheetModal(for: window)
    }
}

let application = NSApplication.shared
if CommandLine.arguments.contains("--test") {
    let key = "test." + UUID().uuidString
    let prefs = UserDefaults(suiteName: key)!
    let board = NSPasteboard.withUniqueName()
    let ui = Controller(store: prefs, board: board)
    let path = #"\\nas.example\Team Files\资料\a#b%"#
    board.setString(path, forType: .string)
    ui.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
    precondition(ui.recent.isEmpty && ui.input.stringValue == path)
    precondition(ui.parents.numberOfItems == 3 && ui.destination.stringValue == "资料 / a#b%")
    ui.copySMB()
    let link = board.string(forType: .string)!
    precondition(link.contains("Team%20Files") && link.hasSuffix("a%23b%25"))
    ui.input.stringValue = link
    ui.copyWindows()
    precondition(board.string(forType: .string) == path)
    let item = ui.parents.item(at: 2)!
    precondition(NSApp.sendAction(item.action!, to: item.target, from: item))
    precondition(ui.input.stringValue == #"\\nas.example\Team Files"# && ui.parents.isHidden)
    for i in 0...50 { ui.remember(parsePath("//nas/share/\(i)")!) }
    ui.remember(parsePath(path)!)
    ui.remember(parsePath(link)!)
    ui.remember(parsePath("//files.example/Design/Photos")!)
    precondition(ui.recent.count == 50 && ui.visible.first?.name == "Photos")
    ui.tabs.selectedSegment = 1
    ui.filterHistory()
    precondition(ui.visible[0].path == path && ui.visible[0].count == 2)
    ui.search.stringValue = "design"
    ui.filterHistory()
    precondition(ui.visible.count == 1)
    ui.table.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
    precondition(ui.input.stringValue == #"\\files.example\Design\Photos"#)
    ui.copyButton.performClick(nil)
    precondition(board.string(forType: .string) == ui.input.stringValue)
    ui.clearHistory()
    precondition(ui.recent.isEmpty && ui.frequent.isEmpty)
    for invalid in ["smb://user@nas/share", "file:///tmp", "//nas", "//nas/share/../x", "smb://nas/share/%2F"] {
        precondition(parsePath(invalid) == nil)
    }
    prefs.removePersistentDomain(forName: key)
    board.releaseGlobally()
    print("PASS: native UI, clipboard, preview, parents, formats, recent, frequency, search, selection, clear")
    exit(0)
}
let controller = Controller(store: .standard, board: .general)
application.delegate = controller
application.setActivationPolicy(.regular)
application.run()
