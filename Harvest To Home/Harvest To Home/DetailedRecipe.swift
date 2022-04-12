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
        title = "Recipe Details"
        view.backgroundColor = UIColor.systemBackground
        print("IN RECIPE DETAILS")

        DispatchQueue.global(qos: .userInitiated).async {
            self.fetchDetailedRecipeInfo()
            DispatchQueue.main.async {
                let currentHeight = self.setupImage()
                self.setupDetailedRecipeInfo(currentObjectHeight: currentHeight)
            }
        }
    }
    
//    override func viewWillAppear(_ animated: Bool) {
//        print("detailed appear")
//    }
//    override func viewWillDisappear(_ animated: Bool) {
//        print("detailed gone")
//    }
    
    
    /// Sets up the title and image at the top of page
    /// - Returns: The height that the title and image take up so the area to place the next component can be determined
    func setupImage() -> CGFloat {
        //add recipe image
        let theImageFrame = CGRect(x: view.frame.midX - (view.frame.maxX)/2, y: view.frame.minY, width: view.frame.maxX, height: view.frame.maxY/2)

        let imageView = UIImageView(frame: theImageFrame)
        imageView.image = image
        imageView.image = image.resizeTopAlignedToFill(newWidth: imageView.frame.width)
        
        imageView.contentMode = .top
//        imageView.layer.position =
        
        view.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        imageView.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, multiplier: 1.0).isActive = true
        imageView.heightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.heightAnchor, multiplier: imageView.image!.size.height/imageView.image!.size.width).isActive = true
        imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
