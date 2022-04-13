//
//  FoodListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/23/22.
//

import UIKit
import Firebase
import CoreLocation
import SwiftUI
import AppTrackingTransparency


class FoodListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, CLLocationManagerDelegate {
    
    @IBOutlet weak var foodTableView: UITableView!
    @IBOutlet weak var currentStateButton: UIButton!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    @IBOutlet weak var currentMonthButton: UIButton!
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    
    //    var foodsInSeason: [String]?
    private let db = Firestore.firestore()
    private let recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
    private let nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
    
    // Name of food, month that begins season, month that ends season
    typealias FoodDataInfo = (String, Int, Int)

    var state: String = "Missouri"
    var currentMonth: Int = 4
    var foodsInSeason: [String] = []
    lazy var geocoder = CLGeocoder()
    let locationManager = CLLocationManager()
    var nutrientList: [String] = []
    var nutrientUnitList: [String] = []
    var nutrientValueList: [String] = []
    var hasTriedLocation: Int = 0
    var percentList: [Double] = []
    var foodNutrientsInfo: [DetailedFoodNutrient] = []
    
//    struct FoodNutrient: Decodable {
//        let nutrient: String
//        let nutrientUnit: String
//        let nutrientValue: String
//        let nutrientPercent: Double
//    }
    
