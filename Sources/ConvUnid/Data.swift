import Foundation

struct Magnitude {
    let name: String
    let units: [String]
    /// Factor de conversión de cada unidad a la unidad base (factors[0] == 1).
    let factors: [Double]
}

struct PhysicalConstant {
    let name: String
    let value: String
    let unit: String
}

enum ConvData {
    static let magnitudes: [Magnitude] = [
        Magnitude(name: "Longitud", units: ["m", "pie", "km", "milla", "yarda", "pulg", "cm", "mm", "micra (µ)"], factors: [1.0, 3.280839895, 0.001, 0.000621371192, 1.093613298, 39.37007874, 100.0, 1000.0, 1000000.0]),
        Magnitude(name: "Area", units: ["m2", "pie2", "km2", "milla2", "acre", "hectárea", "pulg2", "cm2", "yarda2"], factors: [1.0, 10.763910417, 1e-06, 3.86102159e-07, 0.000247105381, 0.0001, 1550.0031, 10000.0, 1.195990046]),
        Magnitude(name: "Volumen", units: ["m3", "gal (US)", "L", "barril (US)", "pie3", "cm3", "pulg3", "yarda3", "acre·pie"], factors: [1.0, 264.1720524, 1000.0, 6.28981077, 35.31466672, 1000000.0, 61023.744095, 1.307950619, 0.00081071319]),
        Magnitude(name: "Temperatura", units: ["°C", "°F", " K", "°R"], factors: [1.0, 1.8, 1.0, 1.8]),
        Magnitude(name: "Presión", units: ["bar", "psi", "kPa", "atm", "kg/cm2", "mm Hg (=torr)", "pie agua", "cm agua", "Pa (=N/m2)"], factors: [1.0, 14.503725635, 100.0, 0.9869232667, 1.019716213, 750.064, 33.4882436, 1020.721665, 100000.0]),
        Magnitude(name: "Masa", units: ["kg", "lb", "g", "mg", "onza", "slug", "TM (=tonne)", "Ton (US)", "Ton (UK)"], factors: [1.0, 2.20462262185, 1000.0, 1000000.0, 35.2739619496, 0.06852176586, 0.001, 0.001102311311, 0.000984206528]),
        Magnitude(name: "Moles", units: ["mol", "kmol", "lbmol", "N m3", "scf"], factors: [1.0, 0.001, 0.002204623, 0.0224141, 0.836624]),
        Magnitude(name: "Densidad", units: ["kg/m3", "lb/pie3", "kg/L", "g/cm3", "lb/gal", "lb/pulg3", "°API"], factors: [1.0, 0.062427818, 0.001, 0.001, 0.008345379, 3.612721e-05, 1.0]),
        Magnitude(name: "Energía", units: ["kJ", "kcal", "Btu", "kW·h", "HP·s", "lbf·pie", "kgf·m", "J", "cal"], factors: [1.0, 0.239005736, 0.94845165, 0.000277778, 1.341022, 737.561, 101.972, 1000.0, 239.005736]),
        Magnitude(name: "Potencia", units: ["kW", "HP", "kcal/h", "Btu/h", "kgf·m/s", "lbf·pie/s", "W (=J/s)", "Btu/s", "cal/s"], factors: [1.0, 1.34102, 860.422295, 3414.43, 101.972, 737.561, 1000.0, 0.94845165, 239.006193]),
        Magnitude(name: "Flujo Volumétrico", units: ["m3/s", "CFM", "pie3/s", "GPM", "b/d (=bpsd)", "m3/h", "L/min", "L/s"], factors: [1.0, 2118.8800032, 35.31466672, 15850.33214, 543439.650528, 3600.0, 60000.0, 1000.0]),
        Magnitude(name: "Flujo Másico", units: ["kg/s", "kg/h", "g/s", "TM/h", "TM/d", "lb/s", "lb/h"], factors: [1.0, 3600.0, 1000.0, 3.6, 86.4, 2.204622622, 7936.6414392]),
        Magnitude(name: "Flujo Molar", units: ["mol/s", "kmol/s", "kmol/h", "lbmol/s", "lbmol/h", "N m3/h", "N L/h", "scf/h", "SCFM"], factors: [1.0, 0.001, 3.6, 0.002204623, 7.9366428, 80.69076, 0.08069076, 3011.8464, 50.19744]),
        Magnitude(name: "Velocidad", units: ["m/s", "km/h", "MPH", "nudo", "pie/s", "cm/s"], factors: [1.0, 3.6, 2.23693629, 1.94384, 3.280839895, 100.0]),
        Magnitude(name: "Viscosidad Cinemática", units: ["m2/s", "pie2/s", "St  (=cm2/s)", "cSt", "cm2/h", "pie2/h"], factors: [1.0, 10.763910417, 10000.0, 1000000.0, 36000000.0, 38750.0775]),
        Magnitude(name: "Viscosidad Dinámica", units: ["kg/m s", "lb/pie s", "P  (=g/cm s)", "cP", "Pa·s", "lb/pie h", "g/cm s"], factors: [1.0, 0.671968975, 10.0, 1000.0, 1.0, 2419.08815, 10.0]),
        Magnitude(name: "Conductividad Térmica", units: ["kW/m K", "cal/s cm °C", "Btu/h pie °F", "W/m K"], factors: [1.0, 2.39005736, 578.1761, 1000.0]),
        Magnitude(name: "Coef. de transf. de calor", units: ["W/m2 K", "kcal/h m2 °C", "Btu/h pie2 °F", "cal/s cm2 °C", "kW/m2 °C"], factors: [1.0, 0.860422295, 0.176110194, 2.39006193e-05, 0.001]),
        Magnitude(name: "Entalpía específica", units: ["kJ/kg", "J/g", "J/kg", "cal/g", "Btu/lb"], factors: [1.0, 1.0, 1000.0, 0.239005736, 0.429923]),
        Magnitude(name: "Entropía específica", units: ["kJ/kg K", "J/kg K", "cal/g °C", "Btu/lb °F"], factors: [1.0, 1000.0, 0.239005736, 0.239005736]),
        Magnitude(name: "Volumen Específico", units: ["m3/kg", "cm3/g", "pie3/lb", "pulg3/lb", "gal(US)/lb", "L/kg"], factors: [1.0, 1000.0, 16.018463373, 27679.9047, 119.8264273, 1000.0]),
        Magnitude(name: "Ángulo plano", units: ["° (grados)", "radianes", "' (minutos)", "\" (segundos)", "revoluciones"], factors: [1.0, 0.017453293, 60.0, 3600.0, 0.002777778]),
        Magnitude(name: "Tiempo", units: ["seg", "min", "hora", "día", "año (365d)"], factors: [1.0, 0.0166666666667, 0.000277777777778, 1.15740740741e-05, 3.17097919838e-08]),
        Magnitude(name: "Fuerza", units: ["N", "dina", "lbf", "kgf"], factors: [1.0, 100000.0, 0.2248089, 0.1019716]),
    ]

