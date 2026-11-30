import FirebaseAppCheck
import FirebaseCore

#if VISIONLENS_SOURCE_REVIEW && !DEBUG
#error("Source review is restricted to explicit Debug builds.")
#endif

final class VisionLensAttestFactory: NSObject, AppCheckProviderFactory {
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
#if DEBUG && VISIONLENS_SOURCE_REVIEW
        AppCheckDebugProviderFactory().createProvider(with: app)
#else
        AppAttestProvider(app: app)
#endif
    }
}