    //Source: https://www.fda.gov/media/135301/download
    let dailyValues = ["Protein": 50, "Total lipid (fat)":78, "Carbohydrate, by difference":275, "Energy": 2000, "Fiber, total dietary": 28, "Calcium, Ca": 1300, "Iron, Fe": 18, "Magnesium, Mg": 420, "Phosphorus, P": 1250, "Potassium, K": 4700, "Sodium, Na":2300, "Zinc, Zn":11, "Copper, Cu":0.9, "Selenium, Se":55, "Vitamin A, RAE":900, "Vitamin E (alpha-tocopherol)": 15, "Vitamin D (D2 + D3)": 20, "Vitamin C, total ascorbic acid":90, "Thiamin": 1.2, "Niacin": 16, "Vitamin B-6": 1.7, "Vitamin B-12": 2.4, "Choline, total": 550, "Vitamin K (phylloquinone)": 120, "Folic acid": 400, "Cholesterol": 300, "Fatty acids, total saturated": 20, "Riboflavin":1.3]
    let otherValues = ["Alcohol, ethyl","Water", "Caffeine", "Theobromine", "Retinol", "Carotene, beta", "Carotene, alpha", "Cryptoxanthin, beta", "Lycopene", "Lutein + zeaxanthin", "Folate, food", "Folate, DFE", "Vitamin E, added", "Vitamin B-12, added","SFA 4:0", "SFA 6:0", "SFA 8:0", "SFA 10:0", "SFA 12:0", "SFA 14:0", "SFA 16:0", "SFA 18:0", "MUFA 18:1", "PUFA 18:2", "PUFA 18:3", "PUFA 20:4", "PUFA 22:6 n-3 (DHA)", "MUFA 16:1", "PUFA 18:4", "MUFA 20:1", "PUFA 2:5 n-3 (EPA)", "MUFA 22:1", "PUFA 22:5 n-3 (DPA)", "Fatty acids, total monounsaturated", "Fatty acids, total polyunsaturated","Folate, total"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        foodTableView.delegate = self
        foodTableView.dataSource = self
        title = "Seasonal Foods"
        
        currentStateButton.addTarget(self, action: #selector(presentLocationPickerView), for: .touchUpInside)
        currentMonthButton.addTarget(self, action: #selector(presentMonthPickerView), for: .touchUpInside)
        
        self.spinner.hidesWhenStopped = true
        self.spinner.center = CGPoint(x:self.view.bounds.size.width/2.0,y: self.view.bounds.size.height/2.0);
        self.spinner.startAnimating()
        
//        //---------------------------------------------------------
//        let defaults = UserDefaults.standard
//        let month = "April"
//            self.currentMonth = self.months.firstIndex(of: month)!+1
//            currentMonthButton.setTitle(month, for: .normal)
//            FoodInfo.sharedInstance.currentMonth = self.currentMonth
//        } else {
//            let date = Date() // gets current date
//            let calendar = Calendar.current
//            let currentMonth = calendar.component(.month, from: date)
//            self.currentMonth = currentMonth
//            let defaults = UserDefaults.standard
//            FoodInfo.sharedInstance.currentMonth = currentMonth
//            defaults.set(self.months[currentMonth-1], forKey:"currentMonth")
//        }
        
        setCurrentMonth()
        setState()
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
            // Tracking request - don't do anything https://medium.nextlevelswift.com/app-tracking-transparency-framework-in-swift-and-ios-14-5-45f73697174a
            if #available(iOS 14, *) {
                ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                    print("got permission")
                })
            } else {
                print("did not get permission")
            }
        })

        
    }
    
    
    /// Will check to see if the state or month have been changed, update those fields, and reload the data accordingly.
    /// - Parameter animated: variable of whether the view animated or not
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if (self.state != FoodInfo.sharedInstance.currentState ||
            self.currentMonth != FoodInfo.sharedInstance.currentMonth) {
            print("shared instance \(FoodInfo.sharedInstance.currentState)")
            print("state:\(self.state)")
            self.spinner.startAnimating()
            
            self.state = FoodInfo.sharedInstance.currentState
            currentStateButton.setTitle(state, for: .normal)
            self.currentMonth = FoodInfo.sharedInstance.currentMonth
            currentMonthButton.setTitle(months[currentMonth-1], for: .normal)
            self.setFoodsInSeason(completion: { success in

                if success {
                    print("setting was successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()

                } else {
                    print("setting was not successful")
                }

            })
        }
    }
    
    
    
    // MARK: Firebase Methods
        
        /// This function queries Firestore to retrieve all of the seasonal foods for the passed in month and state. The return will be an array of strings of all of the foods' names.
        /// - Parameters:
        ///   - state: a String representing the state that the user is currently in
        ///   - currentMonth: an Int representing the current month of where the user is
        /// - Returns: an array of Strings that consists of the names of all the foods currently in season
        func getFoodsInSeason(forState state: String,
                                currentMonth: Int,
                                completion: @escaping (_ foods:[String]) -> Void) {

            var foodsInSeason = [String]()
            db.collection("States").document(state).collection("Produce").whereField("begin", isLessThanOrEqualTo: currentMonth).getDocuments() { (querySnapshot, err) in
                if let err = err {
                    print("Error getting documents: \(err)")
                } else {
                    for document in querySnapshot!.documents {
                        guard let data = try?  JSONSerialization.data(withJSONObject: document.data(), options: []) else { return }
                        guard let food = try? JSONDecoder().decode(FBSeasonalFood.self, from: data) else { return }
                        if food.end > currentMonth {
                            foodsInSeason.append(food.name)
                        }
                    }
                    completion(foodsInSeason)
                }
            }
        }
    
    
    /// This function writes data to the Firebase database, specifically foods and the beginning and end months to their seasons
    /// - Parameters:
    ///   - forState: String representing the state that the data is for
    ///   - foodData: array of FoodInfo tuples representing the data to be written to the database
    func writeFoodDataToFirebase(forState state:String, foodData:[FoodDataInfo]) {
        for food in foodData {
            let name = food.0
            let begin_month = food.1
            let end_month = food.2
            db.collection("States").document(state).collection("Produce").document(name).setData([
                "name": name,
                "begin": begin_month,
                "end": end_month
            ]) { err in
                if let err = err {
                    print("Error writing document: \(err)")
                } else {
                    print("Document successfully written!")
                }
            }
        }
    }
    
    // MARK: Nutrition API Methods
        /// This function calls the USDA Nutrition API using an FDC ID, which is a unique Int that represents a unique item of food in the USDA's API system.
        /// - Parameter fdcId: An Int representing a unique identifier for a food item in the USDA's API system.
        /// - Returns: A list of LabelNutrients, which includes the name of the nutrients as well as their values.
        func getNutrientData(withFdcID fdcId: Int) -> LabelNutrients {
            let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(nutritionAPIKey)")
            var nutrients: LabelNutrients = LabelNutrients(fat: nil, saturatedFat: nil, transFat: nil, cholesterol: nil, sodium: nil, carbohydrates: nil, fiber: nil, sugars: nil, protein: nil, calcium: nil, iron: nil, potassium: nil, calories: nil)
            do {
                let data = try Data(contentsOf: requestUrl!)
                print(data)
                let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
                nutrients = theData.labelNutrients
                return nutrients
            }
            catch let DecodingError.dataCorrupted(context) {
                    print(context)
                } catch let DecodingError.keyNotFound(key, context) {
                    print("Key '\(key)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                } catch let DecodingError.valueNotFound(value, context) {
                    print("Value '\(value)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                } catch let DecodingError.typeMismatch(type, context)  {
                    print("Type '\(type)' mismatch:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                } catch {
                    print("error: ", error)
                }
            // catch block from: https://stackoverflow.com/questions/55389926/error-handling-using-jsondecoder-in-swift
            return nutrients
        }
    
    /// This function gets the nutrient data for a given food.
    /// - Parameter food: String representing the food whose nutrients are to be found
    /// - Returns: An array of SearchNutrients that contains information about common nutrients in the food
    func getFoodNutrientData(forFood food:String) -> [SearchNutrient] {
        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
        var nutrientList = [SearchNutrient]()

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            if theData.foods.isEmpty {
                // NEED TO HANDLE ERROR
                return nutrientList
            }
            
            if let nutrientData = theData.foods[0].foodNutrients {
                nutrientList = nutrientData
            }
        }
        catch let DecodingError.dataCorrupted(context) {
                print(context)
            } catch let DecodingError.keyNotFound(key, context) {
                print("Key '\(key)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.valueNotFound(value, context) {
                print("Value '\(value)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.typeMismatch(type, context)  {
                print("Type '\(type)' mismatch:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch {
                print("error: ", error)
            }
        return nutrientList
    }
    
    /// This function is similar to `getFoodNutrientData` except that it gets *all* nutrition data associated with the food. This includes packaging details, brand information, and other pieces of data.
    /// - Parameter food: A String representing the food for which the nutrition data should be returned
    /// - Returns: A struct containing all of the relevant information returned from the USDA API call
    func getAllNutritionData(forFood food:String ) -> NutritionAPIFoodSearchResults {
        //usda nutrition api used, homepage: https://fdc.nal.usda.gov/
        //documentation: https://fdc.nal.usda.gov/api-guide.html#bkmk-6

        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
        var nutritionSearchResults: NutritionAPIFoodSearchResults

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            nutritionSearchResults = theData
        }
        catch DecodingError.keyNotFound( _ , let context) {
                   fatalError("Failed to decode file from bundle due to missing key not found – \(context.debugDescription)")
               } catch DecodingError.typeMismatch(_, let context) {
                   fatalError("Failed to decode file from bundle due to type mismatch – \(context.debugDescription)")
               } catch DecodingError.valueNotFound(let type, let context) {
                   fatalError("Failed to decode file from bundle due to missing \(type) value – \(context.debugDescription)")
               } catch DecodingError.dataCorrupted(_) {
                   fatalError("Failed to decode file from bundle because it appears to be invalid JSON")
               } catch {
                   fatalError("Failed to decode file from bundle: \(error.localizedDescription)")
               }
        return nutritionSearchResults
    }
    
    
    // MARK: Location and Time Setter Methods
    func setState() {

//        let locationManager = CLLocationManager()
//        locationManager.delegate = self
//        locationManager.requestLocation()
        
        let defaults = UserDefaults.standard
        if let state = defaults.string(forKey: "currentState") {
            print("current state: \(state)")
            self.state = state
            currentStateButton.setTitle(state, for: .normal)
            FoodInfo.sharedInstance.currentState = state
            self.setFoodsInSeason(completion: { success in

                if success {
                    print("setting was successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                } else {
                    print("setting was not successful")
                }
            })
        } else {
            presentLocationPickerView()
        }
    }
    
    /// This function sets the current month variable using Swift's built-in Date and Calendar classes.
    func setCurrentMonth() {
        let defaults = UserDefaults.standard
        if let month = defaults.string(forKey: "currentMonth") {
            self.currentMonth = self.months.firstIndex(of: month)!+1
            currentMonthButton.setTitle(month, for: .normal)
            FoodInfo.sharedInstance.currentMonth = self.currentMonth
        } else {
            let date = Date() // gets current date
            let calendar = Calendar.current
            let currentMonth = calendar.component(.month, from: date)
            self.currentMonth = currentMonth
            let defaults = UserDefaults.standard
            defaults.set(self.months[currentMonth-1], forKey:"currentMonth")
            currentMonthButton.setTitle(self.months[currentMonth-1], for: .normal)
            FoodInfo.sharedInstance.currentMonth = currentMonth
        }
    }
    
    
    // MARK: View Population Methods
    /// This function sets the foods in season variable once the state has been set.
    func setFoodsInSeason(completion: @escaping (_ success: Bool) -> Void) {
        self.getFoodsInSeason(forState: self.state, currentMonth: self.currentMonth, completion: {foods in
            self.foodsInSeason = foods
            FoodInfo.sharedInstance.foodsInSeason = foods
            if self.foodsInSeason.isEmpty {
                noFoodsInSeasonError(view: self)
                completion(false)
            } else {
                completion(true)
            }
        })
    }
    
    // MARK: Table View Methods
    /// This is part of the table view methods, determines how many cells there are.
    /// - Parameters:
    ///   - tableView: table view in the app
    ///   - section: only one section
    /// - Returns: number of foods in the table
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.foodsInSeason.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let food = foodTableView.dequeueReusableCell(withIdentifier: "Food", for: indexPath) as! FoodCell

        food.foodName.text = self.foodsInSeason[indexPath.row]
        //populate image
        let lowerCasedFood = self.foodsInSeason[indexPath.row].lowercased()
        if let foodImage = UIImage(named: lowerCasedFood){
            food.foodImage.image = foodImage
        } else if let foodImage = UIImage(named: String(lowerCasedFood.dropLast(1))) {
            let foodPadding: CGFloat = -15
            food.foodImage.contentMode = .scaleAspectFill
            food.foodImage.image = foodImage.withAlignmentRectInsets(UIEdgeInsets(top: foodPadding, left: foodPadding, bottom: foodPadding, right: foodPadding))
            //food.foodImage.image = foodImage.resizableImage(withCapInsets: UIEdgeInsets(top: foodPadding, left: foodPadding, bottom: foodPadding, right: foodPadding), resizingMode: .stretch)
//            food.foodImage.image = foodImage
        } else{
            food.foodImage.image = UIImage(named: "defaultFood")
        }
        food.foodImage.layer.cornerRadius = 10
        food.foodImage.clipsToBounds = true
        food.foodImage.heightAnchor.constraint(equalTo: food.foodImage.widthAnchor).isActive = true
        
        //food.foodImage.bounds = view.frame.inset(by: UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15))
        food.foodImage.layer.borderColor = UIColor.lightGray.cgColor
        food.foodImage.layer.borderWidth = 1.0
        //food.foodImage.layer.backgroundColor = UIColor.red.cgColor
        //food.foodImage.backgroundColor = UIColor.blue
        
//        let foodImageBG = UIView()
//        view.addSubview(foodImageBG)
//        foodImageBG.translatesAutoresizingMaskIntoConstraints = false
//        foodImageBG.layer.cornerRadius = 50
//        foodImageBG.clipsToBounds = true
//        foodImageBG.translatesAutoresizingMaskIntoConstraints = false
//        foodImageBG.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
//        foodImageBG.topAnchor.constraint(equalTo: food.foodImage.topAnchor).isActive = true
////        foodImageBG.widthAnchor.constraint(equalToConstant: 120).isActive = true
////        foodImageBG.heightAnchor.constraint(equalTo: foodImageBG.widthAnchor).isActive = true
//        foodImageBG.backgroundColor = .black
        
        return food
    }
    
    /// When a row is clicked then generate the recipe details page
    /// - Parameters:
    ///   - tableView: tableview
    ///   - indexPath: index path
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        foodTableView.deselectRow(at: indexPath, animated: true)
//        percentList = []
//        nutrientList = []
//        nutrientUnitList = []
//        nutrientValueList = []
        foodNutrientsInfo = []
        if self.foodsInSeason.count > 0 {
            let detailedFood = DetailedFood()
            detailedFood.dFoodName = self.foodsInSeason[indexPath.row]
            
            //populate image
            let lowerCasedFood = self.foodsInSeason[indexPath.row].lowercased()
            if let foodImage = UIImage(named: lowerCasedFood){
                detailedFood.dFoodImage = foodImage
            } else if let foodImage = UIImage(named: String(lowerCasedFood.dropLast(1))) {
                detailedFood.dFoodImage = foodImage
        
            } else{
                detailedFood.dFoodImage = UIImage(named: "defaultFood")!
            }
//            if(foodNutrientsInfo.isEmpty) {
                let allNutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[indexPath.row] )
                
                for nutrient in allNutrients{
                    if let foundValue = self.dailyValues[nutrient.nutrientName]{
                        
//                        nutrientInfoForFood.nutrient = nutrient.nutrientName
//                        nutrientInfoForFood.nutrientUnit = nutrient.unitName
//                        nutrientList.append(nutrient.nutrientName)
//                        nutrientUnitList.append(nutrient.unitName)
                        let valueWithStringFormat: String = String(format: "%.1f", nutrient.value)
                        let dvWithStringFormat: String = String(foundValue)
                        let nutrientValue = valueWithStringFormat + " / " + dvWithStringFormat + " " + nutrient.unitName
//                        nutrientValueList.append(valueWithStringFormat + " / " + dvWithStringFormat + " " + nutrient.unitName)
                        let nutrientInfoForFood: DetailedFoodNutrient = DetailedFoodNutrient(nutrient: nutrient.nutrientName, nutrientUnit: nutrient.unitName, nutrientValue: nutrientValue, nutrientPercent: Double(nutrient.value)/Double(foundValue))
                        foodNutrientsInfo.append(nutrientInfoForFood)
                        print("\(self.foodsInSeason[indexPath.row]) nutrient name \(nutrient.nutrientName) nutrient value \(nutrient.value) percent \(Double(nutrient.value)/Double(foundValue))")
//                        percentList.append(Double(nutrient.value)/Double(foundValue))
                    }
                }
//                percentList.sort(by: >)
//            }
            foodNutrientsInfo.sort(by: {$0.nutrientPercent > $1.nutrientPercent})
            detailedFood.dNutrientList = nutrientList
            detailedFood.dNutrientValueList = nutrientValueList
            detailedFood.dNutrientUnitList = nutrientUnitList
//            detailedFood.dSearchNutrientArray = allNutrients
            detailedFood.dDailyValPercentAray = percentList
            detailedFood.foodNutrientsInfo = foodNutrientsInfo
            navigationController?.pushViewController(detailedFood, animated: true)
        }
    }
    
    
    // MARK: Location Picker Method

    
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    @objc func presentLocationPickerView() {
        let bridge = ViewModel()
        
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in

            let defaults = UserDefaults.standard
            defaults.set(state, forKey:"currentState")
            print("CURRENT STATE: \(state)")
            self.state = state
            self.currentStateButton.setTitle(self.state, for: .normal)
            FoodInfo.sharedInstance.currentState = state
            self.setFoodsInSeason(completion: { success in
                
                if success {
                    print("setting was successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                } else {
                    print("setting was not successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                }
                
            })
        }
        self.present(statePickerView, animated: true, completion: nil)

    }
    
    
    // MARK: Month Picker Method

    
    /// This function presents the SwiftUI view MonthPickerView so that the user can select the month  they want to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.currentMonth` with the updated state.
    @objc func presentMonthPickerView() {
        let bridge = ViewModel()
        
        let monthPickerView = UIHostingController(rootView: MonthPickerView(vm: bridge))
        monthPickerView.rootView.vm.closeAction = { month in

            let defaults = UserDefaults.standard
            defaults.set(month, forKey:"currentMonth")
            self.currentMonth = self.months.firstIndex(of: month)!+1
            self.currentMonthButton.setTitle(month, for: .normal)
            FoodInfo.sharedInstance.currentMonth = self.months.firstIndex(of: month)!+1
            self.setFoodsInSeason(completion: { success in
                
                if success {
                    print("setting was successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                } else {
                    print("setting was not successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                }
                
            })
        }
        self.present(monthPickerView, animated: true, completion: nil)

    }
    
    // MARK: CLLocationManagerDelegate
    
    // Location manager function stubs taken from: https://www.advancedswift.com/user-location-in-swift/
    
    
    /// This function is part of the `CLLocationManagerDelegate` and it is used to reverse geocode the location returned from the request. This allows us to set the view controller's state variable as an understandable and printable String instead of a coordinate of latitude and longitude.
    /// - Parameters:
    ///   - manager: CLLocationManager
    ///   - locations: [CLLocation]
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        if let location = locations.first {
            // Handle location update
            
            geocoder.reverseGeocodeLocation(location, completionHandler: { (placemarks, error) in
                if let error = error {
                    print("Unable to reverse geocode location.")
                    print("\(error.localizedDescription)")
                } else {
                    if let placemarks = placemarks {
                        let placemark = placemarks.first
                        if let state = placemark?.administrativeArea {
                            // set state
                            self.state = state.longStateName()
                            FoodInfo.sharedInstance.currentState = state.longStateName()
                            self.setFoodsInSeason(completion: { success in
                                
                                if success {
                                    print("setting was successful")
                                    self.foodTableView.reloadData()
                                    self.spinner.stopAnimating()
                                } else {
                                    print("setting was not successful")
                                }
                                
                            })
                            return
                            
                        }
    
                    }
                }
                couldNotFindLocationError(view:self)

            })
        } else {
            couldNotFindLocationError(view:self)
        }
    }
    
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        guard let err = error as? CLError else { return }
        if err.code == CLError.locationUnknown {
            print("error: \(err.localizedDescription)")
        } else if err.code == CLError.headingFailure {
            couldNotFindLocationError(view:self)
        }
        else if err.code == CLError.denied {

            if (((UserDefaults.standard.string(forKey: "currentState")?.isEmpty) == nil)) {
//                && self.hasTriedLocation > 0) {
                couldNotFindLocationError(view:self)
            }
        }
        self.hasTriedLocation =  self.hasTriedLocation + 1

        // Handle failure to get a user’s location
//        couldNotFindLocationError(view: self)
    }
    
    // stub from https://sarunw.com/posts/how-to-request-user-location/
    /// This function checks the user's location settings for the app. If the location has not been determined, the user is prompted for their preference with Apple's built-in dialog box. If the location has been denied, a picker view will pop up and have the user input their state, which will be stored in User Defaults. If the location has been granted, the backend automatically requests the user's location and updates the `state` field.
    /// - Parameters:
    ///   - manager: CLLocationManager
    ///   - status: CLAuthorizationStatus representing the user's settings for location access
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
                case .notDetermined:
                    print("notDetermined")
//                    manager.requestWhenInUseAuthorization()
                case .restricted:
                    print("restricted")
                    // Inform user about the restriction
//                    presentLocationPickerView()
                    break
                case .denied:
                    print("denied")
            
//                    let defaults = UserDefaults.standard
//                    if let state = defaults.string(forKey: "currentState") {
//                        print("current state: \(state)")
//                        self.state = state
//                        FoodInfo.sharedInstance.currentState = state
//                        self.setFoodsInSeason(completion: { success in
//
//                            if success {
//                                print("setting was successful")
//                                self.foodTableView.reloadData()
//                                self.spinner.stopAnimating()
//
//                            } else {
//                                print("setting was not successful")
//                            }
//
//                        })
//                    } else {
//                        presentLocationPickerView()
//                    }
                    break
                case .authorizedAlways, .authorizedWhenInUse:
                    print("authorized")
//                    manager.requestLocation()
        @unknown default:
            // handle other cases
            self.state = "Missouri"
//            self.setFoodsInSeason(completion: { success in
//
//                if success {
//                    print("setting was successful")
//                    self.foodTableView.reloadData()
//                    self.spinner.stopAnimating()
//
//                } else {
//                    print("setting was not successful")
//                }
//
//            })
////            couldNotFindLocationError(view: self)
        }
    }

}
