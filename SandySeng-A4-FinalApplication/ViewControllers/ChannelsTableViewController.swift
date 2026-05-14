//
//  ChannelsTableViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 10/5/2022.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage

class ChannelsTableViewController: UITableViewController, DatabaseListener {
    let SECTION_INFO = 0
    let SECTION_CHANNEL = 1
    let CELL_INFO = "infoCell"
    let CELL_CHANNEL = "channelCell"
    let SEGUE_CHANNEL = "channelSegue"
    var currentSender: Sender?
    var channels = [Channel]()
    
    let database = Firestore.firestore()
    weak var databaseController: DatabaseProtocol?
    var listenerType = ListenerType.channels
     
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
        if section == SECTION_CHANNEL {
            return channels.count
        }
        return 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == SECTION_CHANNEL {
            let cell = tableView.dequeueReusableCell(withIdentifier: CELL_CHANNEL, for: indexPath) as! ChannelsTableViewCell
            let channel = channels[indexPath.row]
            // setting up cell info
            cell.channelNameLabel.text = channel.name
            cell.petDetailLabel.text = channel.petName
            // getting and setting image
            /* Source: https://www.youtube.com/watch?v=YgjYVbg1oiA&t=1983s
             *         Downloading image data from Firebase storage/ database
             *         Same as original source code
             */
            let storageRef = Storage.storage().reference()
            let fileRef = storageRef.child(channel.petImage)
            fileRef.getData(maxSize: 5 * 256 * 256, completion: { data, error in
                // checking for errors
                if error == nil && data != nil {
                    cell.channelImageView.image = UIImage(data: data!)
                }
            })
            return cell
        }
        else {
            let infoCell = tableView.dequeueReusableCell(withIdentifier: CELL_INFO, for: indexPath)
            var content = infoCell.defaultContentConfiguration()
            content.textProperties.color = UIColor.darkGray // changing text colour
            if channels.isEmpty {
                content.text = "You currently do not have any chats open."
            }
            else {
                content.text = "Your opened chats:"
            }
            infoCell.contentConfiguration = content
            return infoCell
        }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let channel = channels[indexPath.row]
        performSegue(withIdentifier: SEGUE_CHANNEL, sender: channel)
    }

    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if indexPath.section == SECTION_CHANNEL {
            return true
        }
        else {
            return false
        }
    }

    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete && indexPath.section == SECTION_CHANNEL {
            let channel = channels[indexPath.row]
            // remove channel from current user and pet owner user, and delete from database
            databaseController?.removeChannelFromUser(channel: channel, userID: channel.userId)
            databaseController?.removeChannelFromUser(channel: channel, userID: channel.petOwnerId)
            databaseController?.deleteChannel(channel: channel)
            // remove from tableView
            channels.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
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
    func onUserChange(change: DatabaseChange, userPets: [Pet]) {
        // do nothing
    }
    
    func onAllPetsChange(change: DatabaseChange, pets: [Pet]) {
        // do nothing
    }
    
    func onUserChangeFavourited(change: DatabaseChange, userFavourited: [Pet]) {
        // do nothing
    }
    
    func onUserChangeChannels(change: DatabaseChange, channels: [Channel], currentSender: Sender) {
        self.currentSender = currentSender
        self.channels = channels
        tableView.reloadData()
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
    }

}
