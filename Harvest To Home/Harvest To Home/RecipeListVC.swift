//
//  RecipeListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit

class RecipeListVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    var recipesData: RecipeAPIResults?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        recipeTableView.delegate = self
        recipeTableView.dataSource = self
        loadRecipeTableView()
    }
    
    func loadRecipeTableView() {
 
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
         return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let recipe = recipeTableView.dequeueReusableCell(withIdentifier: "Recipe", for: indexPath) as! RecipeCell
        return recipe
    }
    
    @IBOutlet weak var recipeTableView: UITableView!
    
    
}
