//
//  User.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 4/5/2022.
//

import UIKit

class User: NSObject, Codable {
    var id: String?
    var name: String?
    var phoneNumber: String?
    var pets: [Pet] = []
    var favourited: [Pet] = []
    var channels: [Channel] = []
}
