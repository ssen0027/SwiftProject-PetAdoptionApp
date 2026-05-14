//
//  MoreInformationViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 16/5/2022.
//

import UIKit
import FirebaseStorage
import FirebaseFirestore
import FirebaseAuth
import CoreLocation

class MoreInformationViewController: UIViewController {
    var pet: Pet?
    weak var databaseController: DatabaseProtocol?
    
    let SEGUE_MAP = "MapSegue"
    let SEGUE_CHANNEL = "channelSegue"
    var currentSender: Sender?

    @IBOutlet weak var petImageView: UIImageView!
    @IBOutlet weak var petNameLabel: UILabel!
    @IBOutlet weak var petBreedLabel: UILabel!
    @IBOutlet weak var distanceLabel: UILabel!
    @IBOutlet weak var infoSegmentedControl: UISegmentedControl!
    @IBOutlet weak var moreInformationLabel: UILabel!
    
    @IBOutlet weak var favouritedButton: UIButton!
    
    @IBAction func favouritedButton(_ sender: Any) {
        guard let pet = pet else {
            print("An error occurred unwrapping pet for more information screen")
            return
        }
        // to favourite pet
        if databaseController!.isFavourited(pet: pet, user: databaseController!.defaultUser) == false {
            // change favourite button icon to heart.filled
            favouritedButton.setImage(UIImage(systemName: "heart.fill"), for: .normal)
            // adding pet to user's favourited list
            let petAdded = databaseController?.addPetToFavourited(pet: pet, user: databaseController!.defaultUser) ?? false
            if petAdded {
                return
            }
            else {
                print("An error occurred when trying to add pet to user's favourited list")
            }
        }
        // to un-favourite pet
        else if databaseController!.isFavourited(pet: pet, user: databaseController!.defaultUser) == true {
            // change favourite button back to unfilled heart
            favouritedButton.setImage(UIImage(systemName: "heart"), for: .normal)
            // remove pet from user's favourited list
            databaseController?.removePetFromFavourited(pet: pet, user: databaseController!.defaultUser)
            return
        }
    }
    
