//
//  SigninViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 26/4/2022.
//

import UIKit
import FirebaseAuth
import FirebaseFirestoreSwift
import FirebaseFirestore

class SigninViewController: UIViewController {
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    @IBAction func loginButton(_ sender: Any) {
        // checking if text fields are valid
        guard let email = emailTextField.text, let password = passwordTextField.text else {
            return
        }
        if email.isEmpty || password.isEmpty {
            var errorMsg = "Please ensure all fields are filled:"
            if email.isEmpty {
                errorMsg += "\n- Must provide an email"
            }
            if password.isEmpty {
                errorMsg += "\n- Must provide a password"
            }
            displayMessage(title: "Not all fields filled", message: errorMsg)
            return
        }
        // attempting to sign in
        /* Source: https://www.youtube.com/watch?v=ife5YK-Keng&t=476s
         *         Firebase authentication, and login and signout
         *         Changed display message content
         */
        FirebaseAuth.Auth.auth().signIn(withEmail: email, password: password, completion: { result, error in
            // if sign in failed, print error message
            guard error == nil else {
                self.displayMessage(title: "Sign-in Failed", message: "Incorrect email or password, or the account does not exist.")
                return
            }
            // if sign in successful, call changeUser() from databaseController and...
            self.databaseController?.changeUser()
            // segue to Home screen
            /* Source: ​​https://fluffy.es/how-to-transition-from-login-screen-to-tab-bar-controller/
             *         For tab bar stuff/ changing the root view controller.
             *         Changed identifier and controller names.
             */
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let mainTabBarController = storyboard.instantiateViewController(identifier: "TabBarController")
            (UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate)?.changeRootViewController(mainTabBarController)
        })
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        // changes root view controller to Home screen if user is already logged in
        /* Source: ​​https://fluffy.es/how-to-transition-from-login-screen-to-tab-bar-controller/
         *         For tab bar stuff/ changing the root view controller.
         *         Changed identifier and controller names.
         */
        if FirebaseAuth.Auth.auth().currentUser != nil {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let mainTabBarController = storyboard.instantiateViewController(identifier: "TabBarController")
            (UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate)?.changeRootViewController(mainTabBarController)
        }
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
    }
    */

}
