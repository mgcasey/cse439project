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
        self.spinner.startAnimating()
        DispatchQueue.global(qos: .userInitiated).async {
//            self.setFoodsInSeason(completion: { success in
//                                  if success {
//                                      print("SETTING was successful")
//                                    print(self.foodsInSeason)
////                                    self.recipeTableView.reloadData()
////                                    self.fetchRecipesData()
//                                  } else {
//                                      print("setting was not successful")
//                                  }
//                              })
            self.fetchRecipesData()
            self.cacheRecipeImages()
            DispatchQueue.main.async {
                print("UPDATING")
                self.recipeTableView.reloadData()
                self.spinner.stopAnimating()
            }
        }

    
    }
    
    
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
    
    /// This function sets the foods in season variable once the state has been set.
    func setFoodsInSeason(completion: @escaping (_ success: Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            self.getFoodsInSeason(forState: self.state, currentMonth: self.currentMonth, completion: {foods in
                self.foodsInSeason = foods
                if self.foodsInSeason.isEmpty {
                    noFoodsInSeasonError(view: self)
                    completion(false)
                }
                else {
                    // should i have main inside a completion block?
                    DispatchQueue.main.async {
                        print("Foods in season: \(self.foodsInSeason)")
//                        let nutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[0])
//                        print("nutrients for \(self.foodsInSeason[0]) are: \(nutrients)")
                        self.fetchRecipesData()
                        completion(true)
                    }
                }
            })
        }
    }
    
    
    /// Fetches the general recipe data for all recipes that match some of the seasonal ingredients passed in
    func fetchRecipesData() {
        print("FETCHING")
        let julySeasonal = "apples,+beans,+blackberries,+cantaloupes,+cucumbers,+eggplant,+herbs,+nectarines,+peaches,+peppers,+potatoes,+raspberries,+squash,+tomatoes"
//        print(self.foodsInSeason)
//        var seasonalFoods = ""
//        for food in self.foodsInSeason {
//            print("in loop")
//            seasonalFoods += "\(food)+"
//        }
//        print("SEASONAL FOODS STRING \(seasonalFoods)")
//        let numberOfFoods = String(self.foodsInSeason.count)
        let numberOfFoods = "14"
        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(apiKey)&ingredients=\(julySeasonal)&number=\(numberOfFoods)")
        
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
            print("FINISHED FETCHING")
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
        
        if let recipesData = self.recipesData {
            let detailedRecipe = DetailedRecipe()
            detailedRecipe.name = recipesData[indexPath.row].title
            detailedRecipe.image = recipeImageCache[indexPath.row]
            detailedRecipe.recipeId = recipesData[indexPath.row].id
            print("RECIPE ID, \(detailedRecipe.recipeId)")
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
