//
//  RecipeStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation

//this is a class for the storyboard
//I know it looks the same as the struct but I think I need it to be var?
//we can discuss later in class if there are issues with it

import UIKit
class RecipeforStoryboard {
    var recipeImage: UIImage
    var recipeTitle: String
    
    init(recipeImage: UIImage, recipeTitle: String){
        self.recipeImage = recipeImage
        self.recipeTitle = recipeTitle
    }
    
}

struct RecipeAPIResults: Decodable {
    let title: String
    let id: Int
    let image: String
    let usedIngredients: [Ingredient]
    let usedIngredientCount: Int
}

struct Recipe: Decodable {
    let title: String
    let usedIngredients: [Ingredient]
    let usedIngredientCount: Int
}

struct RecipeDetails: Decodable, Equatable {
    let id: Int
    let title: String
    let image: String
    let imageType: String
    let summary: String?
    let servings: Int
    let readyInMinutes: Int
    let license: String
    let sourceName: String
    let sourceUrl: String
    let spoonacularSourceUrl: String
    let aggregateLikes: Int
    let healthScore: Double
    let spoonacularScore: Double
    let pricePerServing: Double
    let analyzedInstructions: [AnalyzedInstructions]?
    let cheap: Bool
    let creditsText: String
    let cuisines: [String?]
    let dairyFree: Bool
    let diets: [String?]
    let gaps: String
    let glutenFree: Bool?
    let instructions: String?
    let ketogenic: Bool?
    let lowFodmap: Bool?
    let occasions: [String?]
    let sustainable: Bool?
    let vegan: Bool?
    let vegetarian: Bool?
    let veryHealthy: Bool?
    let veryPopular: Bool?
    let whole30: Bool?
    let weightWatcherSmartPoints: Int?
    let dishTypes: [String?]
    let extendedIngredients: [Ingredient]?
    
    static func ==(lhs: RecipeDetails, rhs: RecipeDetails)-> Bool {
        return lhs.id == rhs.id && lhs.title == rhs.title && lhs.image == rhs.image
    }
}

struct Ingredient: Decodable {
    let aisle: String?
    let amount: Float?
    let id: Int?
    let name: String?
    let image: String?
//    let meta: []
    let original: String?
    let originalName: String?
    let unit: String?
    let unitLong: String?
    let unitShort: String?
    let measures: measurement?
}

struct measurement: Decodable {
    let us: measurementDetails 
}

struct measurementDetails: Decodable {
    let amount: Float
    let unitLong: String
    let unitShort: String
}

struct AnalyzedInstructions: Decodable {
    let name: String
    let steps: [InstructionStep]?
}

struct InstructionStep: Decodable {
    let equipment: [Equipment]?
    let ingredients: [Ingredient]?
    let number: Int
    let step: String
}

struct Equipment: Decodable {
    let id: Int
    let image: String?
    let name: String
    let temperature: Temperature?
}

struct Temperature: Decodable {
    let number: Double
    let unit: String
}


public struct RecipeForWidget {
    let apiResults: RecipeAPIResults?
    let image: UIImage
    let recipeDetails: RecipeDetails?
    let deeplink: URL?
}


