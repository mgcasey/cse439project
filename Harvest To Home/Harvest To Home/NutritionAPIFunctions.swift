//
//  NutritionFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/18/22.
//

import Foundation

class NutritionAPIFunctions {
    
    
    /// This function gets the nutrient data for a given food.
    /// - Parameter food: String representing the food whose nutrients are to be found
    /// - Returns: An array of SearchNutrients that contains information about common nutrients in the food
    func getFoodNutrientData(forFood food:String) -> [SearchNutrient] {
        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(APIKeys.sharedInstance.nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
        var nutrientList = [SearchNutrient]()

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            if theData.foods.isEmpty {
                // NEED TO HANDLE ERROR
                return nutrientList
            }
            
            if let nutrientData = theData.foods[0].foodNutrients {
                nutrientList = nutrientData
            }
        }
        catch let DecodingError.dataCorrupted(context) {
                print(context)
            } catch let DecodingError.keyNotFound(key, context) {
                print("Key '\(key)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.valueNotFound(value, context) {
                print("Value '\(value)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.typeMismatch(type, context)  {
                print("Type '\(type)' mismatch:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch {
                print("error: ", error)
            }
        return nutrientList
    }
    
    
    
    
    /// This function calls the USDA Nutrition API using an FDC ID, which is a unique Int that represents a unique item of food in the USDA's API system.
    /// - Parameter fdcId: An Int representing a unique identifier for a food item in the USDA's API system.
    /// - Returns: A list of LabelNutrients, which includes the name of the nutrients as well as their values.
    func getNutrientData(withFdcID fdcId: Int) -> LabelNutrients {
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(APIKeys.sharedInstance.nutritionAPIKey)")
        var nutrients: LabelNutrients = LabelNutrients(fat: nil, saturatedFat: nil, transFat: nil, cholesterol: nil, sodium: nil, carbohydrates: nil, fiber: nil, sugars: nil, protein: nil, calcium: nil, iron: nil, potassium: nil, calories: nil)
        do {
            let data = try Data(contentsOf: requestUrl!)
            print(data)
            let theData = try JSONDecoder().decode(NutritionAPIFDCIdResults.self, from:data)
            nutrients = theData.labelNutrients
            return nutrients
        }
        catch let DecodingError.dataCorrupted(context) {
                print(context)
            } catch let DecodingError.keyNotFound(key, context) {
                print("Key '\(key)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.valueNotFound(value, context) {
                print("Value '\(value)' not found:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch let DecodingError.typeMismatch(type, context)  {
                print("Type '\(type)' mismatch:", context.debugDescription)
                print("codingPath:", context.codingPath)
            } catch {
                print("error: ", error)
            }
        // catch block from: https://stackoverflow.com/questions/55389926/error-handling-using-jsondecoder-in-swift
        return nutrients
    }
    
    
    
    
    /// This function is similar to `getFoodNutrientData` except that it gets *all* nutrition data associated with the food. This includes packaging details, brand information, and other pieces of data.
    /// - Parameter food: A String representing the food for which the nutrition data should be returned
    /// - Returns: A struct containing all of the relevant information returned from the USDA API call
    func getAllNutritionData(forFood food:String ) -> NutritionAPIFoodSearchResults {
        //usda nutrition api used, homepage: https://fdc.nal.usda.gov/
        //documentation: https://fdc.nal.usda.gov/api-guide.html#bkmk-6

        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(APIKeys.sharedInstance.nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
        var nutritionSearchResults: NutritionAPIFoodSearchResults

        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(NutritionAPIFoodSearchResults.self, from:data)
            nutritionSearchResults = theData
        }
        catch DecodingError.keyNotFound( _ , let context) {
                   fatalError("Failed to decode file from bundle due to missing key not found – \(context.debugDescription)")
               } catch DecodingError.typeMismatch(_, let context) {
                   fatalError("Failed to decode file from bundle due to type mismatch – \(context.debugDescription)")
               } catch DecodingError.valueNotFound(let type, let context) {
                   fatalError("Failed to decode file from bundle due to missing \(type) value – \(context.debugDescription)")
               } catch DecodingError.dataCorrupted(_) {
                   fatalError("Failed to decode file from bundle because it appears to be invalid JSON")
               } catch {
                   fatalError("Failed to decode file from bundle: \(error.localizedDescription)")
               }
        return nutritionSearchResults
    }
    
    
}
