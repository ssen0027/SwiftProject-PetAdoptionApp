//
//  FirebaseController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 4/5/2022.
//

import UIKit
import Firebase
import FirebaseFirestoreSwift
import FirebaseStorage
import CoreLocation

class FirebaseController: NSObject, DatabaseProtocol, CLLocationManagerDelegate {
    let DEFAULT_USER_NAME = "Default User"
    var listeners = MulticastDelegate<DatabaseListener>()
    var petList: [Pet]
    var defaultUser: User
    
    var authController: Auth
    var database: Firestore
    var petsRef: CollectionReference?
    var usersRef: CollectionReference?
    var currentUser: FirebaseAuth.User?
    
    // messages variables
    var currentSender: Sender
    var channelList: [Channel]
    var channelsRef: CollectionReference?
    
    // location/ map variables
    var manager = CLLocationManager()
    var coordinatesLat: CLLocationDegrees
    var coordinatesLon: CLLocationDegrees
    
    // filter variables for Adopt screen
    var filterDistance: Int
    var filterType: Int
    var filterGender: Int
    var filterAge: Int
    
    // cat fact API variable
    var catFact: String
    
    override init() {
        FirebaseApp.configure()
        authController = Auth.auth()
        database = Firestore.firestore()
        petList = [Pet]()
        defaultUser = User()
        
        // initialising message variables
        channelList = [Channel]()
        currentSender = Sender(id: "", name: "") // blank strings for now, initialised in later methods
        
        // initialising map variables
        coordinatesLat = Double()
        coordinatesLon = Double()
        
        // initialising filter search variables
        filterDistance = 9999
        filterType = 0
        filterGender = 0
        filterAge = 0
        
        // initialising cat fact variable
        catFact = String()

        super.init()
        
        currentUser = authController.currentUser
        self.setupPetListener()
        self.setupChannelListener()
        
        // more location/ map setup
        /* Source: https://www.youtube.com/watch?v=f6xN2MuHv1s
         *         Map setup stuff
         *         Same as original source code
         */
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
    
    // function that gets the user's current location (as coordinates)
    /* Source: https://www.youtube.com/watch?v=f6xN2MuHv1s
     *         Getting user's current location
     *         Same as original source code
     */
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.first {
            manager.stopUpdatingLocation()
            
            coordinatesLat = location.coordinate.latitude
            coordinatesLon = location.coordinate.longitude
        }
    }
    
    func addListener(listener: DatabaseListener) {
        listeners.addDelegate(listener)
        if listener.listenerType == .user || listener.listenerType == .all {
            listener.onUserChange(change: .update, userPets: defaultUser.pets)
            listener.onUserChangeChannels(change: .update, channels: defaultUser.channels, currentSender: currentSender)
        }
        if listener.listenerType == .pets || listener.listenerType == .all {
            listener.onAllPetsChange(change: .update, pets: petList)
            listener.onUserChangeChannels(change: .update, channels: defaultUser.channels, currentSender: currentSender)
        }
        if listener.listenerType == .favourited {
            listener.onUserChangeFavourited(change: .update, userFavourited: defaultUser.favourited)
            listener.onUserChangeChannels(change: .update, channels: defaultUser.channels, currentSender: currentSender)
        }
        if listener.listenerType == .channels {
            listener.onUserChangeChannels(change: .update, channels: defaultUser.channels, currentSender: currentSender)
        }
    }
    
    func removeListener(listener: DatabaseListener) {
        listeners.removeDelegate(listener)
    }
    
    func addPet(name: String, breed: String, type: PetType, gender: Gender, age: Age, moreInformation: String, image: String, coordinatesLat: Double, coordinatesLon: Double) -> Pet {
        let pet = Pet()
        pet.name = name
        pet.breed = breed
        pet.type = type.rawValue
        pet.gender = gender.rawValue
        pet.age = age.rawValue
        pet.moreInformation = moreInformation
        pet.image = image
        pet.ownerId = currentUser?.uid
        pet.coordinatesLat = coordinatesLat
        pet.coordinatesLon = coordinatesLon
        
        do {
            if let petRef = try petsRef?.addDocument(from: pet) {
                pet.id = petRef.documentID
            }
        } catch {
            print("Failed to serialize pet")
        }
        return pet
    }
    
