//  SpeckBridge.swift  –  for a later version, not built yet.
//  Lets the game share the pet with a home-screen widget and keep a copy of the save in iCloud.
//  The game already calls this ("SpeckBridge") whenever it's there, and quietly skips it when it isn't.
//
//  To switch it on (see README.md in this folder):
//   1. copy this file into ios/App/App/ and add it to the App target
//   2. in ios/App/App/Base.lproj/Main.storyboard change
//        customClass="CAPBridgeViewController" customModule="Capacitor"
//      to
//        customClass="SpeckViewController" customModule="App" customModuleProvider="target"
//   3. give the App target the App Groups (group.com.niteshiftstudio.speck) and iCloud key-value storage capabilities

import Capacitor
import WidgetKit

let speckGroup = "group.com.niteshiftstudio.speck"

@objc(SpeckBridgePlugin)
public class SpeckBridgePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "SpeckBridgePlugin"
    public let jsName = "SpeckBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "update", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "restore", returnType: CAPPluginReturnPromise)
    ]

    @objc func update(_ call: CAPPluginCall) {
        if let d = UserDefaults(suiteName: speckGroup) {
            d.set(call.getString("name") ?? "Speck", forKey: "name")
            d.set(call.getDouble("born") ?? 0, forKey: "born")
            d.set(call.getDouble("last") ?? 0, forKey: "last")
            d.set(call.getDouble("full") ?? 0, forKey: "full")
            d.set(call.getDouble("happy") ?? 0, forKey: "happy")
            d.set(call.getInt("tokens") ?? 0, forKey: "tokens")
            d.set(call.getBool("done") ?? false, forKey: "done")
            d.set(call.getInt("lifeDays") ?? 28, forKey: "lifeDays")
            d.set(call.getInt("stages") ?? 12, forKey: "stages")
            d.set(call.getDouble("fullPerHour") ?? 3.6, forKey: "fullPerHour")
            if let sprite = call.getString("sprite"), let comma = sprite.firstIndex(of: ","),
               let png = Data(base64Encoded: String(sprite[sprite.index(after: comma)...])) {
                d.set(png, forKey: "sprite")
            }
        }
        if let save = call.getString("save") {
            NSUbiquitousKeyValueStore.default.set(save, forKey: "speck.save.v1")
            NSUbiquitousKeyValueStore.default.synchronize()
        }
        WidgetCenter.shared.reloadAllTimelines()
        call.resolve()
    }

    @objc func restore(_ call: CAPPluginCall) {
        NSUbiquitousKeyValueStore.default.synchronize()
        call.resolve(["save": NSUbiquitousKeyValueStore.default.string(forKey: "speck.save.v1") ?? ""])
    }
}

class SpeckViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(SpeckBridgePlugin())
    }
}
