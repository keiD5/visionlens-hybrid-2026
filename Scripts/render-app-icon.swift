import AppKit

let edge = 1024
let context = CGContext(data: nil, width: edge, height: edge, bitsPerComponent: 8,
                        bytesPerRow: edge * 4, space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.setFillColor(CGColor(red: 0.035, green: 0.07, blue: 0.09, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: edge, height: edge))
context.setStrokeColor(CGColor(red: 0, green: 0.84, blue: 0.72, alpha: 1))
context.setLineWidth(64)
context.setLineCap(.round)
context.setLineJoin(.round)
let corners: [[CGPoint]] = [
    [CGPoint(x: 210,y: 645),CGPoint(x: 210,y: 814),CGPoint(x: 379,y: 814)],
    [CGPoint(x: 645,y: 814),CGPoint(x: 814,y: 814),CGPoint(x: 814,y: 645)],
    [CGPoint(x: 814,y: 379),CGPoint(x: 814,y: 210),CGPoint(x: 645,y: 210)],
    [CGPoint(x: 379,y: 210),CGPoint(x: 210,y: 210),CGPoint(x: 210,y: 379)]
]
for points in corners {
    context.addLines(between: points)
    context.strokePath()
}
context.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
context.setLineWidth(66)
context.addLines(between: [CGPoint(x: 362,y: 583),CGPoint(x: 485,y: 414),CGPoint(x: 679,y: 655)])
context.strokePath()
let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
try bitmap.representation(using: .png, properties: [:])!
    .write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
