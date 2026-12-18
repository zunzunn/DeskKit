import SwiftUI

struct Converter: View {
    static let groups: [[Dimension]] = [
        [UnitLength.kilometers,UnitLength.miles,UnitLength.meters,UnitLength.feet,UnitLength.inches,UnitLength.centimeters],
        [UnitMass.kilograms,UnitMass.pounds,UnitMass.grams,UnitMass.ounces],
        [UnitTemperature.celsius,UnitTemperature.fahrenheit,UnitTemperature.kelvin]
    ]
    @AppStorage("amount") var amount = "1"
    @AppStorage("group") var group = 0
    @AppStorage("source") var source = 0
    @AppStorage("target") var target = 1
    var units: [Dimension] { Self.groups[group] }
    var result: String {
        guard let n = try? Double(amount,format:.number), n.isFinite else { return "Enter a number" }
        let value = Measurement(value:n,unit:units[source]).converted(to:units[target]).value
        return value.formatted(.number.precision(.significantDigits(1...9))) + " " + units[target].symbol
    }
    func picker(_ label:String,_ index:Binding<Int>) -> some View {
        Picker(label,selection:index) {
            ForEach(units.indices,id:\.self) { Text(units[$0].symbol).tag($0) }
        }.labelsHidden()
    }
    var body: some View {
        VStack(spacing:12) {
            Picker("Category",selection:Binding(get:{ group },set:{ source = 0; target = 1; group = $0 })) {
                Text("Length").tag(0)
                Text("Mass").tag(1)
                Text("Temp").tag(2)
            }.pickerStyle(.segmented).labelsHidden()
            TextField("Amount",text:$amount).controlSize(.large)
            HStack {
                picker("From",$source)
                Button("Swap units",systemImage:"arrow.left.arrow.right") {
                    let old = source
                    source = target
                    target = old
                }.labelStyle(.iconOnly).buttonStyle(.borderless)
                picker("To",$target)
            }
            Text(result).font(.title2.bold()).textSelection(.enabled).lineLimit(1).minimumScaleFactor(0.6)
        }.frame(maxHeight:.infinity)
    }
}
