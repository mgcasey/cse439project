//
//  RecipeListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit

class RecipeListVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    var recipesData: [RecipeAPIResults]?
    
    @IBOutlet weak var recipeTableView: UITableView!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        recipeTableView.delegate = self
        recipeTableView.dataSource = self
        loadRecipeTableView()
        
        self.spinner.hidesWhenStopped = true
        self.spinner.startAnimating()
        DispatchQueue.global(qos: .userInitiated).async {
            self.fetchRecipesData()
//            self.cacheImages()
            DispatchQueue.main.async {
                self.recipeTableView.reloadData()
                self.spinner.stopAnimating()
            }
        }

    
    }
    
    func loadRecipeTableView() {
 
    }
    
    func fetchRecipesData() {
        let julySeasonal = "apples,+beans,+blackberries,+cantaloupes,+cucumbers,+eggplant,+herbs,+nectarines,+peaches,+peppers,+potatoes,+raspberries,+squash,+tomatoes"
        let numberOfFoods = "14"
        
        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(apiKey)&ingredients=\(julySeasonal)&number=\(numberOfFoods)")
        
        if let requestUrl = requestUrl {
            guard let data = try? Data(contentsOf: requestUrl)
            else {
                let alertError = UIAlertController(title: "Error: invalid url", message: "Please try again later.", preferredStyle: .alert)
                alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
                self.present(alertError, animated: true, completion: nil)
                return
            }
            guard let tempRecipesData = try? JSONDecoder().decode([RecipeAPIResults].self, from:data)
            else {
                let alertError = UIAlertController(title: "Error: failed to fetch data", message: "Check to make sure your api key is valid", preferredStyle: .alert)
                alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
                self.present(alertError, animated: true, completion: nil)
                return
            }
            self.recipesData = tempRecipesData
//            print(self.recipesData)
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        print(self.recipesData?.count ?? 0)
        return self.recipesData?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let recipe = recipeTableView.dequeueReusableCell(withIdentifier: "Recipe", for: indexPath) as! RecipeCell
        if let recipesData = self.recipesData {
            recipe.recipeTitleLabel.text = recipesData[indexPath.row].title
//            recipe.imageView?.image = recipesData[indexPath.row].image
            print(recipesData[indexPath.row].title)
        }
        
        return recipe
    }
    
}
