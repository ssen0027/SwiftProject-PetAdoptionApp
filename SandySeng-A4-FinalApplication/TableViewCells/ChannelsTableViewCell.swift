//
//  ChannelsTableViewCell.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 23/5/2022.
//

import UIKit

class ChannelsTableViewCell: UITableViewCell {
    @IBOutlet weak var channelNameLabel: UILabel!
    @IBOutlet weak var petDetailLabel: UILabel!
    @IBOutlet weak var channelImageView: UIImageView!
    
    // makes channelImageView circular
    /* Source: https://stackoverflow.com/questions/30685076/circular-image-in-table-view-cell-swift
     *         Making images circular
     *         Only changed image view variable name
     */
    override func layoutSubviews() {
        channelImageView.layer.masksToBounds = true
        channelImageView.layer.cornerRadius = channelImageView.bounds.width / 2
    }
  
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
