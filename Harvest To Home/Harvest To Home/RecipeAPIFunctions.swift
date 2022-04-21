//
//  RecipeAPIFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/18/22.
//

import Foundation
import UIKit
import SwiftUI

class RecipeAPIFunctions {
    
    /// Fetches the general recipe data for all recipes that match some of the seasonal ingredients passed in
    /// - Parameters:
    ///   - foods: array of strings representing all the foods in season
    ///   - numberOfFoods: number of foods in season, to be passed to recipe API call
    /// - Returns: Array of Recipe API Results
    func fetchRecipesData(forFoodsInSeason foods: [String], numberOfRecipes: Int) -> [RecipeAPIResults] {
        var seasonal = ""
        
        var recipeList = [RecipeAPIResults]()
        for food in foods {
            seasonal = seasonal + food.lowercased() + ",+"
        }
        seasonal = String(seasonal.dropLast(2))
        seasonal = seasonal.replacingOccurrences(of: " ", with: "%20")
        
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(APIKeys.sharedInstance.recipeAPIKey)&ingredients=\(seasonal)&number=\(numberOfRecipes)")
        
        if let requestUrl = requestUrl {
            guard let data = try? Data(contentsOf: requestUrl)
            else {
                return recipeList
            }
            guard let tempRecipesData = try? JSONDecoder().decode([RecipeAPIResults].self, from:data)
            else {
                return recipeList
            }
            recipeList = tempRecipesData
        }
        
        return recipeList
    }
    
    
    /// Gets the information for a specific recipe so that the detailed view can be filled in
    /// - Parameter recipeId: id for the desired detail view
    /// - Returns: all the details associated with the recipe, like the steps, ingredients, and more
    func fetchDetailedRecipeInfo(forRecipeId recipeId: Int) -> RecipeDetails? {
        //https://api.spoonacular.com/recipes/716429/information?includeNutrition=false
        
        var recipeDetailsData: RecipeDetails? = nil
        
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(recipeId)/information?apiKey=\(APIKeys.sharedInstance.recipeAPIKey)&includeNutrition=false")
        if let requestUrl = requestUrl {
            do {
                let data = try Data(contentsOf: requestUrl)
                recipeDetailsData = try JSONDecoder().decode(RecipeDetails.self, from: data)
            }
            catch let DecodingError.dataCorrupted(context) {
                    print(context)
                } catch let DecodingError.keyNotFound(key, context) {
                    print("Key '\(key)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
//                    failedToFetchDataError(view: self)
                } catch let DecodingError.valueNotFound(value, context) {
                    print("Value '\(value)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
//                    failedToFetchDataError(view: self)
                } catch let DecodingError.typeMismatch(type, context)  {
                    print("Type '\(type)' mismatch:", context.debugDescription)
                    print("codingPath:", context.codingPath)
//                    failedToFetchDataError(view: self)
                } catch {
                    print("error: ", error)
//                    invalidUrlError(view: self)
                }
            
        }
        
        return recipeDetailsData
        
    }
    
}
