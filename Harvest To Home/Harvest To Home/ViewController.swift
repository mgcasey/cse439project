//
//  ViewController.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import UIKit

class ViewController: UIViewController {
    //usda nutrition api used, homepage: https://fdc.nal.usda.gov/
    //documenetation: https://fdc.nal.usda.gov/api-guide.html#bkmk-6
    //nutrition database api key: cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy
    //https://api.nal.usda.gov/fdc/v1/foods/search?query=apple&pageSize=2&api_key=cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy
    //curl https://api.nal.usda.gov/fdc/v1/foods/search?api_key=DEMO_KEY&query=Cheddar%20Cheese
    
    struct APIResults: Decodable {
        let foodSearchCriteria: searchCriteria
        let foods: [food]
    }
    
    struct searchCriteria: Decodable {
        let query: String
        let dataType: [String]?
        let pageSize: Int
        let pageNumber: Int
        let sortBy: String?
        let sortOrder: String?
    }
    
    struct food: Decodable {
        let fdcId: Int
        let dataType: String?
        let description: String
        let foodCode: Int?
        let publicationDate: String?
        let scientificName: String?
        let brandOwner: String?
        let foodNutrients: [nutrients]?
        
    }
    
    struct nutrients: Decodable {
        let number: Int?
        let name: String?
        let amount: Float?
        let unitName: String?
        let derivationCode: String?
        let derivationDescription: String?
    }
    
    struct unwrappedFood {
        let title: String
        let nutrients: [nutrients]
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        let apiKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(apiKey)&query=Broccoli")

        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode(APIResults.self, from:data)
        //fcid 45001529
        print("data \(theData.foods[0])")
        print("before unwrapping")
        var filteredNutrients = [nutrients]()
        print("here1 \(theData.foods.count)")
        var i = 0
        for food in theData.foods {
            
            print(i)
            i += 1
            for nutrient in food.foodNutrients! {
//                print(nutrient)
                if let nutrientName = nutrient.amount {
                    filteredNutrients.append(nutrient)

                } else {
                }
            }
        }
        print("here2")
        let unwrappedData = unwrappedFood(title: theData.foodSearchCriteria.query, nutrients: filteredNutrients)
        print("ehre")
        print("UNWRAPPED data \(unwrappedData.title) \(unwrappedData.nutrients)")

    }


}

