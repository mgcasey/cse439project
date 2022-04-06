//
//  FavoritedRecipes.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 4/3/22.
//

import UIKit

class FavoritedRecipes: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var favoritedRecipesTableView: UITableView!
//    var favoritedRecipesData
//    var favoritedRecipesImageCache
    let userDefaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        favoritedRecipesTableView.delegate = self
        favoritedRecipesTableView.dataSource = self

        // Do any additional setup after loading the view.
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let recipe = favoritedRecipesTableView.dequeueReusableCell(withIdentifier: "FavoritedRecipe", for: indexPath) as! RecipeCell
        return recipe
    }
    
    func fetchDataForFavoritesCollectionView() {
//        favoritedRecipesData.removeAll()
//        favoritedRecipesImageCache.removeAll()
        let decoded = userDefaults.dictionaryRepresentation().keys
        for key in decoded {
            if let recipeId = userDefaults.data(forKey: key) {
                //need to do api call to fetch recipe data
//                if let decodedMovie = try? JSONDecoder().decode(MovieData.self, from: recipeId){
//                    favoritedRecipesData.append(decodedMovie)
//                    favoritedRecipesImageCache(movie: decodedMovie)
//                }
            }
        }
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
