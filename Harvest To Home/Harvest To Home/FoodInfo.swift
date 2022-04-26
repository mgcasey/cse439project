//
//  FoodInfo.swift
//  Harvest To Home
//
//  Created by Michael Casey on 3/28/22.
//

import Foundation
import UIKit

class FoodInfo {
    static let sharedInstance = FoodInfo()
    var foodsInSeason = [String]()
    var currentState = "Missouri"
    var currentMonth = 1
    var stateHasChanged = false
    var widgetRecipe: RecipeForWidget? = nil
}
