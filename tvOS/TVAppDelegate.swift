import UIKit
import GameController

final class TVAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let controller = GCEventViewController()
        controller.controllerUserInteractionEnabled = false
        let view = GameView(frame:.zero)
        controller.view = view
        let window = UIWindow(frame:UIScreen.main.bounds)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        view.startGame()
        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
        (window?.rootViewController?.view as? GameView)?.cancelLeaveHolds()
    }
}
