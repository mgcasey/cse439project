//
//  FavoritesButton.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 4/3/22.
//

import UIKit

class FavoritesButton: UIButton {
    let userDefaults = UserDefaults.standard

    var recipeId: Int!
    var recipeTitle: String!
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    @objc func addToFavorites(sender: FavoritesButton) {
        let recipeId = sender.recipeId
        let dataEnc = try? JSONEncoder().encode(recipeId)
        let filledStar = UIImage(systemName: "star.fill")
        let unfilledStar = UIImage(systemName: "star")
        sender.setImage(filledStar, for: UIControl.State.normal)
        userDefaults.set(dataEnc, forKey: sender.recipeTitle)
        print("user defaults \(userDefaults)")
    }
    
}
