import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Initialize NeuralScope engine
        let _ = NSNeuralScopeEngine.shared()
        
        return true
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Pause NeuralScope monitoring when app becomes inactive
        NSNeuralScopeEngine.shared().stopMonitoring()
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, etc.
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Start NeuralScope monitoring when app becomes active
        NSNeuralScopeEngine.shared().startMonitoring()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate.
    }
}