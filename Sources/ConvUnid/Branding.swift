import Cocoa

/// Datos de marca y enlaces del proyecto.
enum Branding {
    static let gitHubURL = URL(string: "https://github.com/JernelOlart")!
    static let gitHubLabel = "github.com/JernelOlart"

    /// Carga el logotipo oficial de GitHub incluido como recurso del bundle.
    static func gitHubIcon() -> NSImage? {
        let url = Bundle.main.url(forResource: "github-mark", withExtension: "svg")
            ?? URL(fileURLWithPath: "Resources/github-mark.svg")
        guard let image = NSImage(contentsOf: url) else { return nil }
        image.isTemplate = true
        return image
    }

    /// Carga el logo de Núcleo Sepec desde los recursos de la aplicación.
    /// Si se ejecuta el binario fuera del bundle, usa la copia del proyecto.
    static func companyLogo() -> NSImage? {
        if let url = Bundle.main.url(forResource: "ns21r", withExtension: "png"),
           let image = NSImage(contentsOf: url) {
            return image
        }

        let fallback = URL(fileURLWithPath: "Resources/ns21r.png")
        if FileManager.default.fileExists(atPath: fallback.path) {
            return NSImage(contentsOf: fallback)
        }
        return nil
    }
}
