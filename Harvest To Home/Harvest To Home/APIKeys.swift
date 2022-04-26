//
//  APISingleton.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/17/22.
//

import Foundation

class APIKeys {
    static let sharedInstance = APIKeys()
    var recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
//    var recipeAPIKey = "c7d7094416ff4674a5bba9c4c74b48ab" //<- second API key only for testing purposes
//    var recipeAPIKey = "3bcd4eedbc664c08b7c00a713550dc06" // <- third API key for testing
    var nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
}
