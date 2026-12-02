import Foundation

/// Pruebas sin interfaz gráfica: `ConvUnid --selftest`.
enum SelfTest {

    static func run() -> Bool {
        var failures = 0
        var checks = 0

        func close(_ a: Double, _ b: Double, _ tolerance: Double = 1e-9) -> Bool {
            abs(a - b) <= tolerance * max(1.0, max(abs(a), abs(b)))
        }

        func check(_ name: String, _ got: Double?, _ expected: Double,
                   tolerance: Double = 1e-9) {
            checks += 1
            guard let got, close(got, expected, tolerance) else {
                failures += 1
                print("FALLO: \(name): obtenido \(got.map(String.init(describing:)) ?? "nil"), esperado \(expected)")
                return
            }
        }

        func magnitude(_ name: String) -> Magnitude {
            guard let m = ConvData.magnitudes.first(where: { $0.name == name }) else {
                fatalError("Magnitud desconocida: \(name)")
            }
            return m
        }

        // Longitud
        let length = magnitude("Longitud")
        check("1 m -> pie", Converter.convert(1, magnitude: length, from: 0, to: 1), 3.280839895)
        check("1 pie -> m", Converter.convert(1, magnitude: length, from: 1, to: 0), 0.3048)
        check("100 cm -> m", Converter.convert(100, magnitude: length, from: 6, to: 0), 1)

        // Área, volumen, masa
        check("1 m2 -> pie2", Converter.convert(1, magnitude: magnitude("Area"), from: 0, to: 1), 10.763910417)
        check("1 m3 -> L", Converter.convert(1, magnitude: magnitude("Volumen"), from: 0, to: 2), 1000)
        check("1 kg -> lb", Converter.convert(1, magnitude: magnitude("Masa"), from: 0, to: 1), 2.20462262185)

        // Temperatura
        let temp = magnitude("Temperatura")
        check("0 °C -> °F", Converter.convert(0, magnitude: temp, from: 0, to: 1), 32)
        check("0 °C -> K", Converter.convert(0, magnitude: temp, from: 0, to: 2), 273.15)
        check("0 °C -> °R", Converter.convert(0, magnitude: temp, from: 0, to: 3), 491.67)
        check("32 °F -> °C", Converter.convert(32, magnitude: temp, from: 1, to: 0), 0)
        check("273.15 K -> °C", Converter.convert(273.15, magnitude: temp, from: 2, to: 0), 0)
        check("491.67 °R -> °C", Converter.convert(491.67, magnitude: temp, from: 3, to: 0), 0)
        check("491.67 °R -> °F", Converter.convert(491.67, magnitude: temp, from: 3, to: 1), 32)

        // Densidad y °API
        let density = magnitude("Densidad")
        check("1000 kg/m3 -> °API", Converter.convert(1000, magnitude: density, from: 0, to: 6), 10)
        check("10 °API -> kg/m3", Converter.convert(10, magnitude: density, from: 6, to: 0), 1000)
        check("1 g/cm3 -> lb/pie3", Converter.convert(1, magnitude: density, from: 3, to: 1), 62.427818)

        // Otras magnitudes
        check("1 bar -> psi", Converter.convert(1, magnitude: magnitude("Presión"), from: 0, to: 1), 14.503725635)
        check("1 kJ -> cal", Converter.convert(1, magnitude: magnitude("Energía"), from: 0, to: 8), 239.005736)
        check("1 kW -> HP", Converter.convert(1, magnitude: magnitude("Potencia"), from: 0, to: 1), 1.34102)
        check("1 mol -> N m3", Converter.convert(1, magnitude: magnitude("Moles"), from: 0, to: 3), 0.0224141)
        check("1 m/s -> km/h", Converter.convert(1, magnitude: magnitude("Velocidad"), from: 0, to: 1), 3.6)
        check("1 N -> dina", Converter.convert(1, magnitude: magnitude("Fuerza"), from: 0, to: 1), 100000)
        check("1 kg/s -> lb/h", Converter.convert(1, magnitude: magnitude("Flujo Másico"), from: 0, to: 6), 7936.6414392)

        // Ida y vuelta para todas las unidades de todas las magnitudes.
        for m in ConvData.magnitudes {
            for i in m.units.indices {
                for j in m.units.indices where i != j {
                    checks += 1
                    guard let forward = Converter.convert(1, magnitude: m, from: i, to: j),
                          let back = Converter.convert(forward, magnitude: m, from: j, to: i),
                          close(back, 1, 1e-6) else {
                        failures += 1
                        print("FALLO ida/vuelta: \(m.name) \(m.units[i]) <-> \(m.units[j])")
                        continue
                    }
                }
            }
        }

        // Formato (el separador decimal depende de la configuración regional).
        let separator = Locale.current.decimalSeparator ?? "."
        checks += 1
        let fixed = NumberText.format(3.280839895, decimals: 2, scientific: false)
        if fixed != "3\(separator)28" {
            failures += 1
            print("FALLO formato fijo: \(fixed)")
        }
        checks += 1
        let scientific = NumberText.format(0.000625, decimals: 3, scientific: true)
        if scientific != "6\(separator)250E-04" {
            failures += 1
            print("FALLO formato científico: \(scientific)")
        }

        // Lectura de números en distintos formatos.
        func checkParse(_ text: String, _ expected: Double) {
            checks += 1
            guard let value = NumberText.parse(text), close(value, expected) else {
                failures += 1
                print("FALLO lectura: \"\(text)\" -> "
                      + "\(NumberText.parse(text).map(String.init(describing:)) ?? "nil"), "
                      + "esperado \(expected)")
                return
            }
        }
        checkParse("6,25E-8", 6.25e-8)
        checkParse("6.25E-8", 6.25e-8)
        checkParse("1.234,56", 1234.56)
        checkParse("1,234.56", 1234.56)
        checkParse("-42", -42)
        checkParse("1 234,5", 1234.5)
        checkParse("1 234.5", 1234.5)
        checkParse("1.234", separator == "." ? 1.234 : 1234)
        checkParse("1,234", separator == "," ? 1.234 : 1234)

        print("\(checks - failures)/\(checks) comprobaciones correctas.")
        return failures == 0
    }
}