    func addUser(userName: String) -> User {
        let user = User()
        user.name = userName
        if let userRef = usersRef?.addDocument(data: ["name" : userName]) {
            user.id = userRef.documentID
        }
        return user
    }
    
    func addPetToUser(pet: Pet, user: User) -> Bool {
        guard let petID = pet.id, let userID = user.id else {
            //displayMessage(title: "Error", message: "The provided pet or user do not have a provided Firestore DocumentID.")
            return false
        }
        if let newPetRef = petsRef?.document(petID) {
            usersRef?.document(userID).updateData(["pets" : FieldValue.arrayUnion([newPetRef])])
            return true
        }
        return true
    }
    
    func addPetToFavourited(pet: Pet, user: User) -> Bool {
        guard let petID = pet.id, let userID = user.id else {
            return false
        }
        if let newPetRef = petsRef?.document(petID) {
            usersRef?.document(userID).updateData(["favourited" : FieldValue.arrayUnion([newPetRef])])
            return true
        }
        return true
    }
    
    func deletePet(pet: Pet) {
        if let petID = pet.id {
            // deleting image file from storage
            let storageRef = Storage.storage().reference()
            let fileRef = storageRef.child(pet.image!)
            fileRef.delete(completion: { error in
                if let error = error {
                    print(error)
                }
            })
            // actually deleting pet document from database
            petsRef?.document(petID).delete()
        }
    }
    
    func deleteUser(user: User) {
        if let userID = user.id {
            usersRef?.document(userID).delete()
        }
    }
    
    func removePetFromUser(pet: Pet, user: User) {
        if user.pets.contains(pet), let userID = user.id, let petID = pet.id {
            if let removedPetRef = petsRef?.document(petID) {
                usersRef?.document(userID).updateData(["pets": FieldValue.arrayRemove([removedPetRef])])
            }
        }
    }
    
    func removePetFromFavourited(pet: Pet, user: User) {
        if user.favourited.contains(pet), let userID = user.id, let petID = pet.id {
            if let removedPetRef = petsRef?.document(petID) {
                usersRef?.document(userID).updateData(["favourited": FieldValue.arrayRemove([removedPetRef])])
            }
        }
    }
    
    func deleteChannel(channel: Channel) {
        let channelID = channel.id
        channelsRef?.document(channelID).delete()
    }
    
    func removeChannelFromUser(channel: Channel, userID: String) {
        let channelID = channel.id
        if let removedChannelRef = channelsRef?.document(channelID) {
            usersRef?.document(userID).updateData(["channels": FieldValue.arrayRemove([removedChannelRef])])
        }
    }
    
    func isFavourited(pet: Pet, user: User) -> Bool {
        if user.favourited.contains(pet) {
            return true
        }
        return false
    }
    
    func cleanup() {
    }
    
    // MARK: - Firebase Controller Specific m=Methods
    func getPetByID(_ id: String) -> Pet? {
        for pet in petList {
            if pet.id == id {
                return pet
            }
        }
        return nil
    }
    
    func getChannelByID(_ id: String) -> Channel? {
        for channel in channelList {
            if channel.id == id {
                return channel
            }
        }
        return nil
    }
    
    func setupPetListener() {
        petsRef = database.collection("pets")
        petsRef?.addSnapshotListener() {
            (querySnapshot, error) in
            guard let querySnapshot = querySnapshot else {
                print("Failed to fetch documents with error: \(String(describing: error))")
                return
            }
            self.parsePetsSnapshot(snapshot: querySnapshot)
        }
        if self.usersRef == nil {
            self.setupUserListener()
        }
    }
    
