import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var mainWindow: MainWindowController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.register(defaults: [
            "magnitudeIndex": 0,
            "decimals": 2,
            "scientific": false,
            "alwaysOnTop": true,
        ])

        mainWindow = MainWindowController()
        buildMenu()

        mainWindow.showWindow(nil)
        mainWindow.window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    @objc private func openGitHub() {
        NSWorkspace.shared.open(Branding.gitHubURL)
    }

    private func buildMenu() {
        let mainMenu = NSMenu()

        // Menú de la aplicación
        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appItem.submenu = appMenu

        let about = NSMenuItem(title: "Acerca de ConvUnid",
                               action: #selector(MainWindowController.showAbout),
                               keyEquivalent: "")
        about.target = mainWindow
        appMenu.addItem(about)

        let help = NSMenuItem(title: "Descripción de ConvUnid",
                              action: #selector(MainWindowController.showHelp),
                              keyEquivalent: "")
        help.target = mainWindow
        appMenu.addItem(help)

        let gitHub = NSMenuItem(title: "GitHub de Elian Olart",
                                action: #selector(openGitHub),
                                keyEquivalent: "")
        gitHub.target = self
        appMenu.addItem(gitHub)

        appMenu.addItem(.separator())

        let servicesItem = NSMenuItem(title: "Servicios", action: nil, keyEquivalent: "")
        let servicesMenu = NSMenu(title: "Servicios")
        servicesItem.submenu = servicesMenu
        appMenu.addItem(servicesItem)
        NSApp.servicesMenu = servicesMenu

        appMenu.addItem(.separator())

        let hide = NSMenuItem(title: "Ocultar ConvUnid",
                              action: #selector(NSApplication.hide(_:)),
                              keyEquivalent: "h")
        hide.target = NSApp
        appMenu.addItem(hide)

        let hideOthers = NSMenuItem(title: "Ocultar otros",
                                    action: #selector(NSApplication.hideOtherApplications(_:)),
                                    keyEquivalent: "h")
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        hideOthers.target = NSApp
        appMenu.addItem(hideOthers)

        let showAll = NSMenuItem(title: "Mostrar todo",
                                 action: #selector(NSApplication.unhideAllApplications(_:)),
                                 keyEquivalent: "")
        showAll.target = NSApp
        appMenu.addItem(showAll)

        appMenu.addItem(.separator())

        let quit = NSMenuItem(title: "Salir de ConvUnid",
                              action: #selector(NSApplication.terminate(_:)),
                              keyEquivalent: "q")
        quit.target = NSApp
        appMenu.addItem(quit)

        // Menú Edición
        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let editMenu = NSMenu(title: "Edición")
        editItem.submenu = editMenu

        editMenu.addItem(withTitle: "Deshacer",
                         action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Rehacer",
                         action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cortar",
                         action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copiar",
                         action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Pegar",
                         action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Seleccionar todo",
                         action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        // Menú Ver
        let viewItem = NSMenuItem()
        mainMenu.addItem(viewItem)
        let viewMenu = NSMenu(title: "Ver")
        viewItem.submenu = viewMenu

        let alwaysOnTop = NSMenuItem(title: "Siempre visible",
                                     action: #selector(MainWindowController.toggleAlwaysOnTop(_:)),
                                     keyEquivalent: "t")
        alwaysOnTop.target = mainWindow
        alwaysOnTop.state = mainWindow.alwaysOnTop ? .on : .off
        viewMenu.addItem(alwaysOnTop)

        NSApp.mainMenu = mainMenu
    }
}
