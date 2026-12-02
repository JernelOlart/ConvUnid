import Cocoa

func firstSubview<T: NSView>(of type: T.Type, in view: NSView) -> T? {
    if let match = view as? T { return match }
    for subview in view.subviews {
        if let found = firstSubview(of: type, in: subview) { return found }
    }
    return nil
}

if CommandLine.arguments.contains("--selftest") {
    let ok = SelfTest.run()
    exit(ok ? 0 : 1)
}

if CommandLine.arguments.contains("--uitest") {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let controller = MainWindowController(loadUserSettings: false)
    controller.showWindow(nil)

    guard let window = controller.window, let content = window.contentView else {
        print("FALLO: no se creó la ventana principal.")
        exit(1)
    }

    var problems = 0
    for view in content.subviews where !view.isHidden {
        let frame = view.frame
        if frame.minX < -0.5 || frame.minY < -0.5
            || frame.maxX > content.bounds.width + 0.5
            || frame.maxY > content.bounds.height + 0.5 {
            print("FUERA DE LÍMITES: \(type(of: view)) \(frame) en \(content.bounds)")
            problems += 1
        }
    }

    // Comprobar el cableado de la interfaz: escribir en un campo debe
    // actualizar los demás.
    let separator = Locale.current.decimalSeparator ?? "."

    controller.testSelectMagnitude(0)                    // Longitud
    let length = controller.testInput("1", at: 0)
    if length.count < 2 || length[1] != "3\(separator)28" {
        print("FALLO: 1 m no se convirtió a 3,28 pie en la interfaz: \(length.prefix(3))")
        problems += 1
    }

    controller.testSelectMagnitude(3)                    // Temperatura
    let temperature = controller.testInput("0", at: 0)
    if temperature.count < 2 || temperature[1] != "32\(separator)00" {
        print("FALLO: 0 °C no se convirtió a 32,00 °F en la interfaz: \(temperature.prefix(3))")
        problems += 1
    }

    controller.testSelectMagnitude(7)                    // Densidad
    let density = controller.testInput("1000", at: 0)
    if density.count < 7 || density[6] != "10\(separator)00" {
        print("FALLO: 1000 kg/m3 no se convirtió a 10,00 °API en la interfaz: \(density.prefix(7))")
        problems += 1
    }

    // Crear también las ventanas auxiliares para comprobar que no fallan.
    controller.showConstants()
    controller.showAbout()
    controller.showHelp()
    let windowCount = NSApp.windows.count
    if windowCount < 4 {
        print("FALLO: se esperaban al menos 4 ventanas, hay \(windowCount).")
        problems += 1
    }

    if let constantsWindow = NSApp.windows.first(where: { $0.title == "Constantes" }),
       let contentView = constantsWindow.contentView,
       let table = firstSubview(of: NSTableView.self, in: contentView) {
        if table.numberOfRows != ConvData.constants.count || table.frame.width < 100 {
            print("FALLO: tabla de constantes con \(table.numberOfRows) filas "
                  + "y ancho \(table.frame.width).")
            problems += 1
        }
        if table.headerView == nil || table.headerView!.frame.height < 10 {
            print("FALLO: la cabecera de la tabla de constantes no es visible.")
            problems += 1
        }
    } else {
        print("FALLO: no se encontró la tabla de constantes.")
        problems += 1
    }

    if let helpWindow = NSApp.windows.first(where: { $0.title == "Descripción de ConvUnid" }),
       let contentView = helpWindow.contentView,
       let textView = firstSubview(of: NSTextView.self, in: contentView) {
        if textView.string.count < 100 {
            print("FALLO: el texto de ayuda está vacío.")
            problems += 1
        }
    } else {
        print("FALLO: no se encontró el texto de ayuda.")
        problems += 1
    }

    if let aboutWindow = NSApp.windows.first(where: { $0.title == "Acerca de ConvUnid" }),
       let contentView = aboutWindow.contentView {
        if firstSubview(of: NSImageView.self, in: contentView)?.image == nil {
            print("FALLO: no se cargó el logo de Núcleo Sepec.")
            problems += 1
        }
        if !contentView.subviews.contains(where: { $0.tag == 102 }) {
            print("FALLO: no se encontró el enlace a GitHub.")
            problems += 1
        }
    } else {
        print("FALLO: no se encontró la ventana Acerca de.")
        problems += 1
    }

    print("UI: ventana \(Int(content.bounds.width))x\(Int(content.bounds.height)), "
          + "\(content.subviews.count) vistas, \(windowCount) ventanas, "
          + "\(problems) problemas.")
    exit(problems == 0 ? 0 : 1)
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.regular)
application.run()
