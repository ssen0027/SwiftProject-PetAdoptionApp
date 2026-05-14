//
//  UIViewController-ssen0027.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 27/4/2022.
//

import Foundation
import UIKit

extension UIViewController {
    func displayMessage(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
        self.present(alertController, animated: true, completion: nil)
    }
}

