//
//  DetailedRecipe.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/23/22.
//

import Foundation

import UIKit
import SwiftUI

let headerFont = UIFont.systemFont(ofSize: 24, weight: UIFont.Weight.bold)
let subheadFont = UIFont.systemFont(ofSize: 20, weight: UIFont.Weight.bold)
let recipeTitleFont = UIFont.systemFont(ofSize: 18, weight: UIFont.Weight.light)
let bodyFont = UIFont.systemFont(ofSize: 16, weight: UIFont.Weight.light)

class DetailedRecipe: UIViewController {
    var name: String = ""
    var image: UIImage = UIImage(named: "BlankImage")!
    var recipeId: Int = 0
    var recipeDetailsData: RecipeDetails?
    let recipeAPIFunctions = RecipeAPIFunctions()
    var recipeToCopy: [String] = []
    let blankString = ""
    
    @IBOutlet weak var recipeTitle: UILabel!
    @IBOutlet weak var recipeImage: UIImageView!
    @IBOutlet weak var recipeInstructions: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Recipe Details"
        let copyButton = UIBarButtonItem(title: "Copy Recipe", style: .plain, target: self, action: #selector(copyRecipe(sender:)))
        self.navigationItem.rightBarButtonItem  = copyButton
        view.backgroundColor = UIColor.systemBackground
        recipeToCopy.append(name)

        DispatchQueue.global(qos: .userInitiated).async {
            self.recipeDetailsData = self.recipeAPIFunctions.fetchDetailedRecipeInfo(forRecipeId: self.recipeId)
            
            DispatchQueue.main.async {
                if self.recipeDetailsData == nil {
                    self.failedToFetchDataError(view: self)
                }
                let navBarHeight = self.navigationController?.navigationBar.frame.maxY
                let currentHeight: CGFloat = navBarHeight ?? 44
                self.setupDetailedRecipeInfo(currentObjectHeight: currentHeight)
            }
        }
    }
    
    @objc func copyRecipe(sender: UIBarButtonItem) {
        UIPasteboard.general.items = []
        UIPasteboard.general.image = self.image
        UIPasteboard.general.strings = self.recipeToCopy
        copiedToClipboardAlert(view: self)
    }
    
    /// Method calls helper methods to set up all other components on the detailed view page
    /// - Parameter currentObjectHeight: The height that the title and image take up so the area to place the next component can be determined
    func setupDetailedRecipeInfo(currentObjectHeight: CGFloat) {
        let scrollFrame = CGRect(x: 0, y: currentObjectHeight - 150, width: view.frame.width, height: view.frame.maxY - 100)
        let scrollView = UIScrollView(frame: scrollFrame)
        scrollView.layer.cornerRadius = 30
        scrollView.backgroundColor = .systemBackground

        var currentHeight: CGFloat = 0
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.topAnchor.constraint(equalTo: view.topAnchor, constant: currentObjectHeight - 50).isActive = true
        scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive=true
        scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor).isActive = true
        
        currentHeight = setupImage(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = setupTitle(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createSummary(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createServingsAndTime(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Ingredients:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createIngredientsList(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Cooking Instructions:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createInstructionsSteps(currentObjectHeight: currentHeight, scrollView: scrollView)
        
        scrollView.contentSize = CGSize(width: view.frame.width, height: currentObjectHeight + currentHeight)
        scrollView.isScrollEnabled = true
        self.view.bringSubviewToFront(scrollView)

    }
    
    /// Sets up the title and image at the top of page
    /// - Returns: The height that the title and image take up so the area to place the next component can be determined
    func setupImage(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        //add recipe image
        
        let theImageFrame = CGRect(x: view.frame.midX - (view.frame.maxX)/2, y: view.frame.minY, width: view.frame.maxX, height: image.size.height)
        print("IMAGE HEIGHT \(image.size.height) VIEW HEIGHT \(view.frame.height)")
        let imageView = UIImageView(frame: theImageFrame)
        imageView.image = image
//        imageView.image = image.resizeTopAlignedToFill(newWidth: imageView.frame.width)
        imageView.contentMode = .top
        scrollView.addSubview(imageView)

        self.view.sendSubviewToBack(imageView)
        return currentObjectHeight + imageView.frame.height
    }
    
    func setupTitle(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let theTextFrame = CGRect(x: 0, y: currentObjectHeight + 10, width: view.frame.width, height: 50)
        
        let textView = UILabel(frame: theTextFrame)
        textView.backgroundColor = UIColor.systemBackground
//        textView.text = name
//        scrollView.addSubview(textView)
//
//        textView.textAlignment = .center
//        textView.font = headerFont
//        textView.numberOfLines = 2
//        textView.lineBreakMode = .byWordWrapping
//        return currentObjectHeight + textView.frame.height

//        let textView = UILabel()
        textView.text = name
        scrollView.addSubview(textView)

        textView.textAlignment = .center
        textView.font = headerFont
        textView.lineBreakMode = .byWordWrapping
        textView.numberOfLines = 2
        
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: currentObjectHeight + 10).isActive = true
        textView.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -20).isActive = true
        textView.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 0).isActive = true
        textView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        textView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true

        return currentObjectHeight + textView.frame.height + 10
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
            textView.text = filterSummaryText(summaryText: summary).htmlToString
            textView.font = bodyFont
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            scrollView.addSubview(textView)
            return currentObjectHeight + textView.frame.height + 20
        }
        return currentObjectHeight
    }
    
