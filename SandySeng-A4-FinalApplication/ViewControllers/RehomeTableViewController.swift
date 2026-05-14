//
//  RehomeTableViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 3/5/2022.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class RehomeTableViewController: UITableViewController, DatabaseListener {
    let SECTION_INFO = 0
    let SECTION_PET = 1
    let CELL_INFO = "infoCell"
    let CELL_PET = "petCell"
    var allRehomePets: [Pet] = []
    let database = Firestore.firestore()
    var listenerType = ListenerType.user
    weak var databaseController: DatabaseProtocol?
    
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
            return allRehomePets.count
        }
        return 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == SECTION_PET {
            // setting up cell information for SECTION_PET
            let petCell = tableView.dequeueReusableCell(withIdentifier: CELL_PET, for: indexPath)
            let pet = allRehomePets[indexPath.row]
            petCell.textLabel?.text = pet.name
            petCell.detailTextLabel?.text = pet.breed
            // customising layout/ text font
            petCell.textLabel?.font = UIFont.boldSystemFont(ofSize: 16)
            return petCell
        }
        else {
            // setting up info cells
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)
            var content = infoCell.defaultContentConfiguration()
            content.textProperties.color = UIColor.darkGray // changing text colour
            if allRehomePets.isEmpty {
                content.text = "Tap + to put a pet up for adoption."
            }
            else {
                content.text = "Your pets currently waiting to be rehomed:"
            }
            infoCell.contentConfiguration = content
            return infoCell
        }
    }

    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if indexPath.section == SECTION_PET {
            return true
        }
        else {
            return false
        }
    }

    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete && indexPath.section == SECTION_PET {
            databaseController?.removePetFromUser(pet:
                allRehomePets[indexPath.row], user: databaseController!.defaultUser)
            let pet = allRehomePets[indexPath.row]
            databaseController?.deletePet(pet: pet)
        }
    }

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
        allRehomePets = userPets
        tableView.reloadData()
    }
    
    func onUserChangeFavourited(change: DatabaseChange, userFavourited: [Pet]) {
        // do nothing
    }
    
    func onUserChangeChannels(change: DatabaseChange, channels: [Channel], currentSender: Sender) {
        // do nothing
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        /*
        if segue.identifier == "createPetSegue" {
            let destination = segue.destination as! RehomeNewPetViewController
            destination.petDelegate = self
        }
         */
    }

}
