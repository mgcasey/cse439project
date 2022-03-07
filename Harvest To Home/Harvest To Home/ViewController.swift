//
//  ViewController.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import UIKit
import Firebase
//import FirebaseFirestoreTarget

class ViewController: UIViewController {
    
    // Name of food, month that begins season, month that ends season
    typealias FoodInfo = (String, Int, Int)
    
    private var db = Firestore.firestore()
    private var recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
    private var nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
<<<<<<< HEAD
    var state: String = "California"
    var currentMonth: Int = 5
=======
    var state: String = "Missouri"
    var currentMonth: Int = 2
>>>>>>> 7d8071a683a267765a1d556db4226a6f1b2289ac
    var foodsInSeason: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        

        
        DispatchQueue.global(qos: .userInitiated).async {
            self.getFoodsInSeason(state: self.state, currentMonth: self.currentMonth, completion: {foods in
                self.foodsInSeason = foods
                if self.foodsInSeason.isEmpty {
                    noFoodsInSeasonError(view: self)
                } else {
                    // should i have main inside a completion block?
                    DispatchQueue.main.async {
                        print("Foods in season: \(self.foodsInSeason)")
                        let nutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[0])
                        print("nutrients for \(self.foodsInSeason[0]) are: \(nutrients)")

                    }
                }
                
                
            })
            



        }
        
        print("Foods in season: \(self.foodsInSeason)")

        
        
/** Here's an example of a list of food data to be loaded into firebase. You create an array of
 FoodInfo tuples, with the name of the food first, the month that begins its season, and then the month that ends its season.*/

//        let mo_foods = [("apples", 6, 12), ("apricots", 6, 7), ("blackberries", 6, 9), ("blueberries", 6, 10), ("cantaloupe", 6, 11), ("cherries", 5, 7), ("gooseberries", 5, 7), ("table grapes", 7,11), ("wine grapes", 7, 11), ("nectarines", 6, 9), ("peaches", 6, 10), ("pears", 7, 11), ("plums", 6, 11), ("black raspberries", 6, 7), ("red raspberries", 6, 11), ("strawberries", 5, 9), ("watermelon", 6, 11), ("artichokes", 7,9), ("asparagus", 3,7), ("lima beans", 7, 10), ("snap beans", 6, 11), ("beets", 5, 12), ("broccoli", 5, 12), ("brussels sprouts", 5, 6), ("cabbage", 5, 11), ("carrots", 6, 11), ("cauliflower", 5, 12), ("cucumbers", 5, 11), ("eggplant", 6, 11), ("garlic", 6, 12), ("greens", 5, 12), ("horseradish", 6, 12), ("kohlrabi", 5, 11), ("leeks", 5, 9), ("lettuce", 4, 12), ("okra", 6, 11), ("dry onions", 5, 12), ("green onions", 4, 11), ("green peas", 4, 12), ("southern peas", 7, 11), ("bell peppers", 7, 11), ("hot peppers", 7, 11), ("popcorn", 8, 12), ("potatoes", 6, 12), ("pumpkins", 7, 12), ("radishes", 5, 11), ("rhubarb", 5, 11), ("spinach", 3, 12), ("summer squash", 5, 11), ("winter squash", 7, 12), ("sweet corn", 6, 10), ("sweet potatoes", 8, 12), ("tomatoes", 5, 11), ("turnips", 5, 12)]

        
//        let az_foods = [("Apricots", 6, 7), ("Arugula", 11, 12), ("Avacado", 5, 5), ("Beets", 1, 12), ("Blackberries", 7, 8), ("Black Eyed Peas", 7, 9), ("Bok Choy", 4, 12), ("Broccoli", 1, 6), ("Cabbage", 1, 6), ("Carrots", 1, 12), ("Cauliflower", 1, 6), ("Celery", 1, 6), ("Chard", 4, 12), ("Cilantro", 1, 12), ("Cucumbers", 6, 12), ("Eggplant", 7, 12), ("English Peas", 4, 12), ("Fennel", 1, 12), ("Grapefruit", 1, 6), ("Kale", 1, 4), ("Kohlrabi", 1, 12), ("Leeks", 1, 6), ("Lemons", 1, 10), ("Lettuce", 1, 12), ("Lima Beans", 7, 8), ("Mandarins", 1, 5), ("Navel Orange", 1, 4), ("Nectarines", 6, 7), ("Okra", 7, 9), ("Olallieberries", 6, 8), ("Parsley", 1, 6), ("Peaches", 7, 8), ("Peppers", 7, 12), ("Potatoes", 6, 7), ("Pumpkins", 10, 10), ("Radishes", 1, 12), ("Raspberries", 7, 10), ("Snap Peas", 4, 12), ("Spinach", 1, 6), ("Strawberries", 1, 8), ("String Beans", 6, 9), ("Summer Squash", 6, 9), ("Sweet Onions", 4, 6), ("Sweet Potatoes", 6, 7), ("Tomatoes", 7, 11), ("Turnips", 4, 12), ("Valencia Orange", 6, 7), ("Yellow Wax Beans", 6, 10)]
        
