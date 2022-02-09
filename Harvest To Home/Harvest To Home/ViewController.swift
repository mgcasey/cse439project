//
//  ViewController.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import UIKit

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        testNutrientCall()
//        foodNutrientsAPICall(foodName:"Almond Milk")
//        recipeAPICall()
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
        print(theData)
    }
    
    func testNutrientCall() {
        let apiKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
        let fdcId = "2015943"
//        let fdic = "1999631"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(apiKey)")
        do {
            let data = try! Data(contentsOf: requestUrl!)
            print(data)
            let theData = try! JSONDecoder().decode(NutritionAPIFoodResults.self, from:data)
            print(theData)
            print(theData.labelNutrients)
        }
        catch {
            print("error getting nutrition data")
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
        
        let apiKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(apiKey)&query=cheddar%20cheese&dataType=Survey%20%28FNDDS%29&pagesize=5")

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodResults.self, from:data)
            print(theData.labelNutrients)
        }
        catch {
            print("error getting video data")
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