    func setupChannelListener() {
        channelsRef = database.collection("channels")

        // messages stuff (setting up current sender)
        guard let userID = authController.currentUser?.uid else {
            return
        }
        let docRef = database.document("users/\(userID)")
        docRef.getDocument(completion: { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print("An error occurred - [Retrieving user data]")
                return
            }
            guard let name = data["name"] else {
                return
            }
        
            self.currentSender = Sender(id: userID, name: name as! String)
        })
        
        channelsRef?.addSnapshotListener() {
            (querySnapshot, error) in
            if let error = error {
                print(error)
                return
            }
           // self.channelList.removeAll()
            querySnapshot?.documents.forEach() { snapshot in
                let id = snapshot.documentID
                guard let nameString = snapshot["name"] as? String, let petName = snapshot["petName"] as? String, let petImage = snapshot["petImage"] as? String, let petOwnerId = snapshot["petOwnerId"] as? String, let userId = snapshot["userId"] as? String else {
                    return
                }
                let channel = Channel(id: id, name: nameString, petName: petName, petImage: petImage, petOwnerId: petOwnerId, userId: userId)

                self.channelList.append(channel)
            }
        }
    }
    
    func setupUserListener() {
        usersRef = database.collection("users")
        guard let userID = authController.currentUser?.uid else {
            return
        }
        let docRef = database.document("users/\(userID)")
        docRef.getDocument(completion: { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                print("An error occurred - [Retrieving user data]")
                return
            }
            guard let name = data["name"] else {
                return
            }
            self.usersRef?.whereField("name", isEqualTo: name).addSnapshotListener {
                (querySnapshot, error) in
                guard let querySnapshot = querySnapshot, let userSnapshot = querySnapshot.documents.first else {
                    print("Error fetching users: \(error!)")
                    return
                }
                self.parseUserSnapshot(snapshot: userSnapshot)
            }
        })
    }
    
    func parsePetsSnapshot(snapshot: QuerySnapshot) {
        snapshot.documentChanges.forEach { (change) in
            var parsedPet: Pet?
            do {
                parsedPet = try change.document.data(as: Pet.self)
            } catch {
                print("Unable to decode pet. Is the pet malformed?")
                return
            }
            
            guard let pet = parsedPet else {
                print("Document doesn't exist")
                return;
            }
            if change.type == .added {
                petList.insert(pet, at: Int(change.newIndex))
            }
            else if change.type == .modified {
                petList[Int(change.oldIndex)] = pet
            }
            else if change.type == .removed {
                petList.remove(at: Int(change.oldIndex))
            }
            
            listeners.invoke { (listener) in
                if listener.listenerType == ListenerType.pets || listener.listenerType == ListenerType.all {
                    listener.onAllPetsChange(change: .update, pets: petList)
                }
            }
        }
    }
    
    func parseUserSnapshot(snapshot: QueryDocumentSnapshot) {
        defaultUser = User()
        defaultUser.name = snapshot.data()["name"] as? String
        defaultUser.id = snapshot.documentID
        if let petReferences = snapshot.data()["pets"] as? [DocumentReference] {
            for reference in petReferences {
                if let pet = getPetByID(reference.documentID) {
                    defaultUser.pets.append(pet)
                }
            }
        }
        if let petReferences = snapshot.data()["favourited"] as? [DocumentReference] {
            for reference in petReferences {
                if let pet = getPetByID(reference.documentID) {
                    defaultUser.favourited.append(pet)
                }
            }
        }
        if let channelReferences = snapshot.data()["channels"] as? [DocumentReference] {
            for reference in channelReferences {
                if let channel = getChannelByID(reference.documentID) {
                    defaultUser.channels.append(channel)
                }
            }
        }
        listeners.invoke { (listener) in
            if listener.listenerType == ListenerType.user || listener.listenerType == ListenerType.all {
                listener.onUserChange(change: .update, userPets: defaultUser.pets)
            }
        }
    }
    
    func changeUser() {
        petList = [Pet]()
        channelList = [Channel]()
        self.currentUser = authController.currentUser
        setupUserListener()
        setupPetListener()
        setupChannelListener()
    }
    
}
