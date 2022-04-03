//
//  RecipeListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit
import Firebase
//import CoreLocation
//import SwiftUI

class RecipeListVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    var recipesData: [RecipeAPIResults]?
    var recipeImageCache: [UIImage] = []
    private let db = Firestore.firestore()
    var state: String = "Missouri"
    var currentMonth: Int = 7
    var foodsInSeason: [String] = []
    

    @IBOutlet weak var recipeTableView: UITableView!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        recipeTableView.delegate = self
        recipeTableView.dataSource = self
        
        self.spinner.hidesWhenStopped = true
        self.spinner.center = CGPoint(x:self.view.bounds.size.width/2.0,y: self.view.bounds.size.height/2.0);

        self.spinner.startAnimating()
        self.foodsInSeason = FoodInfo.sharedInstance.foodsInSeason
        self.state = FoodInfo.sharedInstance.currentState
        self.currentMonth = FoodInfo.sharedInstance.currentMonth
        DispatchQueue.global(qos: .userInitiated).async {

            self.fetchRecipesData()
            self.cacheRecipeImages()
            DispatchQueue.main.async {
                self.recipeTableView.reloadData()
                self.spinner.stopAnimating()
            }
        }

    
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if (self.state != FoodInfo.sharedInstance.currentState ||
            self.currentMonth != FoodInfo.sharedInstance.currentMonth) {

            self.spinner.startAnimating()
            self.recipesData = []
            self.recipeTableView.reloadData()
            
            self.foodsInSeason = FoodInfo.sharedInstance.foodsInSeason
            self.state = FoodInfo.sharedInstance.currentState
            self.currentMonth = FoodInfo.sharedInstance.currentMonth
            DispatchQueue.global(qos: .userInitiated).async {

                self.fetchRecipesData()
                self.cacheRecipeImages()
                DispatchQueue.main.async {
                    self.recipeTableView.reloadData()
                    self.spinner.stopAnimating()
                }
            }
        }
    }
    
    /// Fetches the general recipe data for all recipes that match some of the seasonal ingredients passed in
    func fetchRecipesData() {
        var seasonal = ""
        for food in self.foodsInSeason {
            seasonal = seasonal + food.lowercased() + ",+"
        }
        seasonal = String(seasonal.dropLast(2))
        seasonal = seasonal.replacingOccurrences(of: " ", with: "%20")
        
        let numberOfFoods = self.foodsInSeason.count
        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(apiKey)&ingredients=\(seasonal)&number=\(numberOfFoods)")
        
        if let requestUrl = requestUrl {
            guard let data = try? Data(contentsOf: requestUrl)
            else {
                invalidUrlError(view: self)
                return
            }
            guard let tempRecipesData = try? JSONDecoder().decode([RecipeAPIResults].self, from:data)
            else {
                failedToFetchDataError(view: self)
                return
            }
            self.recipesData = tempRecipesData
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.recipesData?.count ?? 0
    }
    
    
    
    /// When generating a table cell program hits this method and sets the image and title of cell
    /// - Parameters:
    ///   - tableView: tableview
    ///   - indexPath: indexpath
    /// - Returns: generated table cell
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let recipe = recipeTableView.dequeueReusableCell(withIdentifier: "Recipe", for: indexPath) as! RecipeCell
        if let recipesData = self.recipesData {
            recipe.recipeTitleLabel.text = recipesData[indexPath.row].title
            recipe.recipeImageView?.image = recipeImageCache[indexPath.row]
            recipe.favoritesButton.recipeId = recipesData[indexPath.row].id
            recipe.favoritesButton.recipeTitle = recipesData[indexPath.row].title
//            let favoriteButtonFrame = CGRect(x: 0, y: 0, width: 40, height: 20)
//            let favoriteButton = CheckBox(frame: favoriteButtonFrame)
            recipe.favoritesButton.addTarget(recipe.favoritesButton, action:#selector(FavoritesButton.addToFavorites(sender:)), for: UIControl.Event.touchUpInside)
        }
        
        return recipe
    }
    
    /// When a row is clicked then generate the recipe details page
    /// - Parameters:
    ///   - tableView: tableview
    ///   - indexPath: index path
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if let recipesData = self.recipesData {
            let detailedRecipe = DetailedRecipe()
            detailedRecipe.name = recipesData[indexPath.row].title
            detailedRecipe.image = recipeImageCache[indexPath.row]
            detailedRecipe.recipeId = recipesData[indexPath.row].id
            navigationController?.pushViewController(detailedRecipe, animated: true)
        }
    }
    
    
    
    /// Caches images so they don't need to be queried each time. If there is no image available it should load a plain black image
    func cacheRecipeImages() {
        if let recipesData = recipesData {
            recipeImageCache.removeAll()
                for recipe in recipesData {
                    let url = URL(string: recipe.image)
                    let image = try? Data(contentsOf: url!)
                    if let image = image {
                        let recipeImage = UIImage(data: image)
                        recipeImageCache.append(recipeImage!)
                    } else {
                        let blankImage = UIImage(named: "BlankImage")
                        if let blankImage = blankImage {
                            recipeImageCache.append(blankImage)
                        }
                    }
                }
        }
    }
}
