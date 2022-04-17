//
//  FirebaseFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/17/22.
//

import Foundation
import Firebase
import SwiftUI

class FirebaseFunctions {
    private let db = Firestore.firestore()
//    private let recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
//    private let nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
//    var state: String
//    var currentMonth: Int
//    var foodsInSeason: [String]
    
//    init() {
//
//    }
    
    // MARK: Firebase Methods
        
        /// This function queries Firestore to retrieve all of the seasonal foods for the passed in month and state. The return will be an array of strings of all of the foods' names.
        /// - Parameters:
        ///   - state: a String representing the state that the user is currently in
        ///   - currentMonth: an Int representing the current month of where the user is
        /// - Returns: an array of Strings that consists of the names of all the foods currently in season
        func getFoodsInSeason(forState state: String,
                                currentMonth: Int,
                                completion: @escaping (_ foods:[String]) -> Void) {

            var foodsInSeason = [String]()
            db.collection("States").document(state).collection("Produce").whereField("begin", isLessThanOrEqualTo: currentMonth).getDocuments() { (querySnapshot, err) in
                if let err = err {
                    print("Error getting documents: \(err)")
                } else {
                    for document in querySnapshot!.documents {
                        guard let data = try?  JSONSerialization.data(withJSONObject: document.data(), options: []) else { return }
                        guard let food = try? JSONDecoder().decode(FBSeasonalFood.self, from: data) else { return }
                        if food.end > currentMonth {
                            foodsInSeason.append(food.name)
                        }
                    }
                    completion(foodsInSeason)
                }
            }
        }
}
