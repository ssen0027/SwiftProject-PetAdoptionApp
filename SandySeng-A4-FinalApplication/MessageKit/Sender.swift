//
//  Sender.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 10/5/2022.
//

import UIKit
import MessageKit

class Sender: SenderType {
    var senderId: String
    var displayName: String
    
    init(id: String, name: String) {
        self.senderId = id
        self.displayName = name
    }
}
