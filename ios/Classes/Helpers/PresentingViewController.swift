//
//  PresentingViewController.swift
//  onfido_sdk
//
//  Created by Javad Boroujeni on 17/10/2026.
//

import Foundation
import UIKit

/// Returns the top-most view controller to present the Onfido flow from.
/// In add-to-app setups the key window's root is the host app's view controller,
/// not a `FlutterViewController`, so no cast to a specific type is made here.
func getPresentingViewController() -> UIViewController? {
    var window: UIWindow?
    if #available(iOS 13.0, *) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScenes = scenes.filter { $0.activationState == .foregroundActive }
        window = (activeScenes + scenes)
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    } else {
        window = UIApplication.shared.windows.first { $0.isKeyWindow }
    }

    var viewController = window?.rootViewController
    // Alerts and view controllers being dismissed cannot host a new presentation.
    while let presented = viewController?.presentedViewController,
          !presented.isBeingDismissed,
          !(presented is UIAlertController) {
        viewController = presented
    }
    return viewController
}
