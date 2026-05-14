//
//  AdoptTableViewCell.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 16/5/2022.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class AdoptTableViewCell: UITableViewCell {
    var pet: Pet?
    var moreInfoDelegate: MoreInformationProtocol?
    var toChatMessageDelegate: ToChatMessageProtocol?
    var mapDelegate: MapProtocol?
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var petImageView: UIImageView!
    @IBOutlet weak var petNameLabel: UILabel!
    @IBOutlet weak var petBreedLabel: UILabel!
    @IBOutlet weak var distanceLabel: UILabel!
    @IBOutlet weak var favouritedButton: UIButton!
    
    // passes pet information to delegate for More Information screen
    @IBAction func moreInfoButton(_ sender: Any) {
        guard let pet = pet, let delegate = moreInfoDelegate else {
            print("An error occurred - [moreInfoDelegate]")
            return
        }
        delegate.setupPetInformation(pet: pet)
    }
    
    @IBAction func favouritedButton(_ sender: Any) {
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        guard let pet = pet else {
            print("An error occurred unwrapping pet in AdoptTableViewCell")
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
                self.toChatMessageDelegate?.toChatMessage(channel: newChannel)
            })
        })
    }
    
    // passes pet information to delegate for Map screen
    @IBAction func mapButton(_ sender: Any) {
        guard let pet = pet, let delegate = mapDelegate else {
            print("An error occurred - [mapDelegate]")
            return
        }
        delegate.passPetInformation(pet: pet)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

/* Source: https://stackoverflow.com/questions/26880526/performing-a-segue-from-a-button-within-a-custom-uitableviewcell
 *         Passing information using delegates and protocols
 *         Just used the source to get a better understanding
 */
// protocol with method to pass pet information and setup more information screen
protocol MoreInformationProtocol {
    func setupPetInformation(pet: Pet)
}

// protocol to segue to chat messaging screen when chat bubble button tapped
protocol ToChatMessageProtocol {
    func toChatMessage(channel: Channel)
}

// protocol with method to pass pet info to map screen
protocol MapProtocol {
    func passPetInformation(pet: Pet)
}
