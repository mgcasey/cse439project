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
import SwiftUI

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
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.fetchDetailedRecipeInfo()
            DispatchQueue.main.async {
                let currentHeight = self.setupTitleAndImage()
                self.setupDetailedRecipeInfo(currentObjectHeight: currentHeight)
            }
        }
    }
    
    
    /// Sets up the title and image at the top of page
    /// - Returns: The height that the title and image take up so the area to place the next component can be determined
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
        return 20 + theTextFrame.height + theImageFrame.height
    }
    
    
    /// Gets the information for a specific recipe so that the detailed view can be filled in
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
        }
    }
    
    
    /// Method calls helper methods to set up all other components on the detailed view page
    /// - Parameter currentObjectHeight: The height that the title and image take up so the area to place the next component can be determined
    func setupDetailedRecipeInfo(currentObjectHeight: CGFloat) {
        let scrollFrame = CGRect(x: 10, y: currentObjectHeight + 10, width: view.frame.width - 20, height: view.frame.maxY - 100)
        let scrollView = UIScrollView(frame: scrollFrame)
                
        var currentHeight: CGFloat = 0
        currentHeight = createSummary(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createServingsAndTime(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Ingredients:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createIngredientsList(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Cooking Instructions:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createInstructionsSteps(currentObjectHeight: currentHeight, scrollView: scrollView)
        
        scrollView.contentSize = CGSize(width: view.frame.width, height: currentObjectHeight + currentHeight)
        scrollView.isScrollEnabled = true

        view.addSubview(scrollView)
    }
    
    
    /// Adds the summary component to the page
    /// - Parameters:
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: the scrollable container for the summary to be added to
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createSummary(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        if let summary = recipeDetailsData?.summary {
            let textFrame = CGRect(x: 10, y: currentObjectHeight, width: scrollView.frame.width - 20, height: 30)
            let textView = UITextView(frame: textFrame)
            textView.text = summary
            textView.font?.withSize(14)
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            scrollView.addSubview(textView)
            return currentObjectHeight + textView.frame.height
        }
        return currentObjectHeight
    }
    
    
    /// Creates and places the stack view containing the time to cook and servings labels
    /// - Parameters:
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: the scrollable container to put the stack in
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createServingsAndTime(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = true
//        stack.addConstraint(stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor))
//        stack.addConstraint(stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor))

        stack.backgroundColor = UIColor.blue
        
        var returnHeight: CGFloat = currentObjectHeight
        if let minutes = recipeDetailsData?.readyInMinutes {
            let textFrame = CGRect(x: 10, y: currentObjectHeight, width: (scrollView.frame.width - 20)/2, height: 30)
            let textView = UITextView(frame: textFrame)
            textView.text = "\(minutes) minutes"
            textView.font?.withSize(14)
            textView.isScrollEnabled = true
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
//            stack.addArrangedSubview(textView)
            textView.backgroundColor = UIColor.red
            stack.addSubview(textView)
            returnHeight += textView.frame.height
        }
        if let servings = recipeDetailsData?.servings {
            let textFrame = CGRect(x: 10, y: currentObjectHeight, width: (scrollView.frame.width - 20)/2, height: 30)
            let textView = UITextView(frame: textFrame)
            textView.text = "\(servings) servings"
            textView.font?.withSize(14)
            textView.isScrollEnabled = true
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            textView.backgroundColor = UIColor.green

//            stack.addArrangedSubview(textView)
            stack.addSubview(textView)
            returnHeight += textView.frame.height
        }
        
        
//        stack. = scrollView.leadingAnchor
//        stack.trailingAnchor = scrollView.trailingAnchor
        scrollView.addSubview(stack)
        return returnHeight
    }
    
    
    /// Method creates a label based on the text given
    /// - Parameters:
    ///   - labelText: The text to create the label with
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: scrollable container to add label to
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createLabel(labelText: String, currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let labelFrame = CGRect(x: 10, y: currentObjectHeight, width: scrollView.frame.width - 20, height: 30)
        let labelTextView = UITextView(frame: labelFrame)
        labelTextView.text = labelText
        labelTextView.font = UIFont.boldSystemFont(ofSize: 16)
        labelTextView.isScrollEnabled = true
        labelTextView.isUserInteractionEnabled = true
        labelTextView.isEditable = false
        labelTextView.textContainer.lineBreakMode = .byWordWrapping
        scrollView.addSubview(labelTextView)
        return currentObjectHeight + labelFrame.height
    }
    
    
    /// Creates the list of formatted ingredients
    /// - Parameters:
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: scrollable container to add ingredients to
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createIngredientsList(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        if let extendedIngredients = recipeDetailsData?.extendedIngredients {
            var stepHeight = currentObjectHeight + 10
            let emptyString = ""
                for ingredient in extendedIngredients {
                    let checkboxFrame = CGRect(x: 10, y: stepHeight + 10, width: 40, height: 20)
                    let checkBox = CheckBox(frame: checkboxFrame)
                    checkBox.addTarget(checkBox, action:#selector(CheckBox.buttonClicked(sender:)), for: UIControl.Event.touchUpInside)
//                    checkBox.addTarget(self, action: #selector(CheckBox.buttonClicked(sender: checkBox)), forControlEvents: UIControl.Event.touchUpInside)

                    let ingredientStepFrame = CGRect(x: 50, y: stepHeight + 10, width: scrollView.frame.width - 60, height: 20)
                    
                    let textView = UITextView(frame: ingredientStepFrame)
                    if let amount = ingredient.amount {
                        if(amount == floor(amount)){
                            textView.text = "- \(Int(amount)) \(ingredient.measures?.us.unitShort ?? emptyString) \(ingredient.name ?? emptyString)"
                        } else {
                            textView.text = "- \(amount) \(ingredient.measures?.us.unitShort ?? emptyString) \(ingredient.name ?? emptyString)"
                        }
                    } else {
                        textView.text = "- \(ingredient.name ?? emptyString)"
                    }
                    
                    textView.font?.withSize(14)
                    textView.translatesAutoresizingMaskIntoConstraints = true
                    textView.sizeToFit()
                    textView.isScrollEnabled = false
                    textView.isEditable = false
                    
                    scrollView.addSubview(checkBox)
                    scrollView.addSubview(textView)
                    stepHeight += textView.frame.height
                }
            
            return stepHeight
        }
        return currentObjectHeight
    }
    
    
    /// Creates the list of formatted instructions
    /// - Parameters:
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: scrollable container to add instructions to 
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createInstructionsSteps(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        if let analyzedInstructions = recipeDetailsData?.analyzedInstructions {
            var stepHeight = currentObjectHeight + 10
            if let steps = analyzedInstructions[0].steps {
                for step in steps {
                    let ingredientStepFrame = CGRect(x: 10, y: stepHeight + 10, width: scrollView.frame.width - 20, height: 20)
                    let textView = UITextView(frame: ingredientStepFrame)
                    textView.text = "\(step.number). \(step.step)"
                    textView.font?.withSize(14)
                    textView.translatesAutoresizingMaskIntoConstraints = true
                    textView.sizeToFit()
                    textView.isScrollEnabled = false
                    textView.isEditable = false

                    scrollView.addSubview(textView)
                    stepHeight += textView.frame.height
                }
            }
            return stepHeight
        } else {
            if let instructions = recipeDetailsData?.instructions {
                let instructionsFrame = CGRect(x: 10, y: 0, width: scrollView.frame.width - 20, height: 20)
                let textView = UITextView(frame: instructionsFrame)
                textView.text = "\(instructions)"
                textView.font?.withSize(14)
                textView.translatesAutoresizingMaskIntoConstraints = true
                textView.sizeToFit()
                textView.isScrollEnabled = false
                textView.isEditable = false
                
                scrollView.addSubview(textView)
                return textView.frame.height
            }
        }
        return currentObjectHeight
    }
//    struct ContentView: View {
//        @Binding var recipeDetailsData: RecipeDetails
//        init(recipeDetailsData: Binding<RecipeDetails>) {
//            self.recipeDetailsData = recipeDetailsData
//        }
//        var body: some View {
//            Text("Instruction:")
//            VStack{
//                if let analyzedInstructions = $recipeDetailsData.analyzedInstructions {
//                     if let steps = analyzedInstructions[0].steps {
//                        ForEach(steps) { step in
//                            Text(step.step)
//                                .font(.system(size: 14, weight: .light, design: .serif))
//                        }
//                    }
//                }
//            }
//        }
//    }
}