    static let constants: [PhysicalConstant] = [
        PhysicalConstant(name: "Aceleración de gravedad estándar", value: "9.80665", unit: "m/s2"),
        PhysicalConstant(name: "Atmósfera estándar", value: "14.6959", unit: "lb/plg2"),
        PhysicalConstant(name: "Carga del electrón", value: "1.60217733E-19", unit: "C"),
        PhysicalConstant(name: "Carga específica del electrón", value: "1.75881962E-11", unit: "C/kg"),
        PhysicalConstant(name: "Constante de Boltzmann", value: "1.380658E-23", unit: "J/K"),
        PhysicalConstant(name: "Constante de Euler", value: "0.5772156649015", unit: ""),
        PhysicalConstant(name: "Constante de Faraday", value: "9.6485309E4", unit: "C/mol"),
        PhysicalConstant(name: "Constante de Josephson", value: "4.8359767E14", unit: "Hz/V"),
        PhysicalConstant(name: "Constante de gravitación", value: "6.67259E-11", unit: "m3/kg s2"),
        PhysicalConstant(name: "Constante de estructura fina", value: "0.00729735308", unit: ""),
        PhysicalConstant(name: "Constante universal de los gases R", value: "8.314510", unit: "J/mol K"),
        PhysicalConstant(name: "", value: "1.98717", unit: "cal/mol K"),
        PhysicalConstant(name: "", value: "0.0820561", unit: "L atm/mol K"),
        PhysicalConstant(name: "Constante de Plank", value: "6.6260755E-34", unit: "J s"),
        PhysicalConstant(name: "Constante de Rydberg", value: "1.0973731534E7", unit: "1/m"),
        PhysicalConstant(name: "Constante de Stefan-Bolzmann", value: "5.67051E-8", unit: "W/K4 m2"),
        PhysicalConstant(name: "Constante e", value: "2.718281828459", unit: ""),
        PhysicalConstant(name: "Cuanto de circulación", value: "3.63694807E-4", unit: "J s/kg"),
        PhysicalConstant(name: "Cuanto de flujo magnético", value: "2.06783461E-15", unit: "Wb"),
        PhysicalConstant(name: "Magnetón de Bohr", value: "9.2740154E-24", unit: "J/tesla"),
        PhysicalConstant(name: "Masa del electrón en reposo", value: "9.1093897E-31", unit: "kg"),
        PhysicalConstant(name: "Masa del neutrón en reposo", value: "1.674920E-27", unit: "kg"),
        PhysicalConstant(name: "Masa del protón en reposo", value: "1.672614E-27", unit: "kg"),
        PhysicalConstant(name: "Número de Avogadro", value: "6.0221367E23", unit: "1/mol"),
        PhysicalConstant(name: "Permeabilidad del vacío", value: "1.256637061E-6", unit: "Henry/m"),
        PhysicalConstant(name: "Permitividad del vacío", value: "8.8541878E-12", unit: "F/m"),
        PhysicalConstant(name: "Pi", value: "3.1415926535898", unit: ""),
        PhysicalConstant(name: "Punto Triple del agua", value: "273.16", unit: "K"),
        PhysicalConstant(name: "Radio de Bohr", value: "5.2917706E-11", unit: "m"),
        PhysicalConstant(name: "Radio ecuatorial de la Tierra", value: "6.378E6", unit: "m"),
        PhysicalConstant(name: "Radio polar de la Tierra", value: "6.357E6", unit: "m"),
        PhysicalConstant(name: "Unidad de masa atómica", value: "1.6605402E-27", unit: "kg"),
        PhysicalConstant(name: "Velocidad de la luz", value: "2.99792458E8", unit: "m/s"),
        PhysicalConstant(name: "Velocidad del Sonido en aire a C.N.", value: "340.29205", unit: "m/s"),
        PhysicalConstant(name: "Volumen gas ideal a C.N. (0°C, 1 atm)", value: "22.4141", unit: "L/mol"),
    ]

