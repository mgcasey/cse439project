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


class FoodListVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var foodTableView: UITableView!
    @IBOutlet weak var currentStateButton: UIButton!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    @IBOutlet weak var currentMonthButton: UIButton!
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    
    private let firebaseFunctions = FirebaseFunctions()
    
    private let nutritionAPIFunctions = NutritionAPIFunctions()
 
    
    // Name of food, month that begins season, month that ends season
    typealias FoodDataInfo = (String, Int, Int)

    var state: String = "Missouri"
    var currentMonth: Int = 4
    var foodsInSeason: [String] = []
    lazy var geocoder = CLGeocoder()
    var nutrientList: [String] = []
    var nutrientUnitList: [String] = []
    var nutrientValueList: [String] = []
    var percentList: [Double] = []
    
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
    
    
    // MARK: Location and Time Setter Methods
    func setState() {
        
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
        firebaseFunctions.getFoodsInSeason(forState: self.state, currentMonth: self.currentMonth, completion: {foods in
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
            
            let allNutrients = nutritionAPIFunctions.getFoodNutrientData(forFood: self.foodsInSeason[indexPath.row] )
            
            for nutrient in allNutrients{
                if let foundValue = self.dailyValues[nutrient.nutrientName]{
                    nutrientList.append(nutrient.nutrientName)
                    nutrientUnitList.append(nutrient.unitName)
                    let valueWithStringFormat: String = String(format: "%.1f", nutrient.value)
                    let dvWithStringFormat: String = String(foundValue)
                    nutrientValueList.append(valueWithStringFormat + " / " + dvWithStringFormat + " " + nutrient.unitName)
                    percentList.append(Double(nutrient.value)/foundValue)
                }
            }
    
            detailedFood.dNutrientList = nutrientList
            detailedFood.dNutrientValueList = nutrientValueList
            detailedFood.dNutrientUnitList = nutrientUnitList
            detailedFood.dSearchNutrientArray = allNutrients
            detailedFood.dDailyValPercentAray = percentList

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
    
}
