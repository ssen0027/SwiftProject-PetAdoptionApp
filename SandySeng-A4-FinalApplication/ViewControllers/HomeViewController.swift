//
//  HomeViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 27/5/2022.
//

import UIKit

class HomeViewController: UIViewController {
    /* Cat Facts API Source: https://alexwohlbruck.github.io/cat-facts/docs/
     */
    let REQUEST_STRING = "https://cat-fact.herokuapp.com/facts"
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var catFactLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        // requesting API for cat fact
        Task {
            await requestCatFact()
            // if successful, assigns cat fact to catFactLabel
            if let catFact = databaseController?.catFact {
                catFactLabel.text = catFact
            }
        }
    }
    
    func requestCatFact() async {
        // makes a request using the REQUEST_STRING
        guard let requestURL = URL(string: REQUEST_STRING) else {
            print("Invalid URL.")
            return
        }
        let urlRequest = URLRequest(url: requestURL)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: urlRequest)
            // decoding data
            /* Source: https://medium.com/@michaeldouglascs/how-to-safely-decode-arrays-using-decodable-result-type-in-swift-5b975ea11ff5
             *         Decoding arrays using Decodable
             *         Just used the source for a better understanding
             */
            let catFact = try JSONDecoder().decode([Fact].self, from: data)
            // getting cat fact and storing 
            let catFactIndex = Int.random(in: 0..<(catFact.count))
            let catFactString = catFact[catFactIndex].text
            databaseController?.catFact = catFactString
        }
        catch let error {
            print(error)
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

struct Fact: Decodable {
    /* Source: https://medium.com/@michaeldouglascs/how-to-safely-decode-arrays-using-decodable-result-type-in-swift-5b975ea11ff5
     *         Decoding arrays using Decodable
     *         Just used the source for a better understanding
     */
    let text: String
}
