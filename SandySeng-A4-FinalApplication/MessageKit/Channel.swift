//
//  Channel.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 10/5/2022.
//

import UIKit

class Channel: NSObject, Codable {
    let id: String
    let name: String
    let petName: String
    let petImage: String
    let petOwnerId: String
    let userId: String
    
    init(id: String, name: String, petName: String, petImage: String, petOwnerId: String, userId: String) {
        self.id = id
        self.name = name
        self.petName = petName
        self.petImage = petImage
        self.petOwnerId = petOwnerId
        self.userId = userId
    }
}
