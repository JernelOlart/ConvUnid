import Foundation

/// Motor de conversión. Reproduce el comportamiento del programa original:
/// - Las magnitudes normales usan `valor * factor[destino] / factor[origen]`.
/// - Temperatura usa la escala de cada unidad más el desplazamiento correspondiente.
/// - Densidad con °API usa la gravedad específica: SG = 141,5 / (131,5 + °API).
enum Converter {

    static func convert(_ value: Double, magnitude: Magnitude, from: Int, to: Int) -> Double? {
        guard magnitude.units.indices.contains(from),
              magnitude.units.indices.contains(to) else { return nil }
        if from == to { return value }

        if magnitude.name == "Temperatura" {
            return temperature(value, from: from, to: to)
        }
        if magnitude.name == "Densidad", from == 6 || to == 6 {
            return densityAPI(value, from: from, to: to)
        }

        let factors = magnitude.factors
        guard factors.indices.contains(from), factors.indices.contains(to),
              factors[from] != 0 else { return nil }
        return value * factors[to] / factors[from]
    }

    // MARK: - Temperatura

    // Factores relativos a °C y desplazamientos por par origen/destino.
    // La tabla reproduce los valores del binario original, corrigiendo el
    // desplazamiento °R -> °C para que 491,67 °R = 0 °C.
    private static let temperatureFactors = [1.0, 1.8, 1.0, 1.8]
    private static let temperatureOffsets: [[Double]] = [
        [0.0,        32.0,       273.15,   491.67],          // desde °C
        [-17.77777777777778, 0.0, 255.3722222222222, 459.67], // desde °F
        [-273.15,   -459.67,     0.0,      0.0],             // desde K
        [-273.15,   -459.67,     0.0,      0.0],             // desde °R
    ]

    private static func temperature(_ value: Double, from: Int, to: Int) -> Double? {
        guard (0..<4).contains(from), (0..<4).contains(to) else { return nil }
        return value * temperatureFactors[to] / temperatureFactors[from]
            + temperatureOffsets[from][to]
    }

    // MARK: - Densidad (°API)

    private static func densityAPI(_ value: Double, from: Int, to: Int) -> Double? {
        if from == 6 {                       // °API -> densidad
            let denominator = 131.5 + value
            guard denominator != 0 else { return nil }
            let sg = 141.5 / denominator     // gravedad específica (g/cm3)
            switch to {
            case 0: return sg * 1000.0                // kg/m3
            case 1: return sg * 62.427818             // lb/pie3
            case 2, 3: return sg                      // kg/L, g/cm3
            case 4: return sg * 8.34579               // lb/gal
            case 5: return sg * 0.0361271             // lb/pulg3
            default: return sg
            }
        } else if to == 6 {                  // densidad -> °API
            let sg: Double
            switch from {
            case 0: sg = value * 0.001                    // kg/m3
            case 1: sg = value * 0.016018499957823288     // lb/pie3
            case 2, 3: sg = value                         // kg/L, g/cm3
            case 4: sg = value * 0.11982089173104044      // lb/gal
            case 5: sg = value * 27.680051817057002       // lb/pulg3
            default: return nil
            }
            guard sg != 0 else { return nil }
            return 141.5 / sg - 131.5
        }
        return nil
    }
}

/// Lectura y presentación de números.
enum NumberText {

    static func parse(_ text: String) -> Double? {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return nil }

        // Aceptar coma o punto como separador decimal, el signo menos Unicode
        // y separadores de miles habituales.
        s = s.replacingOccurrences(of: "\u{2212}", with: "-")
        s = s.replacingOccurrences(of: "\u{00A0}", with: "")
        s = s.replacingOccurrences(of: " ", with: "")

        let localeDecimal = Locale.current.decimalSeparator ?? "."

        // Separar la parte exponencial para no confundir sus signos con
        // separadores decimales.
        var exponent = ""
        if let exponentIndex = s.firstIndex(where: { $0 == "e" || $0 == "E" }) {
            exponent = String(s[exponentIndex...])
            s = String(s[..<exponentIndex])
        }

        var sign = ""
        if s.hasPrefix("-") || s.hasPrefix("+") {
            sign = String(s.removeFirst())
        }

        let dotCount = s.filter { $0 == "." }.count
        let commaCount = s.filter { $0 == "," }.count

        if dotCount > 0 && commaCount > 0 {
            // El separador que aparece más a la derecha es el decimal; el otro
            // es de miles.
            if let lastDot = s.lastIndex(of: "."),
               let lastComma = s.lastIndex(of: ",") {
                if lastDot > lastComma {
                    s = s.replacingOccurrences(of: ",", with: "")
                } else {
                    s = s.replacingOccurrences(of: ".", with: "")
                    s = s.replacingOccurrences(of: ",", with: ".")
                }
            }
        } else if dotCount > 1 {
            s = s.replacingOccurrences(of: ".", with: "")
        } else if commaCount > 1 {
            s = s.replacingOccurrences(of: ",", with: "")
        } else if dotCount == 1 || commaCount == 1 {
            let separator: Character = dotCount == 1 ? "." : ","
            let parts = s.split(separator: separator, omittingEmptySubsequences: false)
            if parts.count == 2, parts[1].count == 3,
               localeDecimal != String(separator) {
                // "1.234" en español o "1,234" en inglés: separador de miles.
                s = s.replacingOccurrences(of: String(separator), with: "")
            } else if separator == "," {
                s = s.replacingOccurrences(of: ",", with: ".")
            }
        }

        return Double(sign + s + exponent)
    }

    static func format(_ value: Double, decimals: Int, scientific: Bool) -> String {
        let digits = max(0, min(10, decimals))
        let format = scientific ? "%.\(digits)E" : "%.\(digits)F"
        var result = String(format: format,
                            locale: Locale(identifier: "en_US_POSIX"),
                            arguments: [value])
        if let separator = Locale.current.decimalSeparator, separator != "." {
            result = result.replacingOccurrences(of: ".", with: separator)
        }
        return result
    }
}
