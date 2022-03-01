//
//  DetailedRecipe.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/23/22.
//

import Foundation
//
//  RecipeListVC.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 2/13/22.
//

import UIKit

class DetailedRecipe: UIViewController {
    var name: String = ""
    var image: UIImage = UIImage(named: "BlankImage")!
    var recipeId: Int = 0
    let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
    var recipeDetailsData: RecipeDetails?
    
    @IBOutlet weak var recipeTitle: UILabel!
    @IBOutlet weak var recipeImage: UIImageView!
    @IBOutlet weak var recipeInstructions: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        let currentHeight = setupTitleAndImage()
        fetchDetailedRecipeInfo()
        setupDetailedRecipeInfo(currentObjectHeight: currentHeight)
        
        
    }
    
    func setupTitleAndImage() -> CGFloat {
        //add title
        let theTextFrame = CGRect(x: 0, y: 100, width: view.frame.width, height: 30)
        let textView = UILabel(frame: theTextFrame)
        textView.text = name
        textView.textAlignment = .center
        textView.font = textView.font.withSize(20)
        view.addSubview(textView)
        
        //add recipe image
        let theImageFrame = CGRect(x: view.frame.midX - (view.frame.maxX - 40)/2, y: 100 + theTextFrame.height, width: view.frame.maxX - 40, height: view.frame.maxY/4)

        let imageView = UIImageView(frame: theImageFrame)
        imageView.contentMode = .scaleAspectFit
        imageView.image = image
        
        view.addSubview(imageView)
        return 100 + theTextFrame.height + theImageFrame.height
    }
    
    func fetchDetailedRecipeInfo() {
        //https://api.spoonacular.com/recipes/716429/information?includeNutrition=false
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(self.recipeId)/information?apiKey=\(self.apiKey)&includeNutrition=false")
        if let requestUrl = requestUrl {
            guard let data = try? Data(contentsOf: requestUrl)
            else {
                invalidUrlError(view: self)
                return
            }
            guard let tempRecipeDetailsData = try? JSONDecoder().decode(RecipeDetails.self, from:data)
            else {
                failedToFetchDataError(view: self)
                return
            }
            self.recipeDetailsData = tempRecipeDetailsData
//            print(tempRecipeDetailsData)
        }
    }
    
    func setupDetailedRecipeInfo(currentObjectHeight: CGFloat) {
        if let recipeDetails = recipeDetailsData {
            if let instructions = recipeDetails.instructions {
                let theTextFrame = CGRect(x: 10, y: currentObjectHeight + 10, width: view.frame.width - 20, height: view.frame.maxY)
                let textView = UITextView(frame: theTextFrame)
                textView.text = "Instructions: \(instructions)"
//                textView.textAlignment = .center
                textView.font = textView.font?.withSize(16)
                textView.isScrollEnabled = true
                textView.isUserInteractionEnabled = true
                textView.isEditable = false
                textView.textContainer.lineBreakMode = .byWordWrapping
                view.addSubview(textView)
            }
        }
    }
}
