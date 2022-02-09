//
//  RecipeStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation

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

struct RecipeDetails: Decodable {
    let id: Int
    let title: String
    let image: String
    let imageType: String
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
//    let analyzedInstructions: [String?]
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
}

//"title": "Apple Or Peach Strudel",
//"unusedIngredients": [],
//"usedIngredientCount": 1,
//"usedIngredients": [
//    {
//        "aisle": "Produce",
//        "amount": 6.0,
//        "id": 9003,
//        "image": "https://spoonacular.com/cdn/ingredients_100x100/apple.jpg",
//        "meta": [],
//        "name": "apples",
//        "original": "6 large baking apples",
//        "originalName": "baking apples",
//        "unit": "large",
//        "unitLong": "larges",
//        "unitShort": "large"
//    }
//]

struct Ingredient: Decodable {
    let aisle: String
    let amount: Float
    let id: Int
    let image: String?
//    let meta: []
    let original: String?
    let originalName: String?
    let unit: String
    let unitLong: String?
    let unitShort: String?
}

