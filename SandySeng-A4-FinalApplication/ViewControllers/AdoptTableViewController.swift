//
//  AdoptTableViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 16/5/2022.
//

import UIKit
import FirebaseStorage
import CoreLocation

class AdoptTableViewController: UITableViewController, DatabaseListener, MoreInformationProtocol, ToChatMessageProtocol, MapProtocol, UIPopoverPresentationControllerDelegate, UISearchResultsUpdating {
    let SECTION_PET = 0
    let CELL_PET = "petCell"
    
    var allPets: [Pet] = []
    var filteredPets: [Pet] = []
    
    var listenerType = ListenerType.pets
    weak var databaseController: DatabaseProtocol?
    
    let SEGUE_FILTER = "filterSegue"
    let SEGUE_MAP = "MapSegue"
    let SEGUE_MORE_INFO = "MoreInfoSegue"
    let SEGUE_CHANNEL = "channelSegue"
    var currentSender: Sender?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        // UISearchController
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Pet Breeds"
        navigationItem.searchController = searchController
        definesPresentationContext = true
        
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
    
    // MARK: - UISearchResultsUpdating protocol
    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text?.lowercased() else {
            return
        }
        guard let distance = databaseController?.filterDistance, let type = databaseController?.filterType, let gender = databaseController?.filterGender, let age = databaseController?.filterAge else {
            print("An error occurred when trying to retrieve filter data - [in AdoptTableViewController]")
            return
        }
        
        // filtering pets by which filter options were selected
        filteredPets = allPets.filter({ (pet: Pet) -> Bool in
            // initialised as true
            var scopeMatch = true
            // if option "Any" is selected in segmented control, skip to next filter option
            if type > 0 {
                // if option "Any" not selected, check if selected option matches pet type
                let typeValue = type - 1
                scopeMatch = (pet.type == typeValue)
            }
            if gender > 0 && scopeMatch == true {
                // if option "Any" not selected, check if selected option matches pet gender
                let genderValue = gender - 1
                scopeMatch = (pet.gender == genderValue)
            }
            if age > 0 && scopeMatch == true {
                // if option "Any" not selected, check if selected option matches pet age
                let ageValue = age - 1
                scopeMatch = (pet.age == ageValue)
            }
            // if scopeMatch is still true, check if pet matches distance requirements
            if scopeMatch == true {
                if let userLat = databaseController?.coordinatesLat, let userLon = databaseController?.coordinatesLon, let petLat = pet.coordinatesLat, let petLon = pet.coordinatesLon {
                    let userLocation = CLLocation(latitude: userLat, longitude: userLon)
                    let petLocation = CLLocation(latitude: petLat, longitude: petLon)
                    let calculatedDistance = (userLocation.distance(from: petLocation)) / 1000 // in km
                    scopeMatch = (calculatedDistance <= Double(distance))
                }
            }
            
            // if user has inputted search text, check if text matches pet breed
            if searchText.count > 0 {
                return (scopeMatch && pet.breed?.lowercased().contains(searchText) ?? false)
            }
            // otherwise, just return scopeMatch
            else {
                return scopeMatch
            }
        })
        tableView.reloadData()
    }
    

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredPets.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CELL_PET, for: indexPath) as! AdoptTableViewCell
        cell.selectionStyle = .none
        let pet = filteredPets[indexPath.row]
        // setting up data for MoreInfo screen
        cell.pet = pet
        cell.moreInfoDelegate = self
        // setting up toChatMessageDelegate
        cell.toChatMessageDelegate = self
        // setting up mapDelegate
        cell.mapDelegate = self
        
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
        allPets = pets
        filteredPets = allPets
        updateSearchResults(for: navigationItem.searchController!)
    }

    func onUserChange(change: DatabaseChange, userPets: [Pet]) {
        // do nothing
    }
    
    func onUserChangeFavourited(change: DatabaseChange, userFavourited: [Pet]) {
        // do nothing
    }
    
    func onUserChangeChannels(change: DatabaseChange, channels: [Channel], currentSender: Sender) {
        self.currentSender = currentSender
    }
    
    // MARK: - MoreInformationProtocol methods
    func setupPetInformation(pet: Pet) {
        performSegue(withIdentifier: SEGUE_MORE_INFO, sender: pet)
    }
    
    // MARK: - ToChatMessageProtocol methods
    func toChatMessage(channel: Channel) {
        performSegue(withIdentifier: SEGUE_CHANNEL, sender: channel)
    }
    
    // MARK: - MapProtocol methods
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
        if segue.identifier == SEGUE_FILTER {
            /* Source: https://www.youtube.com/watch?v=uT4iGwLk0io
             *         Popover view controller for filter options
             *         Same as original source code
             */
            let popoverViewController = segue.destination
            popoverViewController.popoverPresentationController?.delegate = self
        }
    }
    
    // presentation style for Filter screen
    /* Source: https://www.youtube.com/watch?v=uT4iGwLk0io
     *         Popover view controller for filter options
     *         Same as original source code
     */
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return UIModalPresentationStyle.none
    }
    
}
