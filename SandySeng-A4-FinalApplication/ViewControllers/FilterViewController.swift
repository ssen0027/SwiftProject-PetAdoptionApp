//
//  FilterViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 25/5/2022.
//

import UIKit

class FilterViewController: UIViewController {
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var distanceTextField: UITextField!
    @IBOutlet weak var typeSegmentedControl: UISegmentedControl!
    @IBOutlet weak var genderSegmentedControl: UISegmentedControl!
    @IBOutlet weak var ageSegmentedControl: UISegmentedControl!
    
    @IBAction func applyFilters(_ sender: Any) {
        // checking if distance text field is filled and valid
        guard let distanceString = distanceTextField.text, let distance = Int(distanceString) else {
            displayMessage(title: "Empty Field", message: "Please enter a valid distance.")
            return
        }
        // storing selected filter options in databaseController
        databaseController?.filterDistance = distance
        databaseController?.filterType = typeSegmentedControl.selectedSegmentIndex
        databaseController?.filterGender = genderSegmentedControl.selectedSegmentIndex
        databaseController?.filterAge = ageSegmentedControl.selectedSegmentIndex
        
        // close pop up view controller
        dismiss(animated: true, completion: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        // segmented control colour setup
        /* Source: https://stackoverflow.com/questions/42667744/swift-how-to-set-default-text-color-for-uisegmentedcontrol
         *         Changing segment control colour
         *         Changed colour chosen
         */
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.systemIndigo], for: .normal)
        
        // initialising filter options to previously selected values if any
        if let distance = databaseController?.filterDistance {
            distanceTextField.text = String(distance)
        }
        if let type = databaseController?.filterType {
            typeSegmentedControl.selectedSegmentIndex = type
        }
        if let gender = databaseController?.filterGender {
            genderSegmentedControl.selectedSegmentIndex = gender
        }
        if let age = databaseController?.filterAge {
            ageSegmentedControl.selectedSegmentIndex = age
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