    func filterSummaryText(summaryText: String) -> String {
        var summary = summaryText.replacingOccurrences(of: "<b>", with: "")
        summary = summary.replacingOccurrences(of: "</b>", with: "")
        return summary
    }
    
    
    /// Creates and places the stack view containing the time to cook and servings labels
    /// - Parameters:
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: the scrollable container to put the stack in
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createServingsAndTime(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {

        var returnHeight: CGFloat = currentObjectHeight
        
        if let minutes = recipeDetailsData?.readyInMinutes {
            //load image
            recipeToCopy.append("***")
            recipeToCopy.append("\(minutes) minutes")
            let iconFrame = CGRect(x: 20, y: currentObjectHeight, width: 30, height: 30)
            let imageView = UIImageView(frame: iconFrame)
            imageView.contentMode = .scaleAspectFit
            imageView.image = UIImage(named: "Timer")?.withRenderingMode(.alwaysTemplate)
            imageView.tintColor = darkGreen
            scrollView.addSubview(imageView)
            
            //load text
            let textFrame = CGRect(x: 60, y: currentObjectHeight, width: (scrollView.frame.width - 80)/2, height: 30)
            let textView = UITextView(frame: textFrame)
            textView.text = "\(minutes) minutes"
            textView.font = bodyFont
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            scrollView.addSubview(textView)
            returnHeight += textView.frame.height
        }
        
        if let servings = recipeDetailsData?.servings {
            recipeToCopy.append("***")
            recipeToCopy.append("\(servings) servings")

            let iconFrame = CGRect(x: (scrollView.frame.width - 80)/2 + 20, y: currentObjectHeight, width: 30, height: 30)
            let imageView = UIImageView(frame: iconFrame)
            imageView.contentMode = .scaleAspectFit
            imageView.image = UIImage(named: "Servings")?.withRenderingMode(.alwaysTemplate)
            imageView.tintColor = darkGreen
            scrollView.addSubview(imageView)
            
            let textFrame2 = CGRect(x: (scrollView.frame.width - 80)/2 + 60, y: currentObjectHeight, width: (scrollView.frame.width - 60)/2, height: 30)
            let textView2 = UITextView(frame: textFrame2)
            textView2.text = "\(servings) servings"
            textView2.font = bodyFont
            textView2.isUserInteractionEnabled = false
            textView2.isEditable = false
            textView2.textContainer.lineBreakMode = .byWordWrapping
            textView2.sizeToFit()
            scrollView.addSubview(textView2)
            returnHeight += textView2.frame.height
        }
        
        return returnHeight - 40
    }
    
    
    /// Method creates a label based on the text given
    /// - Parameters:
    ///   - labelText: The text to create the label with
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: scrollable container to add label to
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createLabel(labelText: String, currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let labelFrame = CGRect(x: 10, y: currentObjectHeight + 15, width: scrollView.frame.width - 20, height: 30)
        let labelTextView = UITextView(frame: labelFrame)
        labelTextView.text = labelText
        labelTextView.font = subheadFont
        labelTextView.isScrollEnabled = false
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
            recipeToCopy.append("***")
            recipeToCopy.append("Ingredients: ")

                for ingredient in extendedIngredients {
                    let checkboxFrame = CGRect(x: 10, y: stepHeight + 10, width: 40, height: 20)
                    let checkBox = CheckBox(frame: checkboxFrame)
                    checkBox.addTarget(checkBox, action:#selector(CheckBox.buttonClicked(sender:)), for: UIControl.Event.touchUpInside)

                    let ingredientStepFrame = CGRect(x: 50, y: stepHeight + 10, width: scrollView.frame.width - 60, height: 20)
                    
                    let textView = UITextView(frame: ingredientStepFrame)
                    if let amount = ingredient.amount {
                        if(amount == floor(amount)){
                            textView.text = "\(Int(amount)) \(ingredient.measures?.us.unitShort ?? emptyString) \(ingredient.name ?? emptyString)"
                        } else {
                            let roundedAmount = round(amount * 100) / 100.0
                            textView.text = "\(roundedAmount) \(ingredient.measures?.us.unitShort ?? emptyString) \(ingredient.name ?? emptyString)"
                        }
                    } else {
                        textView.text = "\(ingredient.name ?? emptyString)"
                    }
                    recipeToCopy.append("\(textView.text ?? blankString)")
                    textView.font = bodyFont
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
        recipeToCopy.append("***")
        recipeToCopy.append("Instructions: ")

        if let analyzedInstructions = recipeDetailsData?.analyzedInstructions {
            var stepHeight = currentObjectHeight + 10
            if let steps = analyzedInstructions[0].steps {
                for step in steps {
                    let ingredientStepFrame = CGRect(x: 10, y: stepHeight + 10, width: scrollView.frame.width - 20, height: 20)
                    let textView = UITextView(frame: ingredientStepFrame)
                    textView.text = "\(step.number). \(step.step)"
                    recipeToCopy.append("\(textView.text ?? blankString)")

                    textView.font = bodyFont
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
                recipeToCopy.append("\(textView.text ?? blankString)")
                
                textView.font = bodyFont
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
}

extension String {
    var htmlToAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return nil }
        do {
            return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding:String.Encoding.utf8.rawValue], documentAttributes: nil)
        } catch {
            return nil
        }
    }
    var htmlToString: String {
        return htmlToAttributedString?.string ?? ""
    }
}