    @IBAction func messageButton(_ sender: Any) {
        let database = Firestore.firestore()
        
        guard let ownerID = pet?.ownerId, let currentUserID = Auth.auth().currentUser?.uid else {
            print("An error occurred when trying to retrieve pet owner id")
            return
        }
        // getting pet owner's name
        let ownerRef = database.document("users/\(ownerID)")
        ownerRef.getDocument(completion: { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print(error as Any)
                return
            }
            guard let ownerName = data["name"] else {
                return
            }
            // getting current user's name
            let userRef = database.document("users/\(currentUserID)")
            userRef.getDocument(completion: { snapshot, error in
                guard let data = snapshot?.data(), error == nil else {
                    print(error as Any)
                    return
                }
                guard let userName = data["name"] else {
                    return
                }
                
                // setting up channel info
                let channelName = "[\(userName)] \(ownerName)"
                guard let petName = self.pet?.name, let petBreed = self.pet?.breed else {
                    return
                }
                let petNameString = "\(petName) / \(petBreed)"
                
                // storing channel in database
                let channelRef = database.collection("channels").document()
                let documentID = channelRef.documentID
                database.collection("channels").document(documentID).setData(["name": channelName, "petName": petNameString, "petImage": self.pet?.image as Any, "petOwnerId": ownerID, "userId": currentUserID])
                
                // storing channelRef in pet owner's channel array
                ownerRef.updateData(["channels" : FieldValue.arrayUnion([channelRef])])
                // storing channelRef in current user's channel array
                let currentUserRef = database.document("users/\(currentUserID)")
                currentUserRef.updateData(["channels" : FieldValue.arrayUnion([channelRef])])
                
                // seguing to chat messaging screen using delegate
                let newChannel = Channel(id: documentID, name: channelName, petName: petNameString, petImage: (self.pet?.image)!, petOwnerId: ownerID, userId: currentUserID)
                self.currentSender = self.databaseController?.currentSender
                self.performSegue(withIdentifier: self.SEGUE_CHANNEL, sender: newChannel)
            })
        })
    }
    
    @IBAction func mapButton(_ sender: Any) {
        performSegue(withIdentifier: SEGUE_MAP, sender: pet)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        guard let pet = pet else {
            print("An error occurred unwrapping pet for more information screen")
            return
        }
        guard let name = pet.name, let breed = pet.breed, let moreInfo = pet.moreInformation, let type = pet.type, let gender = pet.gender, let age = pet.age else {
            print("An error occurred unwrapping pet information for more info screen")
            return
        }
        // setting label text information
        petNameLabel.text = name
        petBreedLabel.text = breed
        moreInformationLabel.text = moreInfo
        
        // getting and setting image
        /* Source: https://www.youtube.com/watch?v=YgjYVbg1oiA&t=1983s
         *         Downloading image data from Firebase storage/ database
         *         Same as original source code
         */
        let storageRef = Storage.storage().reference()
        let fileRef = storageRef.child(pet.image!)
        fileRef.getData(maxSize: 5 * 1024 * 1024, completion: { data, error in
            // checking for errors
            if error == nil && data != nil {
                self.petImageView.image = UIImage(data: data!)
            }
        })
        
        // setting info in the segmented control (and segmented control configuration)
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.black], for: .normal)
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.font: UIFont.systemFont(ofSize: 15)], for: .normal)
        
        // type segment (dog, cat, other)
        if type == 0 {
            infoSegmentedControl.setTitle("Dog", forSegmentAt: 0)
        }
        else if type == 1 {
            infoSegmentedControl.setTitle("Cat", forSegmentAt: 0)
        }
        else if type == 2 {
            infoSegmentedControl.setTitle("Other", forSegmentAt: 0)
        }
        // gender segment (male, female, unsure)
        if gender == 0 {
            infoSegmentedControl.setTitle("Male", forSegmentAt: 1)
        }
        else if gender == 1 {
            infoSegmentedControl.setTitle("Female", forSegmentAt: 1)
        }
        else if gender == 2 {
            infoSegmentedControl.setTitle("Unsure", forSegmentAt: 1)
        }
        // age segment (young, old)
        if age == 0 {
            infoSegmentedControl.setTitle("Young", forSegmentAt: 2)
        }
        else if age == 1 {
            infoSegmentedControl.setTitle("Old", forSegmentAt: 2)
        }
        
        // setting up favourited button
        // if pet is favourited
        if databaseController!.isFavourited(pet: pet, user: databaseController!.defaultUser) == true {
            // change favourite button icon to heart.filled
            favouritedButton.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        }
        // if pet is not favourited
        else if databaseController!.isFavourited(pet: pet, user: databaseController!.defaultUser) == false {
            // change favourite button to unfilled heart
            favouritedButton.setImage(UIImage(systemName: "heart"), for: .normal)
        }
        
        // calculating and setting up distance info
        if let userLat = databaseController?.coordinatesLat, let userLon = databaseController?.coordinatesLon, let petLat = pet.coordinatesLat, let petLon = pet.coordinatesLon {
            let userLocation = CLLocation(latitude: userLat, longitude: userLon)
            let petLocation = CLLocation(latitude: petLat, longitude: petLon)
            let distance = (userLocation.distance(from: petLocation)) / 1000 // in km
            distanceLabel.text = "Distance: \(String(format: "%.2f", distance)) km"
        }
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == SEGUE_CHANNEL {
            let channel = sender as! Channel
            let destinationVC = segue.destination as! ChatMessagesViewController
            destinationVC.sender = currentSender
            destinationVC.currentChannel = channel
        }
        if segue.identifier == SEGUE_MAP {
            let destination = segue.destination as! MapViewController
            destination.pet = sender as? Pet
        }
    }

}
