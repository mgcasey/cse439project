//
//  RecipeAPIFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/18/22.
//

import Foundation

class RecipeAPIFunctions {
    
    /// Fetches the general recipe data for all recipes that match some of the seasonal ingredients passed in
    /// - Parameters:
    ///   - foods: array of strings representing all the foods in season
    ///   - numberOfFoods: number of foods in season, to be passed to recipe API call
    /// - Returns: Array of Recipe API Results
    func fetchRecipesData(forFoodsInSeason foods: [String], numberOfFoods: Int) -> [RecipeAPIResults] {
        var seasonal = ""
        
        var recipeList = [RecipeAPIResults]()
        for food in foods {
            seasonal = seasonal + food.lowercased() + ",+"
        }
        seasonal = String(seasonal.dropLast(2))
        seasonal = seasonal.replacingOccurrences(of: " ", with: "%20")
        
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(APIKeys.sharedInstance.recipeAPIKey)&ingredients=\(seasonal)&number=\(numberOfFoods)")
        
        if let requestUrl = requestUrl {
            guard let data = try? Data(contentsOf: requestUrl)
            else {
                invalidUrlError(view: self)
                return recipeList
            }
            guard let tempRecipesData = try? JSONDecoder().decode([RecipeAPIResults].self, from:data)
            else {
                failedToFetchDataError(view: self)
                return recipeList
            }
            recipeList = tempRecipesData
            return recipeList
        }
    }
}
