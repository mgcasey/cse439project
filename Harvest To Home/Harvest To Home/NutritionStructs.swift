//
//  NutritionStructs.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/3/22.
//

import Foundation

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
