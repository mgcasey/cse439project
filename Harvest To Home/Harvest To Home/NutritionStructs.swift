//
//  NutritionStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation


struct NutritionAPIFoodResults : Decodable {
    let foodComponents:[String]?
    let foodAttributes:[FoodAttribute]
    let foodPortions: [String]?
    let fdcId: Int
    let description: String
    let publicationDate: String
    let foodNutrients: [FoodNutrient]
    let dataType: String // maybe make enum?
    let foodClass: String
    let modifiedDate: String // should we convert this to date?
    let availableDate: String // same with this one
    let brandOwner: String
    let brandName: String
    let dataSource: String
    let brandedFoodCategory: String
    let gtinUpc: String
    let ingredients: String
    let marketCountry: String
    let servingSize: Float
    let servingSizeUnit: String
    let packageWeight: String
    let foodUpdateLog:[FoodUpdate]?
    // may need to find a way to use Codable to get the list of nutrients? Not sure
    let labelNutrients:LabelNutrients
    
}


struct FoodAttribute: Decodable {
    let id: Int
    let value: Int
    let name: String
}

struct FoodNutrient: Decodable {
    let type: String
    let nutrient:Nutrient
    let foodNutrientDerivation:FoodNutrientDerivation
    let id: Int
    let amount: Float
}

struct Nutrient: Decodable {
    let id: Int
    let number: String
    let name: String
    let rank: Int
    let unitName: String
}

struct FoodNutrientDerivation: Decodable {
    let id: Int
    let code: String
    let description: String
}

struct FoodUpdate: Decodable {
    let foodComponents:[String]?
    let foodAttributes:[FoodAttribute]?
    let foodPortions: [String]?
    let fdcId: Int?
    let description: String?
    let publicationDate: String?
    let foodNutrients: [FoodNutrient]?
    let dataType: String?
    let foodClass: String?
    let modifiedDate: String?// should we convert this to date?
    let availableDte: String? // same with this one
    let brandOwner: String?
    let brandName: String?
    let subbrandName: String?
    let dataSource: String?
    let brandedFoodCategory: String?
    let gtinUpc: String?
    let ingredients: String?
    let marketCountry: String?
    let servingSize: Float?
    let servingSizeUnit: String?
    let packageWeight: String?
    let notaSignificantSourceOf: String?
}

struct LabelNutrients: Decodable {
    let fat: NutrientValue?
    let saturatedFat: NutrientValue?
    let transFat: NutrientValue?
    let cholesterol: NutrientValue?
    let sodium: NutrientValue?
    let carbohydrates: NutrientValue?
    let fiber: NutrientValue?
    let sugars: NutrientValue?
    let protein: NutrientValue?
    let calcium: NutrientValue?
    let iron:NutrientValue?
    let calories: NutrientValue?
    
}

struct NutrientValue : Decodable {
    let value: Float
}


struct NutritionAPIResults: Decodable {
    let totalHits: Int
    let currentPage: Int
    let totalPages: Int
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
    let additionalDescriptions: String?
    let ingredients: String?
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
