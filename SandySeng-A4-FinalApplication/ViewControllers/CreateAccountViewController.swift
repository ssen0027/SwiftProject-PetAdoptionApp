//
//  CreateAccountViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 26/4/2022.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class CreateAccountViewController: UIViewController {
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var phoneNumberTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    @IBAction func signupButton(_ sender: Any) {
        // checking if all fields are filled/ valid
        guard let name = nameTextField.text, let phoneNumber = phoneNumberTextField.text, let email = emailTextField.text, let password = passwordTextField.text else {
            return
        }
        if name.isEmpty || phoneNumber.isEmpty || email.isEmpty || password.isEmpty {
            var errorMsg = "Please ensure all fields are filled:"
            if name.isEmpty {
                errorMsg += "\n- Must provide a name"
            }
            if phoneNumber.isEmpty {
                errorMsg += "\n- Must provide a phone number"
            }
            if email.isEmpty {
                errorMsg += "\n- Must provide an email"
            }
            if password.isEmpty {
                errorMsg += "\n- Must provide a password"
            }
            displayMessage(title: "Not all fields filled", message: errorMsg)
            return
        }
        // attempting to create account
        /* Source: https://www.youtube.com/watch?v=ife5YK-Keng&t=476s
         *         Firebase authentication, and login and signout
         *         Changed display message content
         */
        FirebaseAuth.Auth.auth().createUser(withEmail: email, password: password, completion: { result, error in
            // if account creation fails, display error message
            guard error == nil else {
                self.displayMessage(title: "Error", message: "Account creation failed.")
                return
            }
            // if account created successfully, store name and phone number
            let database = Firestore.firestore()
            database
                .collection("users")
                .document(result!.user.uid)
                .setData(["name": name, "phoneNumber": phoneNumber, "pets": [], "favourited": []], completion: { err in
                    // if error occurs with storing data
                    if err != nil {
                        print("An error occurred - [Storing user's name and phone number]")
                    }})
            // if account creation successful, segue to Home screen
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
        
        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
