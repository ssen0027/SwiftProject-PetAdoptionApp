//
//  RehomeNewPetViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 3/5/2022.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

class RehomeNewPetViewController: UIViewController {
    var imageHasBeenAdded = false
    let database = Firestore.firestore()
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var typeSegmentedControl: UISegmentedControl!
    @IBOutlet weak var genderSegmentedControl: UISegmentedControl!
    @IBOutlet weak var ageSegmentedControl: UISegmentedControl!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var breedTextField: UITextField!
    @IBOutlet weak var moreInformationTextField: UITextField!
    
    @IBAction func uploadImageButton(_ sender: Any) {
        /* Source: https://www.youtube.com/watch?v=yggOGEzueFk&t=445s
         *         Allowing user to select photos from their photo library
         *         Same as original source code
         */
        let vc = UIImagePickerController()
        vc.sourceType = .photoLibrary
        vc.delegate = self
        vc.allowsEditing = true
        present(vc, animated: true)
    }
    
    @IBAction func saveChangesButton(_ sender: Any) {
        // checking if text fields are empty
        guard let name = nameTextField.text, let breed = breedTextField.text, let moreInfo = moreInformationTextField.text, let type = PetType(rawValue: typeSegmentedControl.selectedSegmentIndex), let gender = Gender(rawValue: genderSegmentedControl.selectedSegmentIndex), let age = Age(rawValue: ageSegmentedControl.selectedSegmentIndex) else {
            return
        }
        if name.isEmpty || breed.isEmpty || moreInfo.isEmpty || imageHasBeenAdded == false {
            var errorMsg = "Please ensure all fields are filled:"
            if name.isEmpty {
                errorMsg += "\n- Must provide a name"
            }
            if breed.isEmpty {
                errorMsg += "\n- Must provide a pet breed"
            }
            if moreInfo.isEmpty {
                errorMsg += "\n- Must provide something in the More Information field"
            }
            if imageHasBeenAdded == false {
                errorMsg += "\n- Must provide an uploaded image"
            }
            displayMessage(title: "Not all fields filled", message: errorMsg)
            return
        }
        // setting up image to be stored in database
        /* Source: https://www.youtube.com/watch?v=YgjYVbg1oiA&t=1983s
         *         Uploading/ storing image data to Firebase storage and database
         *         Same as original source code
         */
        let storageRef = Storage.storage().reference()
        let imageData = imageView.image!.jpegData(compressionQuality: 0.8)
        guard imageData != nil else {
            print("An error occurred when converting image to data")
            return
        }
        let imagePath = "images/\(UUID().uuidString).jpg"
        let fileRef = storageRef.child(imagePath)
        _ = fileRef.putData(imageData!, metadata: nil) {
            metadata, error in
            // checking for errors
            if error != nil && metadata == nil {
                print("An error occurred when uploading image data to storage")
                return
            }
        }
        
        // setting up coordinates to be stored in database
        guard let lat = databaseController?.coordinatesLat, let lon = databaseController?.coordinatesLon else {
            print("An error occurred when trying to retrieve user coordinates from databaseController")
            return
        }
        
        // adding new pet to database
        guard let pet = databaseController?.addPet(name: name, breed: breed, type: type, gender: gender, age: age, moreInformation: moreInfo, image: imagePath, coordinatesLat: lat, coordinatesLon: lon) else {
            return
        }
        let petAdded = databaseController?.addPetToUser(pet: pet, user: databaseController!.defaultUser) ?? false
        if petAdded {
            navigationController?.popViewController(animated: true)
            return
        }
        else {
            print("Something went wrong when trying to add new rehome pet.")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // segmented control colour setup
        /* Source: https://stackoverflow.com/questions/42667744/swift-how-to-set-default-text-color-for-uisegmentedcontrol
         *         Changing segment control colour
         *         Changed colour chosen
         */
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.systemIndigo], for: .normal)
        
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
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

extension RehomeNewPetViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    /* Source: https://www.youtube.com/watch?v=yggOGEzueFk&t=445s
     *         Allowing user to select photos from their photo library
     *         Same as original source code
     */
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[UIImagePickerController.InfoKey(rawValue: "UIImagePickerControllerEditedImage")] as? UIImage {
            imageView.image = image
        }
        picker.dismiss(animated: true, completion: nil)
        
        imageHasBeenAdded = true
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
}
