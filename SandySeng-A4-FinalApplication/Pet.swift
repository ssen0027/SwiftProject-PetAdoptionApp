//
//  Pet.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 3/5/2022.
//

import UIKit
import FirebaseFirestoreSwift

class Pet: NSObject, Codable {
    @DocumentID var id: String?
    var name: String?
    var breed: String?
    var type: Int?
    var gender: Int?
    var age: Int?
    var moreInformation: String?
    var image: String?
    var ownerId: String?
    var coordinatesLat: Double?
    var coordinatesLon: Double?
}

extension Pet {
    var petType: PetType {
        get {
            return PetType(rawValue: self.type!)!
        }
        set {
            self.type = newValue.rawValue
        }
    }
    var petGender: Gender {
        get {
            return Gender(rawValue: self.gender!)!
        }
        set {
            self.gender = newValue.rawValue
        }
    }
    var petAge: Age {
        get {
            return Age(rawValue: self.age!)!
        }
        set {
            self.age = newValue.rawValue
        }
    }
}

enum CodingKeys: String, CodingKey {
    case id
    case name
    case breed
    case type
    case gender
    case age
    case moreInformation
    case image
    case ownerId
    case coordinatesLat
    case coordinatesLon
}

enum PetType: Int {
    case dog = 0
    case cat = 1
    case other = 2
}

enum Gender: Int {
    case male = 0
    case female = 1
    case unsure = 2
}

enum Age: Int {
    case young = 0
    case old = 1
}