//        writeFoodDataToFirebase(forState: self.state, foodData: az_foods)

    }
    
    
    
// MARK: Firebase Methods
    
    /// This function queries Firestore to retrieve all of the seasonal foods for the passed in month and state. The return will be an array of strings of all of the foods' names.
    /// - Parameters:
    ///   - state: a String representing the state that the user is currently in
    ///   - currentMonth: an Int representing the current month of where the user is
    /// - Returns: an array of Strings that consists of the names of all the foods currently in season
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
    
    
    
// MARK: Recipe API Methods
    
    func getRecipeDetails(recipeId: Int) {
//        let recipeId = "664689"
//        https://api.spoonacular.com/recipes/716429/information?includeNutrition=false
//        let apiKey ="a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(recipeId)/information?apiKey=\(recipeAPIKey)&includeNutrition=false")
        
        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode(RecipeDetails.self, from:data)
        print(theData)
    }
    
    
    func recipeAPICall() {
        //spoonacular api use for recipes: https://spoonacular.com/food-api/docs
        //api key = a5c5ba3605644bdda0cdd175fcd4416f
        //DISCLAIMER -- we have a limit of 150 points per day on free account, this will likely run out quick? so test sparingly
//        https://api.spoonacular.com/recipes/findByIngredients
        let julySeasonal = "apples,+beans,+blackberries,+cantaloupes,+cucumbers,+eggplant,+herbs,+nectarines,+peaches,+peppers,+potatoes,+raspberries,+squash,+tomatoes"
        let numberOfFoods = "14"
        
//        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(recipeAPIKey)&ingredients=\(julySeasonal)&number=\(numberOfFoods)")
        
        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode([RecipeAPIResults].self, from:data)
        print(theData[1])
        getRecipeDetails(recipeId: theData[1].id)
    }
    
    
    
    
// MARK: Nutrition API Methods
    
    
    
    /// This function calls the USDA Nutrition API using an FDC ID, which is a unique Int that represents a unique item of food in the USDA's API system.
    /// - Parameter fdcId: An Int representing a unique identifier for a food item in the USDA's API system.
    /// - Returns: A list of LabelNutrients, which includes the name of the nutrients as well as their values.
    func getNutrientDataWithFdcId(fdcId: Int) -> LabelNutrients {
//        let fdcId = "2015943"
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
    
    
    
    //    /// This function converts the output of SearchNutrient into a usable format for displaying the nutrients on screen.
    //    /// - Parameter forNutrients: The array of SearchNutrient objects that need to be converted into DisplayNutrient objects
    //    /// - Returns: An array of DisplayNutrient objects that do not have optional types and can thus be used more easily in displaying information.
    //    func getNonOptionalNutrients(forNutrients: [SearchNutrient]) -> [DisplayNutrient]{
    //
    //        var displayNutrients = [DisplayNutrient]()
    //
    //        for nutrient in forNutrients {
    //            let displayNutrient = DisplayNutrient(nutrientId: nutrient.nutrientId, nutrientName: nutrient.nutrientName, unitName: nutrient.unitName, value: nutrient.value)
    //
    //            displayNutrients.append(displayNutrient)
    //        }
    //
    //        return displayNutrients
    //
    //    }

}

