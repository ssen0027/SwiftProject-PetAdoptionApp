//
//  ProfileViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 27/4/2022.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class ProfileViewController: UIViewController {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var phoneNumberLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var passwordLabel: UILabel!
    
    @IBAction func signoutButton(_ sender: Any) {
        do {
            // attempts to sign user out
            /* Source: https://www.youtube.com/watch?v=ife5YK-Keng&t=476s
             *         Firebase authentication, and login and signout
             *         No changes to original source
             */
            try FirebaseAuth.Auth.auth().signOut()
            // if successful, pop current view and segue to SignIn screen
            /* Source: ​​https://fluffy.es/how-to-transition-from-login-screen-to-tab-bar-controller/
             *         For tab bar stuff/ changing the root view controller.
             *         Changed identifier and controller names.
             */
            navigationController?.popViewController(animated: false)
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let mainTabBarController = storyboard.instantiateViewController(identifier: "NavigationController")
            (UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate)?.changeRootViewController(mainTabBarController)
        }
        catch {
            print("An error occurred - [Signing Out]")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // retrieving and displaying user's profile information
        let database = Firestore.firestore()
        guard let userID = Auth.auth().currentUser?.uid else {
            return
        }
        let docRef = database.document("users/\(userID)")
        docRef.getDocument(completion: { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print("An error occurred - [Retrieving user data]")
                return
            }
            // displaying info
            guard let name = data["name"], let phoneNumber = data["phoneNumber"], let email = Auth.auth().currentUser?.email else {
                return
            }
            self.nameLabel.text = name as? String
            self.phoneNumberLabel.text = phoneNumber as? String
            self.emailLabel.text = email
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
