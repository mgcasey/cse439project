//
//  NutritionStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation

// MARK: Structs for /food/{fcdId} requests

struct NutritionAPIFDCIdResults : Decodable {
    let foodComponents:[String]?
    let foodAttributes:[FoodAttribute]?
    let foodPortions: [String]?
    let fdcId: Int
    let description: String
    let foodNutrients: [FoodNutrient]?
    let foodClass: String?
    let brandedFoodCategory: String?
    let ingredients: String?
    let servingSize: Float?
    let servingSizeUnit: String?
    let labelNutrients:LabelNutrients
//    let gtinUpc: String
//    let marketCountry: String
//    let publicationDate: String
//    let dataType: String // maybe make enum?
//    let modifiedDate: String // should we convert this to date?
//    let availableDate: String // same with this one
//    let brandOwner: String
//    let brandName: String
//    let dataSource: String
//    let packageWeight: String
//    let foodUpdateLog:[FoodUpdate]?
    // may need to find a way to use Codable to get the list of nutrients? Not sure
    
    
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

//struct FoodUpdate: Decodable {
//    let foodComponents:[String]?
//    let foodAttributes:[FoodAttribute]?
//    let foodPortions: [String]?
//    let fdcId: Int?
//    let description: String?
//    let publicationDate: String?
//    let foodNutrients: [FoodNutrient]?
//    let dataType: String?
//    let foodClass: String?
//    let modifiedDate: String?// should we convert this to date?
//    let availableDte: String? // same with this one
//    let brandOwner: String?
//    let brandName: String?
//    let subbrandName: String?
//    let dataSource: String?
//    let brandedFoodCategory: String?
//    let gtinUpc: String?
//    let ingredients: String?
//    let marketCountry: String?
//    let servingSize: Float?
//    let servingSizeUnit: String?
//    let packageWeight: String?
//    let notaSignificantSourceOf: String?
//}

struct LabelNutrients: Decodable, Equatable {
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
    let potassium: NutrientValue?
    let calories: NutrientValue?
    
    static func ==(lhs: LabelNutrients, rhs: LabelNutrients)-> Bool {
        return lhs.calories?.value == rhs.calories?.value
    }
    
}

struct NutrientValue : Decodable {
    let value: Float
}


// MARK: Structs for /foods/search

struct NutritionAPIFoodSearchResults : Decodable {
    let totalHits: Int?
    let currentPage: Int?
    let totalPages: Int?
    let pageList: [Int]?
    let foodSearchCriteria:searchCriteria
    let foods: [Food]
    
}



struct searchCriteria: Decodable {
    let query: String
    let generalSearchInput: String?
    let pageNumber: Int?
    let numberOfResultsPerPage: Int?
    let pageSize: Int?
    let requireAllWords: Bool?
}

struct Food: Decodable {
    let fdcId: Int
    let description: String
    let lowercaseDescription: String
    let commonNames: String?
    let additionalDescriptions: String?
    let dataType: String?
    let foodCode: Int?
    let publishedDate: String?
    let foodCategory: String?
    let foodCategoryId:Int?
    let allHighlightFields: String?
    let score: Float?
    let foodNutrients: [SearchNutrient]?
    let finalFoodInputFoods: [FinalFoodInputFood]

}

struct SearchNutrient: Decodable, Equatable {
    let nutrientId: Int
    let nutrientName: String
    let nutrientNumber: String?
    let unitName: String
    let value: Float
    let rank: Int?
    let foodNutrientId: Int?
    
    static func ==(lhs: SearchNutrient, rhs: SearchNutrient)-> Bool {
        return lhs.nutrientId == rhs.nutrientId && lhs.value == rhs.value
    }
}

struct FinalFoodInputFood : Decodable {
    let foodDescription: String?
    let gramWeight: Int?
    let id: Int?
    let portionCode: String?
    let portionDescription: String?
    let unit: String?
    let rank: Int?
    let srCode: Int?
    let value: Float?
}

struct FirebaseFood {
    let name: String
}


struct DisplayNutrient: Decodable {
    let nutrientId: Int
    let nutrientName: String
    let unitName: String
    let value: Float
}


