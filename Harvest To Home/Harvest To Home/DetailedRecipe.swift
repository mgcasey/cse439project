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
    
    @IBOutlet weak var recipeTitle: UILabel!
    @IBOutlet weak var recipeImage: UIImageView!
    @IBOutlet weak var recipeInstructions: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        setupTitleAndImage()
        fetchDetailedRecipeInfo()
        setupDetailedRecipeInfo()
        
        
    }
    
    func setupTitleAndImage() {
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
    }
    
    func fetchDetailedRecipeInfo() {
        
    }
    
    func setupDetailedRecipeInfo() {
        
    }
}
