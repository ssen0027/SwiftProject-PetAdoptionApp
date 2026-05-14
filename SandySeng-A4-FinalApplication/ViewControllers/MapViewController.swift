//
//  MapViewController.swift
//  SandySeng-A4-FinalApplication
//
//  Created by Sandy Seng on 24/5/2022.
//

import UIKit
import MapKit
import CoreLocation

class MapViewController: UIViewController, CLLocationManagerDelegate {
    var pet: Pet?
    let manager = CLLocationManager()
    weak var databaseController: DatabaseProtocol?
    
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var petNameLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var distanceLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        databaseController = appDelegate?.databaseController
        
        // setting up map screen info
        guard let pet = pet else {
            print("Error retrieving pet [in MapViewController]")
            return
        }
        if let petName = pet.name {
            petNameLabel.text = "\(petName)'s Location:"
        }
        guard let userLat = databaseController?.coordinatesLat, let userLon = databaseController?.coordinatesLon, let petLat = pet.coordinatesLat, let petLon = pet.coordinatesLon else {
            print("An error occurred when trying to retrieve coordinates [in MapViewController]")
            return
        }
        let userLocation = CLLocation(latitude: userLat, longitude: userLon)
        let petLocation = CLLocation(latitude: petLat, longitude: petLon)
        
        setupMap(userLocation: userLocation, petLocation: petLocation)
        setupLocationName(petLocation)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // hiding tab bar on this screen
        self.tabBarController?.tabBar.isHidden = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // re-showing tab bar after screen disappears
        self.tabBarController?.tabBar.isHidden = false
    }
    
    func setupMap(userLocation: CLLocation, petLocation: CLLocation) {
        /* Source: https://www.youtube.com/watch?v=f6xN2MuHv1s
         *         Map setup stuff (more map setup code in FirebaseController)
         *         Same as original source code
         */
        // setting up map zoom
        let spanLat = abs(userLocation.coordinate.latitude - petLocation.coordinate.latitude) * 3
        let spanLon = abs(userLocation.coordinate.longitude - petLocation.coordinate.longitude) * 3
        
        let coordinate = CLLocationCoordinate2D(latitude: userLocation.coordinate.latitude, longitude: userLocation.coordinate.longitude)
        let span = MKCoordinateSpan(latitudeDelta: spanLat, longitudeDelta: spanLon)
        let region = MKCoordinateRegion(center: coordinate, span: span)
        mapView.setRegion(region, animated: true)
        
        // setting up map markers
        var annotations = [MKAnnotation]()
        
        // location 1: user's location
        let userAnnotation = MKPointAnnotation()
        userAnnotation.title = "Your Location"
        userAnnotation.coordinate = CLLocationCoordinate2D(latitude: userLocation.coordinate.latitude, longitude: userLocation.coordinate.longitude)
        annotations.append(userAnnotation)
        
        // location 2: pet's location
        let petAnnotation = MKPointAnnotation()
        if let petName = pet?.name {
            petAnnotation.title = "\(petName)'s Location"
        }
        else {
            petAnnotation.title = "Pet's Location"
        }
        petAnnotation.coordinate = CLLocationCoordinate2D(latitude: petLocation.coordinate.latitude, longitude: petLocation.coordinate.longitude)
        annotations.append(petAnnotation)
        
        mapView.addAnnotations(annotations)
        
        // setting up and calculating distance
        let distance = (userLocation.distance(from: petLocation)) / 1000 // in km
        distanceLabel.text = "Distance: \(String(format: "%.2f", distance)) km"
    }
    
    func setupLocationName(_ location: CLLocation) {
        /* Source: https://www.youtube.com/watch?v=MNF13IEn6vI
         *         Reverse geocoding
         *         Added more information obtained from reverse geocoder to the final outputted locationName string
         */
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location, preferredLocale: .current, completionHandler: {
            placemarks, error in
            guard let place = placemarks?.first, error == nil else {
                print("An error occurred when trying to reverse geocode location")
                return
            }
            
            var locationName = ""
            if let name = place.name {
                locationName += "\(name), "
            }
            if let moreStreetInfo = place.subThoroughfare {
                locationName += "\(moreStreetInfo) "
            }
            if let streetAddress = place.thoroughfare {
                locationName += "\(streetAddress), "
            }
            if let locality = place.locality {
                locationName += "\(locality), "
            }
            if let adminRegion = place.administrativeArea {
                locationName += "\(adminRegion) "
            }
            if let postalCode = place.postalCode {
                locationName += "\(postalCode), "
            }
            if let country = place.country {
                locationName += "\(country)"
            }
            
            self.locationLabel.text = locationName
        })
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
