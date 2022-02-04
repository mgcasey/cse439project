//
//  RecipeStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation

struct RecipeAPIResults: Decodable {
    let title: String
    let usedIngredients: [Ingredient]
    let usedIngredientCount: Int
}

struct Recipe: Decodable {
    let title: String
    let usedIngredients: [Ingredient]
    let usedIngredientCount: Int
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

