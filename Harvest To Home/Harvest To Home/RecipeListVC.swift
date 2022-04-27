//
//  RecipeListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit
import Firebase
//import CoreLocation
import SwiftUI

class RecipeListVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    var recipesData: [RecipeAPIResults]?
    var recipeImageCache: [UIImage] = []
    private let db = Firestore.firestore()
    var state: String = "Missouri"
    var currentMonth: Int = 7
    var foodsInSeason: [String] = []
    let recipeAPIFunctions = RecipeAPIFunctions()
    let firebaseFunctions = FirebaseFunctions()
    

    @IBOutlet weak var recipeTableView: UITableView!
    @IBOutlet weak var currentMonthButton: UIButton!
    @IBOutlet weak var currentStateButton: UIButton!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        recipeTableView.delegate = self
        recipeTableView.dataSource = self
        
        currentStateButton.addTarget(self, action: #selector(presentLocationPickerView), for: .touchUpInside)
        currentMonthButton.addTarget(self, action: #selector(presentMonthPickerView), for: .touchUpInside)
        
        self.recipeTableView.separatorStyle = .none
        self.recipeTableView.backgroundColor = lightGreen
        super.view.backgroundColor = lightGreen
        
        self.spinner.hidesWhenStopped = true
        self.spinner.center = CGPoint(x:self.view.bounds.size.width/2.0,y: self.view.bounds.size.height/2.0);

        self.spinner.startAnimating()
        self.foodsInSeason = FoodInfo.sharedInstance.foodsInSeason
        
        self.state = FoodInfo.sharedInstance.currentState
        self.currentStateButton.setTitle(self.state, for: .normal)
        
        self.currentMonth = FoodInfo.sharedInstance.currentMonth
        self.currentMonthButton.setTitle(months[self.currentMonth-1], for: .normal)

        DispatchQueue.global(qos: .userInitiated).async {

            self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
            self.cacheRecipeImages()
            DispatchQueue.main.async {
                
                
                guard self.recipesData != nil else {
                    self.failedToFetchDataError(view: self)
                    return
                }
                
                self.recipeTableView.reloadData()
                self.spinner.stopAnimating()
            }
        }
    }
    /// Will check to see if the state or month have been changed, update those fields, and reload the data accordingly.
    /// - Parameter animated: variable of whether the view animated or not
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if (self.state != FoodInfo.sharedInstance.currentState ||
            self.currentMonth != FoodInfo.sharedInstance.currentMonth) {

            self.spinner.startAnimating()
            self.recipesData = []
            self.recipeTableView.reloadData()
            
            self.foodsInSeason = FoodInfo.sharedInstance.foodsInSeason
            self.state = FoodInfo.sharedInstance.currentState
            currentStateButton.setTitle(state, for: .normal)

            self.currentMonth = FoodInfo.sharedInstance.currentMonth
            currentMonthButton.setTitle(months[currentMonth-1], for: .normal)

            DispatchQueue.global(qos: .userInitiated).async {

                self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
                self.cacheRecipeImages()
                DispatchQueue.main.async {
                    
                    guard self.recipesData != nil else {
                        self.failedToFetchDataError(view: self)
                        return
                    }
                    
                    self.recipeTableView.reloadData()
                    self.spinner.stopAnimating()
                }
            }
        }
    }
    
    
    // MARK: Location Picker Method
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    @objc func presentLocationPickerView() {
        let bridge = ViewModel()
        
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in

            let defaults = UserDefaults.standard
            defaults.set(state, forKey:"currentState")
            print("CURRENT STATE: \(state)")
            self.state = state
            self.currentStateButton.setTitle(self.state, for: .normal)
            FoodInfo.sharedInstance.currentState = state
            self.setFoodsInSeason(completion: { success in

                if success {
                    self.recipesData = []
                    self.recipeTableView.reloadData()
                    self.spinner.startAnimating()

                    DispatchQueue.global(qos: .userInitiated).async {

                        self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
                        self.cacheRecipeImages()
                        DispatchQueue.main.async {
                            
                            guard self.recipesData != nil else {
                                self.failedToFetchDataError(view: self)
                                return
                            }
                            
                            self.recipeTableView.reloadData()
                            self.spinner.stopAnimating()
                        }
                    }
                } else {
                    self.couldNotFindLocationError(view: self)
                    print("setting was not successful")
                }

            })
        }
        self.present(statePickerView, animated: true, completion: nil)
    }
    
    // MARK: View Population Methods
    /// This function sets the foods in season variable once the state has been set.
    func setFoodsInSeason(completion: @escaping (_ success: Bool) -> Void) {
        
        self.firebaseFunctions.getFoodsInSeason(forState: self.state, currentMonth: self.currentMonth, completion: {foods in
            self.foodsInSeason = foods
            FoodInfo.sharedInstance.foodsInSeason = foods
            if self.foodsInSeason.isEmpty {
                self.noFoodsInSeasonError(view: self)
                completion(false)
            } else {
                completion(true)
            }
        })
    }

    
    // MARK: Month Picker Method
    /// This function presents the SwiftUI view MonthPickerView so that the user can select the month  they want to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.currentMonth` with the updated state.
    @objc func presentMonthPickerView() {
        let bridge = ViewModel()
        
        let monthPickerView = UIHostingController(rootView: MonthPickerView(vm: bridge))
        monthPickerView.rootView.vm.closeAction = { month in
            
            self.recipesData = []
            self.recipeTableView.reloadData()
            self.spinner.startAnimating()
            let defaults = UserDefaults.standard
            defaults.set(month, forKey:"currentMonth")
            self.currentMonth = months.firstIndex(of: month)!+1
            self.currentMonthButton.setTitle(month, for: .normal)
            FoodInfo.sharedInstance.currentMonth = months.firstIndex(of: month)!+1
            self.setFoodsInSeason(completion: { success in

                if success {
                    DispatchQueue.global(qos: .userInitiated).async {

                        self.recipesData = self.recipeAPIFunctions.fetchRecipesData(forFoodsInSeason: self.foodsInSeason, numberOfRecipes: 10)
                        self.cacheRecipeImages()
                        DispatchQueue.main.async {
                            self.recipeTableView.reloadData()
                            self.spinner.stopAnimating()
                        }
                    }
                } else {
                    self.failedToFetchDataError(view: self)
                    print("setting was not successful")
                }

            })
        }
        self.present(monthPickerView, animated: true, completion: nil)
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
            recipe.recipeImageView.contentMode = .scaleAspectFill
            recipe.recipeImageView.layer.cornerRadius = 20
            recipe.recipeImageView.clipsToBounds = true
            recipe.recipeImageView.heightAnchor.constraint(equalTo: recipe.recipeImageView.widthAnchor).isActive = true
            recipe.recipeImageView.layer.borderColor = UIColor.lightGray.cgColor
            recipe.recipeImageView.layer.borderWidth = 1.0
            
            recipe.recipeTitleLabel.text = recipesData[indexPath.row].title
            recipe.recipeImageView?.image = recipeImageCache[indexPath.row]
            
            recipe.recipeTitleLabel.font = recipeTitleFont
            recipe.recipeTitleLabel.lineBreakMode = .byWordWrapping
            recipe.recipeTitleLabel.numberOfLines = 0

            recipe.recipeTitleLabel.translatesAutoresizingMaskIntoConstraints = false
            recipe.recipeTitleLabel.centerYAnchor.constraint(equalTo: recipe.recipeImageView.centerYAnchor).isActive = true
//            recipe.recipeTitleLabel.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -20).isActive = true
//            recipe.recipeTitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 10).isActive = true
//            recipe.recipeTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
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
