// Macht QR-Codes als SVG, nur mit Bordmitteln von macOS.
//   swift werkzeug/qr_code.swift machen <Adresse> <datei.svg>
//   swift werkzeug/qr_code.swift lesen <bild.png>
import CoreImage
import Foundation

let a = CommandLine.arguments
let ctx = CIContext()
if a[1] == "machen" {
    let f = CIFilter(name: "CIQRCodeGenerator")!
    f.setValue(a[2].data(using: .utf8)!, forKey: "inputMessage")
    f.setValue("Q", forKey: "inputCorrectionLevel")
    let bild = f.outputImage!, n = Int(bild.extent.width), h = Int(bild.extent.height)
    var px = [UInt8](repeating: 0, count: n * h * 4)
    ctx.render(bild, toBitmap: &px, rowBytes: n * 4, bounds: bild.extent, format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())
    var weg = ""
    for y in 0..<h { for x in 0..<n where px[(y * n + x) * 4] < 128 { weg += "M\(x + 3) \(y + 3)h1v1h-1z" } }
    let g = n + 6      // Rundherum bleibt ein heller Rand, sonst finden Kameras den Code schlecht
    try! "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 \(g) \(g)\" shape-rendering=\"crispEdges\"><path fill=\"#fff\" d=\"M0 0h\(g)v\(g)H0z\"/><path fill=\"#12341c\" d=\"\(weg)\"/></svg>\n".write(toFile: a[3], atomically: true, encoding: .utf8)
} else {
    let d = CIDetector(ofType: CIDetectorTypeQRCode, context: ctx, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])!
    for m in d.features(in: CIImage(contentsOf: URL(fileURLWithPath: a[2]))!) { print((m as! CIQRCodeFeature).messageString ?? "?") }
}
