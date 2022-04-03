//
//  RecipeCell.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit

class RecipeCell: UITableViewCell {

    @IBOutlet weak var recipeImageView: UIImageView!
    @IBOutlet weak var recipeTitleLabel: UILabel!
    @IBOutlet weak var favoritesButton: FavoritesButton!
    var recipeId: Int!
}
