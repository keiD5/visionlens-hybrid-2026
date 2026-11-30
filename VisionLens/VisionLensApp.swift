import SwiftUI

@main
struct VisionLensApp: App {
    var body: some Scene {
        WindowGroup { CameraHost().ignoresSafeArea().preferredColorScheme(.dark) }
    }
}
struct CameraHost: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> CameraViewController { CameraViewController() }
    func updateUIViewController(_ controller: CameraViewController, context: Context) {}
}
