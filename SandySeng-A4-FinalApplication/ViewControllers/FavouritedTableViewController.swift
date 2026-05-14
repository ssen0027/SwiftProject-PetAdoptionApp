//
//  FavouritedTableViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 17/5/2022.
//

import UIKit
import FirebaseStorage
import CoreLocation

class FavouritedTableViewController: UITableViewController, DatabaseListener, MoreInformationProtocol, ToChatMessageProtocol, MapProtocol {
    let SECTION_INFO = 0
    let SECTION_PET = 1
    let CELL_INFO = "infoCell"
    let CELL_PET = "petCell"
    
    var favouritedPets: [Pet] = []
    
    var listenerType = ListenerType.favourited
    weak var databaseController: DatabaseProtocol?
    
    let SEGUE_MAP = "MapSegue2"
    let SEGUE_MORE_INFO = "MoreInfoSegue2"
    let SEGUE_CHANNEL = "channelSegue2"
    var currentSender: Sender?

    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        databaseController?.addListener(listener: self)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        databaseController?.removeListener(listener: self)
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == SECTION_PET {
            return favouritedPets.count
        }
        return 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == SECTION_PET {
            let cell = tableView.dequeueReusableCell(withIdentifier: CELL_PET, for: indexPath) as! AdoptTableViewCell
            cell.selectionStyle = .none
            let pet = favouritedPets[indexPath.row]
            // setting up for more info screen
            cell.pet = pet
            cell.moreInfoDelegate = self
            // setting up toChatMessageDelegate
            cell.toChatMessageDelegate = self
            // setting up mapDelegate
            cell.mapDelegate = self
            
            // getting image
            /* Source: https://www.youtube.com/watch?v=YgjYVbg1oiA&t=1983s
             *         Downloading image data from Firebase storage/ database
             *         Same as original source code
             */
            let storageRef = Storage.storage().reference()
            let fileRef = storageRef.child(pet.image!)
            fileRef.getData(maxSize: 5 * 1024 * 1024, completion: { data, error in
                // checking for errors
                if error == nil && data != nil {
                    cell.petImageView.image = UIImage(data: data!)
                }
            })
            
            // setting other pet information
            cell.petNameLabel.text = pet.name
            cell.petBreedLabel.text = pet.breed
            
            // setting up favourited button
            if databaseController!.isFavourited(pet: pet, user: databaseController!.defaultUser) {
                cell.favouritedButton.setImage(UIImage(systemName: "heart.fill"), for: .normal)
            }
            else {
                cell.favouritedButton.setImage(UIImage(systemName: "heart"), for: .normal)
            }
            
            // calculating and setting up distance info
            if let userLat = databaseController?.coordinatesLat, let userLon = databaseController?.coordinatesLon, let petLat = pet.coordinatesLat, let petLon = pet.coordinatesLon {
                let userLocation = CLLocation(latitude: userLat, longitude: userLon)
                let petLocation = CLLocation(latitude: petLat, longitude: petLon)
                let distance = (userLocation.distance(from: petLocation)) / 1000 // in km
                cell.distanceLabel.text = "Distance: \(String(format: "%.2f", distance)) km"
            }
            
            return cell
        }
        else {
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)
            var content = infoCell.defaultContentConfiguration()
            content.textProperties.color = UIColor.darkGray // changing text colour
            if favouritedPets.isEmpty {
                content.text = "You have not favourited any pets yet."
            }
            else {
                content.text = "Your favourited pets:"
            }
            infoCell.contentConfiguration = content
            return infoCell
        }
    }

    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return false
    }

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */
    
    // MARK: - DatabaseListener Protocol methods

    func onAllPetsChange(change: DatabaseChange, pets: [Pet]) {
        // do nothing
    }

    func onUserChange(change: DatabaseChange, userPets: [Pet]) {
        // do nothing
    }
    
    func onUserChangeFavourited(change: DatabaseChange, userFavourited: [Pet]) {
        favouritedPets = userFavourited
        tableView.reloadData()
    }
    
    func onUserChangeChannels(change: DatabaseChange, channels: [Channel], currentSender: Sender) {
        self.currentSender = currentSender
    }
    
    // MARK: - MoreInformationProtocol Protocol methods
    func setupPetInformation(pet: Pet) {
        performSegue(withIdentifier: SEGUE_MORE_INFO, sender: pet)
    }
    
    // MARK: - ToChatMessageProtocol Protocol methods
    func toChatMessage(channel: Channel) {
        performSegue(withIdentifier: SEGUE_CHANNEL, sender: channel)
    }
    
    // MARK: - MapProtocol Protocol methods
    func passPetInformation(pet: Pet) {
        performSegue(withIdentifier: SEGUE_MAP, sender: pet)
    }

    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == SEGUE_MORE_INFO {
            let destination = segue.destination as! MoreInformationViewController
            destination.pet = sender as? Pet
        }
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
