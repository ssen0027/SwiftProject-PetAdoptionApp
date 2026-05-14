//
//  DatabaseProtocol.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 27/4/2022.
//

import Foundation
import CoreLocation

enum DatabaseChange {
    case add
    case remove
    case update
}

enum ListenerType {
    case user
    case pets
    case all
    case favourited
    case channels
}

protocol DatabaseListener: AnyObject {
    var listenerType: ListenerType {get set}
    func onUserChange(change: DatabaseChange, userPets: [Pet])
    func onAllPetsChange(change: DatabaseChange, pets: [Pet])
    func onUserChangeFavourited(change: DatabaseChange, userFavourited: [Pet])
    func onUserChangeChannels(change: DatabaseChange, channels: [Channel], currentSender: Sender)
}

protocol DatabaseProtocol: AnyObject {
    // VARIABLES
    var defaultUser: User {get}
    // messages variable
    var currentSender: Sender {get}
    // map variables
    var coordinatesLat: CLLocationDegrees {get}
    var coordinatesLon: CLLocationDegrees {get}
    // filter search variables
    var filterDistance: Int {get set}
    var filterType: Int {get set}
    var filterGender: Int {get set}
    var filterAge: Int {get set}
    // cat fact API variable
    var catFact: String {get set}
        
    // METHODS
    func addUser(userName: String) -> User
    func deleteUser(user: User)
    func addPetToUser(pet: Pet, user: User) -> Bool
    func removePetFromUser(pet: Pet, user: User)

    func cleanup()
    
    func addListener(listener: DatabaseListener)
    func removeListener(listener: DatabaseListener)
    
    func addPet(name: String, breed: String, type: PetType, gender: Gender, age: Age, moreInformation: String, image: String, coordinatesLat: Double, coordinatesLon: Double) -> Pet
    func deletePet(pet: Pet)
    
    func changeUser()
    
    // functions for favourited screen
    func addPetToFavourited(pet: Pet, user: User) -> Bool
    func removePetFromFavourited(pet: Pet, user: User)
    func isFavourited(pet: Pet, user: User) -> Bool
    
    // functions for messages/ channel screen
    func deleteChannel(channel: Channel)
    func removeChannelFromUser(channel: Channel, userID: String)
}