    static let helpText = """
    CONVUNID es un programa para Windows 95 que sirve para realizar conversiones de unidades comunes en ingeniería y ciencias. Además pueden consultarse algunas constantes físicas.

    Este programa ha sido preparado para tener al alcance de manera rápida las unidades de uso frecuente. A diferencia de otros programas de conversión de unidades, no se abruma al usuario con cientos de unidades y magnitudes. Se incluyen 24 magnitudes, y en cada una de ellas se han escogido las unidades de uso más frecuente.

    Detalles de uso

    • Se escribe el valor en la caja correspondiente, y la conversión de unidades se muestra a medida que se escribe el número. Los valores mostrados en un momento dado son todos equivalentes.

    • ⌘C y ⌘V funcionan de la manera usual, para copiar y pegar valores desde y hacia un campo de entrada u otras aplicaciones. Para seleccionar, se hace de la manera usual (arrastrando el mouse) o haciendo un click sobre el campo.

    • Existe la opción de que la aplicación esté siempre visible ("always on top"). Para activar o desactivar esta opción, usar el menú Ver ▸ Siempre visible.

    • El programa "recuerda" la ubicación de la ventana, el estado de la opción "Siempre visible", el número de decimales que se usan, la última magnitud que se evaluó, y si se utilizó notación científica. En la siguiente ejecución, empezará con esta configuración.

    • Se permite escribir números en notación científica de la manera usual; por ejemplo, 6,25E-8. Pero siempre se debe comenzar con un dígito.

    17 de mayo de 1998

    Reimplementación nativa para macOS, 2026.
    """
}
