//
//  Harvest_To_HomeTests.swift
//  Harvest To HomeTests
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import XCTest
import Firebase

@testable import Harvest_To_Home

class Harvest_To_HomeTests: XCTestCase {
    
    private let recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
    private let nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }
    
    // MARK: Firebase Tests
    
    func testFirebaseConnection() throws {
        let db = Firestore.firestore()
        db.collection("States").document("Missouri").collection("May").getDocuments() { (querySnapshot, err) in
            if let err = err {
                XCTFail("Error getting documents from Firebase: \(err.localizedDescription)")
            } else {
                for document in querySnapshot!.documents {
                    XCTAssertNotNil(document.documentID)
                    XCTAssertNotNil(document.data())
                }
            }
            
        }
    }
    
    func testGetFoodsInSeason() throws {
        
        let expectation = self.expectation(description: "Getting foods in season from Firebase")
        let firebaseFunctions = FirebaseFunctions()
        
        let foodsInSeason = ["Asparagus", "Spinach", "Green Onions", "Green Peas", "Lettuce", "Beets", "Broccoli", "Brussels Sprouts", "Cabbage", "Cauliflower", "Cherries", "Cucumbers", "Dry Onions", "Gooseberries", "Greens", "Kohlrabi", "Leeks", "Radishes", "Rhubarb", "Strawberries", "Summer Squash", "Tomatoes", "Turnips"]
                
        firebaseFunctions.getFoodsInSeason(forState: "Missouri", currentMonth: 5, completion: {functionFoods in
            XCTAssertEqual(foodsInSeason, functionFoods)
            
            expectation.fulfill()
        })
        
        waitForExpectations(timeout: 3.0, handler: nil)
    }
    
    // MARK: Location and Time Tests
    
    func testGetUserLocation() throws {
        let vc = ViewController()
        XCTAssertEqual("Missouri", vc.getState())
    }
    
    func testGetUserTime() throws {
        let vc = ViewController()
        
        let date = Date() // gets current date
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: date)
        
        vc.setCurrentMonth()
        
        XCTAssertEqual(currentMonth, vc.getCurrentMonth())
    }
    
    // MARK: Long State Name Tests
    
    func testLongStateNameBadInput() throws {
        let oneLetter = "A"
        XCTAssertEqual(oneLetter, oneLetter.longStateName())
        
        let longerThanTwoLetters = "ABC"
        XCTAssertEqual(longerThanTwoLetters, longerThanTwoLetters.longStateName())

        let notValidStateCode = "AB"
        XCTAssertEqual(notValidStateCode, notValidStateCode.longStateName())

    }
    
    func testLongStateNameGoodInput() throws {
        let lowercase = "ca"
        XCTAssertEqual("California", lowercase.longStateName())
        
        let mixCase = "Wa"
        XCTAssertEqual("Washington", mixCase.longStateName())
        
        let locationInput = "MO"
        XCTAssertEqual("Missouri", locationInput.longStateName())

    }
    
    
    // MARK: Nutrition API Tests
    func testGetNutrientDataWithFdcIdSuccess() throws {
        let fdcId = 577833
        
        let nutritionAPI = NutritionAPIFunctions()
        
        
        let result = nutritionAPI.getNutrientData(withFdcID: fdcId)
        XCTAssertNotNil(result)
        
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(nutritionAPIKey)")
        var nutrients: LabelNutrients

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
            nutrients = theData.labelNutrients
            XCTAssertEqual(nutrients, result)
        } catch {
            XCTFail("Could not get nutrient data with fdcId: \(fdcId) and requestUrl: \(String(describing: requestUrl))")
        }
    }
    
    func testGetNutrientDataWithFdcIdFail() throws {
        let fdcId = 0
        let nutritionAPI = NutritionAPIFunctions()
        let nutrients = LabelNutrients(fat: nil, saturatedFat: nil, transFat: nil, cholesterol: nil, sodium: nil, carbohydrates: nil, fiber: nil, sugars: nil, protein: nil, calcium: nil, iron: nil, potassium: nil, calories: nil)
        
        let nutrientData = nutritionAPI.getNutrientData(withFdcID: fdcId)
        XCTAssertEqual(nutrients, nutrientData)
        
        let notNutrients = LabelNutrients(fat: nil, saturatedFat: nil, transFat: nil, cholesterol: nil, sodium: nil, carbohydrates: nil, fiber: nil, sugars: nil, protein: nil, calcium: nil, iron: nil, potassium: nil, calories: NutrientValue(value: 10))
        
        XCTAssertNotEqual(notNutrients, nutrientData)

                
    }
    
    func testGetFoodNutrientDataSuccess() throws {
        let food = "green apples"
        let nutritionAPI = NutritionAPIFunctions()

        let result = nutritionAPI.getFoodNutrientData(forFood: food)
        XCTAssertNotNil(result)
        XCTAssertGreaterThan(result.count,0)
        
        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
        var nutrientList = [SearchNutrient]()

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            if let nutrientData = theData.foods[0].foodNutrients {
                nutrientList = nutrientData
            }
            
            XCTAssertEqual(result, nutrientList)
            
        } catch {
            XCTFail("Could not get nutrient data for food: \(food) and requestUrl: \(String(describing: requestUrl))")
        }
        
     
    }
    
    func testGetFoodNutrientDataFail() throws {
        let food = "qwerdfghjkl"
        var nutrients = [SearchNutrient]()
        let nutritionAPI = NutritionAPIFunctions()

        
        let nutrientData = nutritionAPI.getFoodNutrientData(forFood: food)
        XCTAssertEqual(nutrients.count, nutrientData.count)
        
        nutrients.append(SearchNutrient(nutrientId: 0, nutrientName: "Example", nutrientNumber: nil, unitName: "g", value: 10.0, rank: nil, foodNutrientId: nil))
        let fakeNutrients = nutrients
        
        XCTAssertNotEqual(fakeNutrients, nutrientData)

                
    }
    
    //MARK: Recipe API Tests
    func testRecipeAPICall() throws {
        let vc = ViewController()
        XCTAssertNotNil(vc.recipeAPICall())
    }
    
    
    func testGetRecipeDetailsSuccess() throws {
        let recipeId = 664689
        let vc = ViewController()
        
        
        let result = vc.getRecipeDetails(forRecipeId: recipeId)
        XCTAssertNotNil(result)
        
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(recipeId)/information?apiKey=\(recipeAPIKey)&includeNutrition=false")
        
        var recipeDetails: RecipeDetails

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(RecipeDetails.self, from:data)
            recipeDetails = theData
            XCTAssertEqual(recipeDetails, result)
        } catch {
            XCTFail("Could not get nutrient data with fdcId: \(recipeId) and requestUrl: \(String(describing: requestUrl))")
        }
    }
    
    func testGetRecipeDetailsFail() throws {
        let recipeId = -1
        let vc = ViewController()
        let recipeDetails = RecipeDetails(id: 0, title: "", image: "", imageType: "", summary: nil, servings: 0, readyInMinutes: 0, license: "", sourceName: "", sourceUrl: "", spoonacularSourceUrl: "", aggregateLikes: 0, healthScore: 0.0, spoonacularScore: 0.0, pricePerServing: 0.0, analyzedInstructions: nil, cheap: false, creditsText: "", cuisines: [nil], dairyFree: true, diets: [nil], gaps: "", glutenFree: nil, instructions: nil, ketogenic: nil, lowFodmap: nil, occasions: [nil], sustainable: nil, vegan: nil, vegetarian: nil, veryHealthy: nil, veryPopular: nil, whole30: nil, weightWatcherSmartPoints: nil, dishTypes: [nil], extendedIngredients: nil)
        
        XCTAssertEqual(vc.getRecipeDetails(forRecipeId: recipeId), recipeDetails)
        

                
    }


}
