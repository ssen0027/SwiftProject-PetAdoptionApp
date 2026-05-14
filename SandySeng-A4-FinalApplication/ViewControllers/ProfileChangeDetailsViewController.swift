//
//  ProfileChangeDetailsViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 27/4/2022.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class ProfileChangeDetailsViewController: UIViewController {
    var name: String?
    var phoneNumber: String?
    var email: String?
    let PASSWORD_PLACEHOLDER = "************"
    let database = Firestore.firestore()
    
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var phoneNumberTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    @IBAction func saveDetailsButton(_ sender: Any) {
        // checking if all fields are filled and valid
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
        
        // updating details
        guard let userID = Auth.auth().currentUser?.uid else {
            return
        }
        if name != self.name || phoneNumber != self.phoneNumber {
            database.collection("users").document(userID).updateData(["name": name, "phoneNumber": phoneNumber], completion: { err in
                // if error occurs with updating data
                if err != nil {
                    print("An error occurred - [Updating user's name and phone number]")
                }
            })
        }
        if email != self.email {
            Auth.auth().currentUser?.updateEmail(to: email) { error in
                if let error = error {
                    print(error)
                }
            }
        }
        if password != self.PASSWORD_PLACEHOLDER {
            Auth.auth().currentUser?.updatePassword(to: password) { error in
                if let error = error {
                    print(error)
                }
            }
        }
        // pop views
        navigationController?.popToRootViewController(animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // retrieving and displaying user's profile information from database
        guard let userID = Auth.auth().currentUser?.uid else {
            return
        }
        let docRef = database.document("users/\(userID)")
        docRef.getDocument(completion: { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print("An error occurred - [Retrieving user data]")
                return
            }
            guard let name = data["name"], let phoneNumber = data["phoneNumber"], let email = Auth.auth().currentUser?.email else {
                return
            }
            // initialising variables
            self.name = name as? String
            self.phoneNumber = phoneNumber as? String
            self.email = email
            
            // displaying info
            self.nameTextField.text = self.name
            self.phoneNumberTextField.text = self.phoneNumber
            self.emailTextField.text = self.email
            self.passwordTextField.text = self.PASSWORD_PLACEHOLDER
        })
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
