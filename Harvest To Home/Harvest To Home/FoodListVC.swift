//
//  FoodListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/23/22.
//

import UIKit
import Firebase

class FoodListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {
    
    let dummyData = ["apples", "oranges", "pears", "cucumber"]
    var nutrientsData: [SearchNutrient]?
    var numNutrients = 0
    var foodData: [NutritionAPIFDCIdResults]?
    var foodImageCache: [UIImage] = []
    var nutrientList = ""
    var filteredSearchData: [String]!
    var foodNutritionDict = Dictionary<String, Float>()
        
    @IBOutlet weak var foodTableView: UITableView!
    //have not created spinner yet
    //@IBOutlet weak var spinner: UIActivityIndicatorView!
    @IBOutlet weak var foodSearchBar: UISearchBar!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        foodTableView.delegate = self
        foodTableView.dataSource = self
        
        print("Food VC is loaded -------------------------")
        
        foodSearchBar.delegate = self
        filteredSearchData = foodsInSeason
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.getFoodsInSeason(state: self.state, currentMonth: self.currentMonth, completion: {foods in
                self.foodsInSeason = foods
                    DispatchQueue.main.async {
                        print("Foods in season: \(self.foodsInSeason)")
                        let nutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[0])
                        print("nutrients for \(self.foodsInSeason[0]) are: \(nutrients)")
                        self.nutrientsData = nutrients
                        self.numNutrients = nutrients.count
                        self.foodTableView.reloadData()
                    }
                }
            )
        }
        print("nutrient dictionary is \(foodNutritionDict) =============")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if (searching){
            return searchFood.count
        }else{
            return self.foodsInSeason.count        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let foodCell = foodTableView.dequeueReusableCell(withIdentifier: "foodCell")! as! FoodCell
        if searching {
            let currentFood = searchFood[indexPath.row]
            foodCell.foodTitlelabel.text = currentFood
            
            //populate image
            let lowerCasedFood = currentFood.lowercased()
            if let lowerCasedFood = UIImage(named: lowerCasedFood){
                foodCell.foodImageView.image = lowerCasedFood
            } else{
                foodCell.foodImageView.image = UIImage(named: "defaultFood")
            }
            
            //try to find nutrients
            let nutrients = self.getFoodNutrientData(forFood: self.searchFood[indexPath.row])
            for nutrient in nutrients{
                nutrientList.append(nutrient.nutrientName)
            }
            foodCell.foodNutrientsLabel.text = nutrientList
            //print("list of nutrients is: \(nutrientList)")
            
        }else{
            let currentFood = foodsInSeason[indexPath.row]
            foodCell.foodTitlelabel.text = currentFood
            
            //populate image
            let lowerCasedFood = currentFood.lowercased()
            if let lowerCasedFood = UIImage(named: lowerCasedFood){
                foodCell.foodImageView.image = lowerCasedFood
            } else{
                foodCell.foodImageView.image = UIImage(named: "defaultFood")
            }
            
            //try to find nutrients
            let nutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[indexPath.row])
            for nutrient in nutrients{
                nutrientList.append(nutrient.nutrientName)
                foodNutritionDict.updateValue(nutrient.value, forKey: nutrient.nutrientName)
                print("testing for dictionary print: \(nutrient.nutrientName)")
                print ("testing for value \(nutrient.value)")
           }
            foodCell.foodNutrientsLabel.text = nutrientList
            //print("list of nutrients is: \(nutrientList)")
        }
        print ("updated food dictionary is: \(foodNutritionDict)")
        return foodCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath){
        //let destinationVC = segue.destination as? DetailedFood
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "DetailedFood") as? DetailedFood
        navigationController?.pushViewController(vc!, animated: true)
        
        let currentFood = foodsInSeason[indexPath.row]
        vc?.contentText = currentFood
        
        let lowerCasedFood = currentFood.lowercased()
        if let lowerCasedFood = UIImage(named: lowerCasedFood){
            vc!.dFoodImage = lowerCasedFood
        } else{
            vc!.dFoodImage = UIImage(named: "defaultFood")!
        }
        
        let nutrients = self.getFoodNutrientData(forFood: currentFood)
        vc!.dNutrient = nutrientList
        //
        //if let detailedVC = storyboard?.instantiateViewController(withIdentifier: "DetailedFood") as? DetailedFood{
        //   detailedVC.dFoodName = "hi from tableView instantiating VC"
         //   self.navigationController?.pushViewController(detailedVC, animated: true)
        //}
        //if segue.identifier == "segueFoodCell"{
        //    let destinationVC = segue.destination as? DetailedFood}        //let testIndex = "hi at \(indexPath.row)"
        //performSegue(withIdentifier: "segueFoodCell", sender: nil)
        //if let foodData = self.foodData {
         //   let detailedFood = DetailedFood()
        //}
    }
    
    var searchFood = [String]()
    var searching = false
    //================================================= search bar
//func foodSearchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        //searchFood = foodsInSeason.filter({$0.prefix(searchText.count) == searchText})
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        var searchRequest = searchBar.text
        searching = true
        filteredSearchData = []
        if searchRequest == "" {
            filteredSearchData = foodsInSeason
        } else{
            for food in foodsInSeason{
                if food.lowercased().contains(searchRequest!.lowercased()){
                    filteredSearchData.append(food)
                }
            }
        }
        self.foodTableView.reloadData()
    }
    //------------------------------------
    
    typealias FoodInfo = (String, Int, Int)
    
    private var db = Firestore.firestore()
    private var nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
    var state: String = "Missouri"
    var currentMonth: Int = 7
    var foodsInSeason: [String] = []
    func getFoodsInSeason(state: String,
                          currentMonth: Int,
                          completion: @escaping (_ foods:[String]) -> Void) {
        var foodsInSeason = [String]()
        db.collection("States").document(state).collection("Produce").whereField("begin", isLessThanOrEqualTo: currentMonth).getDocuments() { (querySnapshot, err) in
            if let err = err {
                print("Error getting documents: \(err)")
            } else {
                for document in querySnapshot!.documents {
                    if let data = try?  JSONSerialization.data(withJSONObject: document.data(), options: []) {
                        if let food = try? JSONDecoder().decode(FBSeasonalFood.self, from: data) {
                            if food.end > currentMonth {
                                foodsInSeason.append(food.name)
                            }
                        }
                    }
                }
                completion(foodsInSeason)
            }
        }
    }
    
    /// firebaseCall() is a function to test the connection to Firebase. Mostly used in configuration and debugging.
    func firebaseCall() {
        db.collection("States").document("Missouri").collection("May").getDocuments() { (querySnapshot, err) in
            if let err = err {
                print("Error getting documents: \(err)")
            } else {
                for document in querySnapshot!.documents {
                    print("\(document.documentID) => \(document.data())")
                }
            }
        }
    }
    
    /// This function writes data to the Firebase database, specifically foods and the beginning and end months to their seasons
    /// - Parameters:
    ///   - forState: String representing the state that the data is for
    ///   - foodData: array of FoodInfo tuples representing the data to be written to the database
    func writeFoodDataToFirebase(forState state:String, foodData:[FoodInfo]) {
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
    
    func getNutrientDataWithFdcId(fdcId: Int) -> LabelNutrients {
        let fdcId = "2015943"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(nutritionAPIKey)")
        var nutrients: LabelNutrients
        do {
            let data = try Data(contentsOf: requestUrl!)
            print(data)
            let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
            nutrients = theData.labelNutrients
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
            if let nutrientData = theData.foods[0].foodNutrients {
                nutrientList = nutrientData
            }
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
}
