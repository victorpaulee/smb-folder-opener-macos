import AppKit

func destination(_ input: String) -> URL? {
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

if CommandLine.arguments.contains("--test") {
    precondition(destination(#"\\nas.example\Team Files\资料"#) == destination("smb://nas.example/Team%20Files/资料"))
    precondition(destination("//nas/share/a#b%")?.absoluteString == "smb://nas/share/a%23b%25")
    for invalid in ["smb://user@nas/share", "file:///tmp", "//nas", "//nas/share/%2F/../x", "smb://nas/share/%2F"] {
        precondition(destination(invalid) == nil)
    }
    print("Path tests passed")
    exit(0)
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let panel = NSAlert()
panel.messageText = "打开 SMB 共享文件夹"
panel.informativeText = "请粘贴可信的 Windows 共享路径或 smb:// 地址。"
let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 420, height: 26))
field.placeholderString = #"\\server\share\folder"#
field.isAutomaticTextCompletionEnabled = false
panel.accessoryView = field
panel.addButton(withTitle: "打开")
panel.addButton(withTitle: "取消")
panel.window.initialFirstResponder = field
let menu = NSMenu()
let edit = NSMenu(title: "编辑")
menu.addItem(withTitle: "编辑", action: nil, keyEquivalent: "").submenu = edit
for (title, action, key) in [("剪切","cut:","x"), ("复制","copy:","c"), ("粘贴","paste:","v"), ("全选","selectAll:","a")] {
    edit.addItem(withTitle: title, action: NSSelectorFromString(action), keyEquivalent: key)
}
app.mainMenu = menu
app.activate(ignoringOtherApps: true)
while panel.runModal() == .alertFirstButtonReturn {
    guard let url = destination(field.stringValue) else {
        panel.informativeText = "请检查服务器和共享名，地址中不能包含账号或密码。"
        continue
    }
    if NSWorkspace.shared.open(url) { break }
    panel.informativeText = "系统无法打开地址，请在 Finder 中检查共享连接。"
}