//        imageView.centerYAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10).isActive = true
//        imageView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor).isActive = true
//        imageView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor).isActive = true
        
       
//        imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor).isActive = true
//        let constraints = [
////            imageView.widthAnchor.constraint(equalTo: view.widthAnchor),
//            imageView.topAnchor.constraint(equalTo: view.topAnchor),
//            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            imageView.trailingAnchor.constraint(equalTo: view.leadingAnchor)
//        ]
//        NSLayoutConstraint.activate(constraints)
        self.view.sendSubviewToBack(imageView)
        return theImageFrame.height
    }
    
    
    /// Gets the information for a specific recipe so that the detailed view can be filled in
    func fetchDetailedRecipeInfo() {
        //https://api.spoonacular.com/recipes/716429/information?includeNutrition=false
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(self.recipeId)/information?apiKey=\(self.apiKey)&includeNutrition=false")
        if let requestUrl = requestUrl {
            do {
                let data = try Data(contentsOf: requestUrl)
                let tempRecipeDetailsData = try JSONDecoder().decode(RecipeDetails.self, from: data)
                self.recipeDetailsData = tempRecipeDetailsData
            }
            catch let DecodingError.dataCorrupted(context) {
                    print(context)
                } catch let DecodingError.keyNotFound(key, context) {
                    print("Key '\(key)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                    failedToFetchDataError(view: self)
                } catch let DecodingError.valueNotFound(value, context) {
                    print("Value '\(value)' not found:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                    failedToFetchDataError(view: self)
                } catch let DecodingError.typeMismatch(type, context)  {
                    print("Type '\(type)' mismatch:", context.debugDescription)
                    print("codingPath:", context.codingPath)
                    failedToFetchDataError(view: self)
                } catch {
                    print("error: ", error)
                    invalidUrlError(view: self)
                }
            
//            guard let data = try? Data(contentsOf: requestUrl) else {
//                invalidUrlError(view: self)
//                return
//            }
//            guard let tempRecipeDetailsData = try? JSONDecoder().decode(RecipeDetails.self, from:data) else {
//                failedToFetchDataError(view: self)
//                return
//            }
//            self.recipeDetailsData = tempRecipeDetailsData
        } else {
            invalidUrlError(view: self)
        }
        
//        do {
//            let data = try Data(contentsOf: requestUrl!)
//            print(data)
//            let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
//            nutrients = theData.labelNutrients
//            return nutrients
//        }
//        catch let DecodingError.dataCorrupted(context) {
//                print(context)
//            } catch let DecodingError.keyNotFound(key, context) {
//                print("Key '\(key)' not found:", context.debugDescription)
//                print("codingPath:", context.codingPath)
//            } catch let DecodingError.valueNotFound(value, context) {
//                print("Value '\(value)' not found:", context.debugDescription)
//                print("codingPath:", context.codingPath)
//            } catch let DecodingError.typeMismatch(type, context)  {
//                print("Type '\(type)' mismatch:", context.debugDescription)
//                print("codingPath:", context.codingPath)
//            } catch {
//                print("error: ", error)
//            }
    }
    
    
    /// Method calls helper methods to set up all other components on the detailed view page
    /// - Parameter currentObjectHeight: The height that the title and image take up so the area to place the next component can be determined
    func setupDetailedRecipeInfo(currentObjectHeight: CGFloat) {
        let scrollFrame = CGRect(x: 0, y: currentObjectHeight - 150, width: view.frame.width, height: view.frame.maxY - 100)
        let scrollView = UIScrollView(frame: scrollFrame)
        scrollView.layer.cornerRadius = 30
        scrollView.backgroundColor = .systemBackground
//        scrollView.setContentOffset(CGPoint(x: view.frame.midX, y: currentObjectHeight - 100), animated: true)
        

        var currentHeight: CGFloat = 0
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.topAnchor.constraint(equalTo: view.topAnchor, constant: currentObjectHeight - 50).isActive = true
        scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive=true
        scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor).isActive = true
//        let constraints = [
////            imageView.widthAnchor.constraint(equalTo: view.widthAnchor),
//            scrollView.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor),
//            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
//            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
//            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
//        ]
//        NSLayoutConstraint.activate(constraints)
        currentHeight = setupTitle(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createSummary(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createServingsAndTime(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Ingredients:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createIngredientsList(currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createLabel(labelText: "Cooking Instructions:", currentObjectHeight: currentHeight, scrollView: scrollView)
        currentHeight = createInstructionsSteps(currentObjectHeight: currentHeight, scrollView: scrollView)
        
        scrollView.contentSize = CGSize(width: view.frame.width, height: currentObjectHeight + currentHeight)
        scrollView.isScrollEnabled = true
        
//        view.addConstraint(stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor))
//        view.addConstraint(stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor))
//        view.addConstraint(stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor))
        self.view.bringSubviewToFront(scrollView)

    }
    
    func setupTitle(currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let theTextFrame = CGRect(x: 10, y: currentObjectHeight, width: view.frame.width - 20, height: 50)
        let textView = UILabel(frame: theTextFrame)
        textView.text = name
        scrollView.addSubview(textView)
        
        textView.textAlignment = .center
        textView.font = UIFont(name: "San Fransisco Bold", size: 16)
        textView.numberOfLines = 2
        textView.lineBreakMode = .byWordWrapping
        return currentObjectHeight + textView.frame.height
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
            textView.text = filterSummaryText(summaryText: summary)
            textView.font?.withSize(16)
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            scrollView.addSubview(textView)
            return currentObjectHeight + textView.frame.height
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
            let iconFrame = CGRect(x: 10, y: currentObjectHeight, width: 30, height: 30)
            let imageView = UIImageView(frame: iconFrame)
            imageView.contentMode = .scaleAspectFit
            imageView.image = UIImage(named: "Timer")
//            imageView.image.aspectRatio
            scrollView.addSubview(imageView)
            
            //load text
            let textFrame = CGRect(x: 50, y: currentObjectHeight, width: (scrollView.frame.width - 80)/2, height: 30)
            let textView = UITextView(frame: textFrame)
            textView.text = "\(minutes) minutes"
            textView.font?.withSize(14)
            textView.isUserInteractionEnabled = false
            textView.isEditable = false
            textView.textContainer.lineBreakMode = .byWordWrapping
            textView.sizeToFit()
            scrollView.addSubview(textView)
            returnHeight += textView.frame.height
        }
        
        if let servings = recipeDetailsData?.servings {
            let iconFrame = CGRect(x: (scrollView.frame.width - 80)/2 + 10, y: currentObjectHeight, width: 30, height: 30)
            let imageView = UIImageView(frame: iconFrame)
            imageView.contentMode = .scaleAspectFit
            imageView.image = UIImage(named: "Servings")
            scrollView.addSubview(imageView)
            
            let textFrame2 = CGRect(x: (scrollView.frame.width - 80)/2 + 50, y: currentObjectHeight, width: (scrollView.frame.width - 60)/2, height: 30)
            let textView2 = UITextView(frame: textFrame2)
            textView2.text = "\(servings) servings"
            textView2.font?.withSize(14)
            textView2.isUserInteractionEnabled = false
            textView2.isEditable = false
            textView2.textContainer.lineBreakMode = .byWordWrapping
            textView2.sizeToFit()
            scrollView.addSubview(textView2)
            returnHeight += textView2.frame.height
        }
        
        return returnHeight
    }
    
    
    /// Method creates a label based on the text given
    /// - Parameters:
    ///   - labelText: The text to create the label with
    ///   - currentObjectHeight: The height that the current components take up so the place to put the next component can be determined
    ///   - scrollView: scrollable container to add label to
    /// - Returns: The new height that the current components take up so the place to put the next component can be determined
    func createLabel(labelText: String, currentObjectHeight: CGFloat, scrollView: UIScrollView) -> CGFloat {
        let labelFrame = CGRect(x: 10, y: currentObjectHeight + 10, width: scrollView.frame.width - 20, height: 30)
        let labelTextView = UITextView(frame: labelFrame)
        labelTextView.text = labelText
        labelTextView.font = UIFont.boldSystemFont(ofSize: 16)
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
                            textView.text = "\(amount) \(ingredient.measures?.us.unitShort ?? emptyString) \(ingredient.name ?? emptyString)"
                        }
                    } else {
                        textView.text = "\(ingredient.name ?? emptyString)"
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
}


