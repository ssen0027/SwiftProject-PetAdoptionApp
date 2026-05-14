//
//  ChatMessage.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 10/5/2022.
//

import UIKit
import MessageKit

class ChatMessage: MessageType {
    var sender: SenderType
    var messageId: String
    var sentDate: Date
    var kind: MessageKind
    
    init(sender: Sender, messageId: String, sentDate: Date, message: String) {
        self.sender = sender
        self.messageId = messageId
        self.sentDate = sentDate
        self.kind = .text(message)
    }
}
