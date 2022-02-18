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

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
//        testNutrientCall()
//        foodNutrientsAPICall(foodName:"Almond Milk")
//        recipeAPICall()
//        getRecipeDetails()
        firebaseCall()
        
    }
    
    func firebaseCall() {
        let db = Firestore.firestore()
        db.collection("States").document("Missouri").collection("May").getDocuments() { (querySnapshot, err) in
            if let err = err {
                print("Error getting documents: \(err)")
            } else {
                for document in querySnapshot!.documents {
                    print("\(document.documentID) => \(document.data())")
                }
            }
            
        }
//        let MissouriDoc = Firestore.collection('States')
//            .firestore().collection("States").document("Missouri")
        
    }
    
    func getRecipeDetails(recipeId: Int) {
//        let recipeId = "664689"
//        https://api.spoonacular.com/recipes/716429/information?includeNutrition=false
        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(recipeId)/information?apiKey=\(apiKey)&includeNutrition=false")
        
        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode(RecipeDetails.self, from:data)
        print(theData)
    }
    
    func recipeAPICall() {
        //snoopacular api use for recipes: https://spoonacular.com/food-api/docs
        //api key = a5c5ba3605644bdda0cdd175fcd4416f
        //DISCLAIMER -- we have a limit of 150 points per day on free account, this will likely run out quick? so test sparingly
//        https://api.spoonacular.com/recipes/findByIngredients
        let julySeasonal = "apples,+beans,+blackberries,+cantaloupes,+cucumbers,+eggplant,+herbs,+nectarines,+peaches,+peppers,+potatoes,+raspberries,+squash,+tomatoes"
        let numberOfFoods = "14"
        
        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(apiKey)&ingredients=\(julySeasonal)&number=\(numberOfFoods)")
        
        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode([RecipeAPIResults].self, from:data)
        print(theData[1])
        getRecipeDetails(recipeId: theData[1].id)
    }
    
    func testNutrientCall() {
        print("******************** testNutrientCall **********************")
        let apiKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
        let fdcId = "2015943"
//        let fdcId = "1999631"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(apiKey)")
        do {
            let data = try Data(contentsOf: requestUrl!)
            print(data)
            let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
            print(theData)
            print(theData.labelNutrients!)
        }
        catch {
            print("error getting nutrition FCD Id data")
        }
//        let data = try! Data(contentsOf: requestUrl!)
//        let theData = try! JSONDecoder().decode(food.self, from:data)
//        print("RESULTS \(theData)")
    }
    
    func foodNutrientsAPICall(foodName:String ) {
        //usda nutrition api used, homepage: https://fdc.nal.usda.gov/
        //documenetation: https://fdc.nal.usda.gov/api-guide.html#bkmk-6
        //nutrition database api key: cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy
        //https://api.nal.usda.gov/fdc/v1/foods/search?query=apple&pageSize=2&api_key=cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy
        //curl https://api.nal.usda.gov/fdc/v1/foods/search?api_key=DEMO_KEY&query=Cheddar%20Cheese
        print("******************** foodNutrientsAPICall **********************")
//        let other = "gummy bears"
        let apiKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
        let foodNameNoSpaces = foodName.replacingOccurrences(of: " ", with: "%20")
        
//        let foodNameNoSpaces = other.replacingOccurrences(of: " ", with: "%20")
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(apiKey)&query=\(foodNameNoSpaces)&pageSize=1")
//        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy&query=Almond%20Milk&pageSize=1")
        print(requestUrl!)

        do {
            let data = try Data(contentsOf: requestUrl!)
            print(data)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            print(theData.foods)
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
       
        //fcid 45001529
//        print("data \(theData.foods[0])")
//        print("before unwrapping")
//        var filteredNutrients = [nutrients]()
//        print("here1 \(theData.foods.count)")
//        var i = 0
//        for food in theData.foods {
//
//            print(i)
//            i += 1
//            for nutrient in food.foodNutrients! {
////                print(nutrient)
//                if let nutrientName = nutrient.amount {
//                    filteredNutrients.append(nutrient)
//
//                } else {
//                }
//            }
//        }
//        print("here2")
//        let unwrappedData = unwrappedFood(title: theData.foodSearchCriteria.query, nutrients: filteredNutrients)
//        print("ehre")
//        print("UNWRAPPED data \(unwrappedData.title) \(unwrappedData.nutrients)")
    }

}

