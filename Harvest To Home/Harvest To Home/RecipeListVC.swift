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
    let recipeAPIFunctions = RecipeAPIFunctions()
    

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

            self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
            
            
            
            self.cacheRecipeImages()
            DispatchQueue.main.async {
                
                if self.recipesData == nil {
                    self.failedToFetchDataError(view: self)
                }
                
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

                self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
                self.cacheRecipeImages()
                DispatchQueue.main.async {
                    self.recipeTableView.reloadData()
                    self.spinner.stopAnimating()
                }
            }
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
        }
        
        return recipe
    }
    
    
    /// When a row is clicked then generate the recipe details page
    /// - Parameters:
    ///   - tableView: tableview
    ///   - indexPath: index path
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        recipeTableView.deselectRow(at: indexPath, animated: true)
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
