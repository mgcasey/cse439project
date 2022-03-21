//
//  ViewController.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import UIKit
import Firebase
import CoreLocation
import SwiftUI

class ViewController: UIViewController, CLLocationManagerDelegate {
    
    // Name of food, month that begins season, month that ends season
    typealias FoodInfo = (String, Int, Int)
    
    private let db = Firestore.firestore()
    private let recipeAPIKey = "a5c5ba3605644bdda0cdd175fcd4416f"
    private let nutritionAPIKey = "cmlR0xEcRQc8O1hWXiOfOmAX4HJwL7sYmFthRUBy"
    var state: String = "Missouri"
    var currentMonth: Int = 2
    var foodsInSeason: [String] = []
    lazy var geocoder = CLGeocoder()
    let locationManager = CLLocationManager()
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setCurrentMonth()
        setState()
        
//        addChild(statePickerView)
//        view.addSubview(statePickerView.view)
//        setUpConstraints()
        
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.getFoodsInSeason(forState: self.state, currentMonth: self.currentMonth, completion: {foods in
                self.foodsInSeason = foods
                if self.foodsInSeason.isEmpty {
                    noFoodsInSeasonError(view: self)
                } else {
                    // should i have main inside a completion block?
                    DispatchQueue.main.async {
                        print("Foods in season: \(self.foodsInSeason)")
                        let nutrients = self.getFoodNutrientData(forFood: self.foodsInSeason[0])
                        print("nutrients for \(self.foodsInSeason[0]) are: \(nutrients)")

                    }
                }
                
                
            })
        }
        
        
/** Here's an example of a list of food data to be loaded into firebase. You create an array of
 FoodInfo tuples, with the name of the food first, the month that begins its season, and then the month that ends its season.*/

//        let mo_foods = [("apples", 6, 12), ("apricots", 6, 7), ("blackberries", 6, 9), ("blueberries", 6, 10), ("cantaloupe", 6, 11), ("cherries", 5, 7), ("gooseberries", 5, 7), ("table grapes", 7,11), ("wine grapes", 7, 11), ("nectarines", 6, 9), ("peaches", 6, 10), ("pears", 7, 11), ("plums", 6, 11), ("black raspberries", 6, 7), ("red raspberries", 6, 11), ("strawberries", 5, 9), ("watermelon", 6, 11), ("artichokes", 7,9), ("asparagus", 3,7), ("lima beans", 7, 10), ("snap beans", 6, 11), ("beets", 5, 12), ("broccoli", 5, 12), ("brussels sprouts", 5, 6), ("cabbage", 5, 11), ("carrots", 6, 11), ("cauliflower", 5, 12), ("cucumbers", 5, 11), ("eggplant", 6, 11), ("garlic", 6, 12), ("greens", 5, 12), ("horseradish", 6, 12), ("kohlrabi", 5, 11), ("leeks", 5, 9), ("lettuce", 4, 12), ("okra", 6, 11), ("dry onions", 5, 12), ("green onions", 4, 11), ("green peas", 4, 12), ("southern peas", 7, 11), ("bell peppers", 7, 11), ("hot peppers", 7, 11), ("popcorn", 8, 12), ("potatoes", 6, 12), ("pumpkins", 7, 12), ("radishes", 5, 11), ("rhubarb", 5, 11), ("spinach", 3, 12), ("summer squash", 5, 11), ("winter squash", 7, 12), ("sweet corn", 6, 10), ("sweet potatoes", 8, 12), ("tomatoes", 5, 11), ("turnips", 5, 12)]

        
//        let az_foods = [("Apricots", 6, 7), ("Arugula", 11, 12), ("Avacado", 5, 5), ("Beets", 1, 12), ("Blackberries", 7, 8), ("Black Eyed Peas", 7, 9), ("Bok Choy", 4, 12), ("Broccoli", 1, 6), ("Cabbage", 1, 6), ("Carrots", 1, 12), ("Cauliflower", 1, 6), ("Celery", 1, 6), ("Chard", 4, 12), ("Cilantro", 1, 12), ("Cucumbers", 6, 12), ("Eggplant", 7, 12), ("English Peas", 4, 12), ("Fennel", 1, 12), ("Grapefruit", 1, 6), ("Kale", 1, 4), ("Kohlrabi", 1, 12), ("Leeks", 1, 6), ("Lemons", 1, 10), ("Lettuce", 1, 12), ("Lima Beans", 7, 8), ("Mandarins", 1, 5), ("Navel Orange", 1, 4), ("Nectarines", 6, 7), ("Okra", 7, 9), ("Olallieberries", 6, 8), ("Parsley", 1, 6), ("Peaches", 7, 8), ("Peppers", 7, 12), ("Potatoes", 6, 7), ("Pumpkins", 10, 10), ("Radishes", 1, 12), ("Raspberries", 7, 10), ("Snap Peas", 4, 12), ("Spinach", 1, 6), ("Strawberries", 1, 8), ("String Beans", 6, 9), ("Summer Squash", 6, 9), ("Sweet Onions", 4, 6), ("Sweet Potatoes", 6, 7), ("Tomatoes", 7, 11), ("Turnips", 4, 12), ("Valencia Orange", 6, 7), ("Yellow Wax Beans", 6, 10)]
        
    ///let ia_foods = [("apples", 7, 10), ("blackberries", 7, 7), ("blueberries", 6, 7), ("broccoli", 6,12), ("brussels sprouts", 10, 12), ("bunching greens", 1, 12), ("cabbage", 6, 12), ("carrots", 6, 12), ("cauliflower", 8, 9), ("celery", 9,12), ("chard", 6,9), ("chinese cabbage", 8, 9), ("collards", 6, 12), ("corn", 8,9), ("cucumber", 7, 9), ("eggplant", 8,9), ("figs", 8,9), ("garlic", 9, 12), ("grapes", 7,9), ("head lettuce", 6, 12), ("hot peppers", 8,9), ("kale", 9,12), ("kohlrabi", 1, 12), ("leeks", 10,12), ("lettuce mix", 1, 12), ("melons", 8,9), ("onions", 6, 12), ("oriental greens", 1,12), ("ornamental corn", 9, 12), ("pearl onions", 6,8), ("peaches", 7,8), ("pears", 8,9), ("pumpkins", 9,12), ("parsnips", 10,12), ("peppers", 8,9), ("potatoes", 7,12), ("raspberries", 7, 10), ("snow peas", 6, 12), ("shell peas", 6,7), ("snap peas", 6,12), ("spinach", 1, 12), ("strawberries", 6,6), ("string beans", 7,9), ("summer squash", 7,9), ("sunflowers", 8,9), ("tomatillas", 8,9), ("tomatoes", 7,9), ("turnips", 6,12), ("winter squash", 10, 12)]
        
    ///let ks_foods = [("green beans", 6,10), ("green onions", 5,6), ("herbs", 5, 10), ("lettuce", 5, 10), ("onions", 7,9), ("peaches", 7,9), ("peas", 6,6), ("peppers", 7,8), ("potatoes", 7,8), ("pumpkins", 9,10), ("spinach", 5,10), ("strawberries", 6,6), ("summer squash", 6,9), ("sweet corn", 7,9), ("sweet potatoes", 9,10), ("tomatoes", 7,9), ("watermelon", 7,9)]
        
    ///let ky_foods = [("apples", 7, 12), ("asparagus",  4,6), ("beans", 6,9), ("beets", 6, 10), ("blackberries", 6,10), ("blueberries", 6, 7), ("broccoli", 6,11), ("brussels sprouts", 7, 11), ("cabbage", 6, 11), ("cantaloupe", 7,9), ("carrots", 6, 11), ("cauliflower", 6, 11), ("cucumber", 6, 9), ("eggplant", 7,9), ("grapes", 8,9), ("green onions", 5, 11), ("greens", 4, 11), ("kohlrabi", 5, 10), ("lettuce", 5, 11), ("orka", 6, 9), ("onions", 1,9), ("paw paws", 8, 10), ("peaches", 6, 8), ("pears", 8,11), ("peas", 5, 6), ("peppers", 7, 9), ("plums", 7, 9), ("potatoes", 1, 10), ("pumpkins", 9, 11), ("radishes", 4, 11), ("raspberries", 6, 9), ("sorghum", 9, 11), ("strawberries", 5,6 ), ("summer squash", 6, 10), ("sweet corn", 7, 9), ("sweet potatoes", 1, 12), ("tomatoes", 7, 11), ("turnips", 5, 11), ("watermelon", 7, 10), ("winter squash", 1, 11)]

     ///   let me_foods = [("Apples", 8, 10), ("Arugula", 4, 6), ("Asparagus", 5, 6), ("Snap & Wax Beans", 8, 9), ("Bedding Plants", 5, 7), ("Beets", 7, 10), ("Beet Greens", 6, 8), ("Blackberries", 7, 8), ("Blueberries", 7, 10), ("Bok Choy", 7, 10), ("Broccoli", 6, 10), ("Brussel Sprouts", 9, 11), ("Cabbage", 7, 10), ("Chinese Cabbage", 6, 10), ("Cantaloupes", 8, 9), ("Carrots", 6, 11), ("Cauliflower", 9, 11), ("Celery", 8, 10), ("Chard", 7, 10), ("Corn", 10, 12), ("Cranberries", 10, 11), ("Cucumbers", 7, 9), ("Cut Flowers", 7, 9), ("Eggplant", 7, 9), ("Fiddleheads", 4,5), ("Garlic", 8, 10), ("Grapes", 9, 10), ("Herbs", 6, 10), ("Honey", 7, 9), ("Kale", 7, 11), ("Collards", 7, 11), ("Leeks", 8, 11), ("Lettuce", 5, 11), ("Spinach", 5, 11), ("Maple", 2, 4), ("Morels", 4,5), ("Mung Beans", 1, 12), ("Mushrooms", 1, 12), ("Oats", 8, 10), ("Onion Bulbs", 5, 10), ("Parsley", 7, 10), ("Parsnip", 9, 11), ("Peaches", 7, 9), ("Pears", 8, 10), ("Peas", 6, 8), ("Peppers", 7, 9), ("Plums", 9,9), ("Potatoes", 7, 10), ("Pumpkins", 9, 10), ("Radishes", 5, 9), ("Raspberries", 7, 9 ), ("Red Wheat", 5, 7), ("Rhubarb", 5, 6), ("Rutabaga", 10, 11), ("Scallions", 5, 10), ("Shallots", 8, 9), ("Sorghum", 9, 10), ("Strawberries", 6,7), ("Summer Squash", 7, 9), ("Zucchini", 7, 9), ("Winter Squash", 9, 11), ("Sweet Corn", 7, 9), ("Sweet Potatoes", 9, 10), ("Swiss Chard", 7, 10), ("Tomatoes", 7, 9), ("Turnip", 9, 10), ("Watermelon", 8,9), ("White Wheat", 8,9) ]

      ///  let md_foods = [("Apples", 8, 10), ("Asian Pears", 8, 10), ("Asparagus", 4, 5), ("Beans", 6, 10), ("Blackberries", 6,7), ("Blueberries", 7, 8), ("Broccoli", 3,4), ("Cabbage", 3,4), ("Cantaloupes", 7, 9), ("Cherries", 6,7), ("Cucumbers", 5, 8), ("Eggplant", 7, 9), ("Greens", 3, 5), ("Herbs", 4, 10), ("Nectarines", 7,8), ("Peaches", 6, 9), ("Plums", 6, 9), ("Peas", 5,5), ("Peppers", 7, 9), ("Potatoes", 5, 7), ("Raspberries", 7, 9), ("Rhubarb", 5,6), ("Pumpkins", 9, 10), ("Squash", 6, 10), ("Strawberries", 5,6), ("Sweet Corn", 8, 9), ("Sweet Potatoes", 9, 10), ("Tomatoes", 7, 10), ("Watermelons", 8, 10)]

      ///  let ma_foods = [("Acorn Squash", 8, 10), ("Apples", 1, 12), ("Arugula", 6, 10), ("Asparagus", 5,5), ("Beets", 6, 9), ("Blueberries", 7, 8), ("Bok Choy", 6, 10), ("Broccoli", 7, 11), ("Butternut Squash", 1, 1), ("Cabbage", 6, 11), ("Cantaloupes", 8,8), ("Carrots", 7, 11), ("Cauliflower", 6, 9), ("Celery", 8, 10), ("Chard", 7, 10), ("Cherry Tomatoes", 7, 9), ("Cranberries", 9, 12), ("Cucumbers", 6, 8), ("Eggplant", 7, 9), ("Garlic", 7, 11), ("Green Beans", 7, 9), ("Green & Snap Peas", 6, 9), ("Leeks", 8, 11), ("Lettuce", 5, 10), ("Mung Beans", 1, 12), ("Shiitake Mushrooms", 1,12), ("Onions", 7, 11), ("Peaches", 7, 9), ("Pears", 9,9), ("Peppers", 7, 10), ("Potatoes", 1, 12), ("Pumpkins", 9, 11), ("Radishes", 6, 9), ("Raspberries", 7, 9), ("Redskin Potatoes", 9, 12), ("Salad Greens", 5, 11), ("Scallions", 5, 9), ("Spinach", 5, 10), ("Sprouts", 1, 12), ("Strawberries", 6, 6), ("Summer Squash", 7, 9), ("Sweet Corn", 7, 10), ("Tomatoes", 7, 9), ("Turnips", 8, 10), ("Watermelon", 8,9), ("Winter Squash", 9, 10), ("Zucchini", 7,9)]

      ///  let mi_foods = [("Apples", 8,10), ("Asian Pears", 8, 10), ("Asparagus", 4,6), ("Beans", 6, 10), ("Beets", 7, 9), ("Blackberries", 6,7), ("Blueberries", 7,8), ("Broccoli", 5,6), ("Cabbage",5,6), ("Cantaloupe", 7,9), ("Cherries", 6,7), ("Chestnuts", 9,10), ("Cucumbers", 7,8), ("Eggplant", 7,9), ("Greens", 3,10), ("Herbs", 4,10), ("Nectarines", 7,8), ("Peaches",6,9), ("Peas", 5,6), ("Peppers", 7,9), ("Plums", 9,10), ("Potatoes", 5,7), ("Pumpkins", 9,10), ("Raspberries", 7,9), ("Rhubarb", 5,6), ("Squash", 6,10), ("Strawberries", 5,7), ("Sweet Corn", 8,9), ("Sweet Potatoes", 9,10), ("Tomatoes", 7,10), ("Watermelon", 8,10)]

      ///  let mn_foods = [("Apples", 8,11), ("Asparagus", 5,6), ("Beans", 7,9), ("Blueberries", 7,8), ("Carrots", 8,11), ("Cucumbers", 7, 9), ("Garlic", 8,11), ("Grapes", 8,9), ("Greens", 5, 10), ("Melons", 8,9), ("Onions", 9,11), ("Peppers", 7,9), ("Potatoes", 8,11), ("Raspberries", 6,10), ("Rhubarb", 5,9), ("Strawberries", 6,7), ("Squash", 7,11), ("Sweet Corn", 7,9), ("Tomatoes", 7,9)]
          
       /// let ms_foods = [("Apples", 5,7), ("Bell Peppers", 6,8), ("Blueberries", 5,7), ("Broccoli", 4,6), ("Butter Beans", 6,9), ("Cabbage", 1,1), ("Cauliflower", 4,6), ("Cucumbers", 5,7), ("Eggplant", 6,7), ("English Peas", 4,5), ("Green Beans", 4,6), ("Greens", 3,6), ("Hot Peppers", 6,8), ("Irish Potatoes", 5,6), ("Kale", 3,6), ("Kohlrabi", 4,6), ("Muscadines", 9,10), ("Okra", 6,10), ("Peaches", 5,8), ("Plums", 5,8), ("Pole Beans", 4,6), ("Pumpkins", 10,11), ("Southern Peas", 6,9), ("Strawberries", 3,5), ("Sweet Corn", 5,6), ("Sweet Potatoes", 1, 12), ("Tomatoes", 6,8), ("Watermelon", 6,8), ("White Squash", 6,10), ("Winter Squash", 10,11), ("Yellow Squash", 6,10), ("Zucchini", 6,10)]

       /// let mt_foods = [("Apples",1,12), ("Apricots", 8,8), ("Asparagus", 5,5), ("Basil", 5,10), ("Beans", 7,9), ("Beets",1,3), ("Carrots", 1,3), ("Cherries", 7,8), ("Cucumbers", 7,8), ("Elderberries", 8,11), ("Edible Flowers", 6,10), ("Garlic", 1,3), ("Herbs", 5,11), ("Onions", 1,4) , ("Parsley", 7,10), ("Pasrnips", 1,3), ("Pears",9,11), ("Potatoes", 1,4), ("Pumpkins", 8,11), ("Raspberries", 7,8), ("Safflower", 1,12), ("Shallots", 1,3), ("Sprouts", 1,12), ("Strawberries", 7,8), ("Summer Squash", 8,9), ("Sunflower Seed", 1,12), ("Sweet Corn", 8,9), ("Tomatoes", 6,10), ("Winter Squash", 1,4) ]

       /// let ne_foods = [("Apples",8,10), ("Asparagus", 4,5), ("Beets", 6,10), ("Blackberries", 7,7), ("Broccoli", 6,10), ("Cabbage", 5,5), ("Carrots", 6,10), ("Cherries", 6,7), ("Cucumbers", 7,9), ("Eggplant", 7,9), ("Garlic", 8,10), ("Grapes", 8,9), ("Green Beans", 7,9), ("Gourds", 9,10), ("Herbs", 5,10), ("Kale", 6,10), ("Kohlrabi", 8, 10), ("Leeks", 8,10), ("Lettuce", 5,5), ("Muskmelon", 8,9), ("Onions", 6,10), ("Peas", 6,9), ("Peppers", 7,10), ("Potatoes", 7,10), ("Pumpkins", 9,10), ("Radishes", 5,6), ("Raspberries", 7,7), ("Rhubarb", 4,6), ("Spinach",5,6), ("Squash", 7,10), ("Strawberries", 6,6), ("Sweet Corn", 7,10), ("Tomatoes", 7,10), ("Turnips", 9,10), ("Watermelon", 8,9), ("Zucchini", 6,10) ]
        
        ///let nv_foods = [("Apricots", 6,8), ("Apples", 8,10), ("Artichoke", 6,10), ("Asparagus", 3,6), ("Basil", 5,10), ("Beets", 5,10), ("Blackberries", 7,9), ("Broccoli", 4,5), ("Brussel Sprouts", 4,5), ("Cabbage", 4,5), ("Cantaloupe", 7,11), ("Carrots", 1,12), ("Cauliflower", 5,9), ("Celery", 6,10), ("Cherries", 6,6), ("Collard Greens", 7,10), ("Corn", 7,10), ("Cucumber", 6,10), ("Currants", 6,6), ("Dill", 3,5), ("Eggplant", 6,11), ("Fennel", 6,9), ("Figs", 9,10), ("Garlic", 4,12), ("Goji Berries", 8,10), ("Gourds", 4,10), ("Grapes", 4,10), ("Green Beans", 4,11), ("Green Garlic", 2,6), ("Green Onions", 2,11), ("Hot Peppers",6,11), ("Kale", 1,9), ("Kohlrabi", 7,9), ("Leeks",1,6), ("Lettuce",1,12), ("Melons", 7,11), ("Nectarines",6,9), ("Okra",6,11), ("Onions",3,12), ("Parsnips",1,3), ("Peaches", 7,9), ("Pears",8,10), ("Peas",4,6), ("Plums", 7,8), ("Pomegrantes",1,1), ("Potatoes", 6,11), ("Pumpkins",7,11), ("Radishes", 2,6), ("Raspberries", 7,10), ("Rhubarb", 3,11), ("Salad Greens", 1,12), ("Shallots",5,7), ("Spinach", 1,6), ("Strawberries", 5,10), ("Summer Squash", 5,10), ("Sunchokes", 9,11), ("Sweet Corn", 7,10), ("Sweet Peppers", 6,11), ("Sweet Potato", 7,11), ("Swiss Chard", 5, 12), ("Tomatillos", 5,11), ("Tomatoes",5,11), ("Turnips", 3,12), ("Watermelon", 6,11), ("Winter Squash", 7,12), ("Zucchini", 1,12)]

        ///let nh_foods = [("Apples", 8,10), ("Apricots", 7,8), ("Asian Pears", 8,10), ("Asparagus", 5,6), ("Artichokes", 5,6), ("Beans", 7,9), ("Blackberries", 8,9), ("Beets", 7,10), ("Blueberries", 7,8), ("Beets", 7, 10), ("Blueberries", 7,8), ("Boysenberries", 7,8), ("Broccoli", 6,7), ("Brussel Sprouts", 9,10), ("Cabbage", 6,10), ("Cantaloupes", 7,9), ("Celery", 7,8), ("Carrots", 7,10), ("Cherries", 6,7), ("Cranberries", 10,10), ("Cucumbers", 7,9), ("Eggplant", 7,9), ("Gooseberries", 7,8), ("Grapes", 9,10), ("Greens", 6,10), ("Herbs", 6, 10), ("Kale", 7,11), ("Nectarines", 7,11), ("Peaches", 8,9), ("Pears",8,10), ("Peas", 6,7), ("Peppers", 7,9), ("Plums",9,9), ("Potatoes", 6,10), ("Raspberries", 8,9), ("Rhubarb",5,6), ("Pumpkins", 9,10), ("Summer Squash", 7,9), ("Winter Squash", 8,10), ("Saskatoons", 7,8), ("Strawberries", 6,7), ("Sweet Corn", 7,9), ("Sweet Potatoes", 9,10), ("Tomatoes", 7,9), ("Watermelons",8,9) ]

        ///let nj_foods = [("Apples",7,10), ("Asparagus",4,6), ("Beets", 6,11), ("Blackberries", 7,8), ("Blueberries", 6,8),("Broccoli",6,11),("Cabbage",6,11), ("Cauliflower",9,12),("Cherries",6,6), ("Collards",5,11), ("Cranberries",9,11), ("Cucumbers",6,9), ("Eggplant",7,10), ("Grapes",8,9), ("Lettuce",5,11), ("Lima Beans",7,10), ("Okra",7,10), ("Onions",6,9), ("Nectarines",7,9), ("Peaches",7,9), ("Pears",8,9), ("Peas",5,7), ("Peppers",7,11), ("Plums",7,9), ("Potatoes",7,10), ("Pumpkins",9,10), ("Raspberries", 7,10), ("Snap Beans", 6,8), ("Squash", 6,9), ("Spinach",4,6), ("Strawberries",5,6), ("Sweet Corn", 7,9), ("Tomatoes",7,10) ]

        ///let nm_foods = [("Apples",8,9), ("Asparagus", 3,4), ("Beets", 1,12), ("Blackberries", 5,6), ("Blueberries", 6,7), ("Broccoli",1,5), ("Cabbage",1,5),("Carrots",1,5),("Celery",1,5),("Cucumbers",4,8), ("Figs",6,8), ("Grapes",7,8), ("Melons",6,8), ("Nectarines",6,7), ("Peaches",7,8),("Pears",8,8), ("Plums",6,8), ("Pumpkins",8,11), ("Raspberries",7,10), ("Spinach",1,4), ("Strawberries",2,4), ("Summer Squash",4,9),("Sweet Corn",6,9), ("Tomatoes",5,12), ("Winter Squash", 8,10) ]

        ///let ny_foods = [("Apples",7,10), ("Asparagus",4,6), ("Beans",6,11), ("Beets",6,11), ("Blackberries",7,8), ("Blueberries",7,10), ("Broccoli", 6,11), ("Brussels Sprouts",8,12), ("Cabbage",6,11), ("Cauliflower",9,12), ("Cherries",6,8), ("Collards", 5,11), ("Corn", 7,10), ("Cucumbers", 6,9), ("Eggplant",7,10), ("Flowers", 7,10), ("Herbs", 7,10), ("Grapes", 8,9), ("Kale", 6,12), ("Lettuce", 6,8), ("Lima Beans", 7,10), ("Nectarines", 7,9), ("Okra", 7,10),("Onions", 6,9), ("Peaches", 7,9), ("Pears",8,9), ("Peas",5,7),("Peppers",7,11), ("Potatoes",7,10), ("Pumpkins",9,10),("Raspberries",7,8), ("Rhubarb", 5,8),("Snap Beans", 6,8), ("Squash", 7,11), ("Spinach", 4,6), ("Strawberries", 5,7), ("Sweet Corn", 6,10), ("Swiss Chard", 6,8), ("Tomatoes", 7,10), ("Zucchini", 6,10) ]

        ///let nc_foods = [("Apples",1,2), ("Asparagus", 3,4), ("Beets", 5,6), ("Blackberries", 6,7), ("Blueberries", 5,7), ("Bok Choy", 5,6), ("Broccoli", 4,5), ("Butterbeans", 7,8), ("Cabbage", 5,12), ("Cantaloupe", 7,8), ("Carrots", 6,7), ("Cherry Tomatoes", 7,10), ("Collards", 1,12), ("Cucumbers", 6, 11), ("Eggplant", 6,8), ("Figs", 7,9), ("Garlic", 7,8), ("Green Onions", 6,9), ("Green Peas", 5,5), ("Greens", 3,12), ("Herbs", 1,12), ("Honeydew Melons", 7,8), ("Indian Corn", 9,11), ("Kale", 5,6), ("Lettuce", 4,5), ("Muscadine Grapes", 8,10), ("Mushrooms", 3,6), ("Mustard Greens", 4,6), ("Napa Cabbage", 5,6), ("Nectarines", 7,8), ("Okra", 7,8), ("Onion", 6,7), ("Peaches", 6,9), ("Peanuts", 1,12), ("Pears", 8,10), ("Pecans", 11, 12), ("Peppers", 6,8), ("Persimmons", 9,10), ("Plums", 6,8), ("Potatoes", 6,7), ("Pumpkins", 9,10), ("Radishes", 4,6), ("Raspberries", 6,6), ("Romaine Lettuce", 4,5), ("Snap Beans", 6, 9), ("Snow Peas", 5,6), ("Spinach", 1,5), ("Sprite Melons", 7,8), ("Strawberries", 4,6), ("Sweet Corn", 6,9), ("Sweet Potatoes", 1,12), ("Tomatoes", 6,10), ("Turnips", 4,6), ("Watermelon", 7,8), ("Yellow Squash", 5,9), ("Zucchini", 5,9)]

        ///let nd_foods = [("Apples",8,11), ("Asparagus",5,6),("Beans",7,9), ("Bedding Plants", 4,8) , ("Beets", 6, 9), ("Broccoli", 6,10), ("Brussels Sprouts", 9,10), ("Cabbage", 7,11), ("Carrots", 7,11), ("Cauliflower", 8,10), ("Celery", 9,9), ("Cherries", 7,8), ("Chokecherries", 8,9), ("Corn", 7,9), ("Cucumbers", 7,9), ("Currants", 6,7), ("Eggplant", 8,9), ("Eggs", 4,11), ("Endive", 6,9),("Fresh Flowers", 5, 10), ("Grapes", 6,7), ("Green Onion",6,8), ("Herbs",4,10), ("Honey",4,11), ("Juneberries",7,8), ("Kale",6,11), ("Kohlrabi", 6,11), ("Lettuce", 4,9), ("Muskmelon", 8,9), ("Mustard", 6,10), ("Okra",8,9),("Onions",8,11), ("Parsley", 6, 10), ("Parsnips",9,10), ("Peas", 5,7), ("Peppers", 7,9), ("Plums", 8,9), ("Potatoes", 8,11), ("Pumpkins", 8,11), ("Radishes",5,6), ("Raspberries",7,9), ("Rhubarb",5,7), ("Spinach",5,10), ("Strawberries",6,7), ("Summer Squash", 7,9), ("Sweet Potatoes", 9,9), ("Swiss Chard", 4,9),("Tomatoes", 8,9), ("Turnips", 8,10), ("Winter Squash", 9,11), ("Watermelon", 8,9), ("Zucchini",7,9)]

        ///let oh_foods = [("Apples",8,10), ("Asparagus",4,7), ("Beans", 6,10), ("Beets", 6,9), ("Blackberries",7,9), ("Blueberries",6,9), ("Broccoli", 6,7), ("Cabbage", 5,11), ("Cantaloupe", 7,10), ("Carrots", 7,10), ("Cauliflower", 9,11), ("Collards", 5,10), ("Cucumbers", 6,10), ("Eggplant", 7,10), ("Endive", 5,10), ("Escarole", 5,10), ("Grapes", 8,10), ("Kale", 5,10), ("Leeks", 7,11), ("Leafy Lettuce", 5, 10), ("Mustard Greens", 5, 10), ("Onions", 6, 10), ("Parsips", 8, 11), ("Peaches", 7, 9), ("Peas", 6,7), ("Peppers", 6, 10), ("Potatoes", 7, 11), ("Pumpkins", 9,11), ("Radishes", 5, 11), ("Raspberries", 6, 10), ("Rhubarb", 4, 7), ("Spinach", 5, 10), ("Strawberries", 4, 7), ("Summer Squash", 6, 10), ("Sweet Corn", 6, 10), ("Tomatoes", 6, 10), ("Turnip Greens", 5, 10), ("Turnips", 8, 11), ("Watermelon", 8, 10), ("Winter Squash", 8, 11)]

       /// let ok_foods = [("Apples",7, 10), ("Blackberries", 7,7), ("Blueberries", 5, 7), ("Broccoli", 5, 12), ("Brussels Sprouts", 10, 12), ("Bunching Greens", 1, 7), ("Cabbage", 5, 12), ("Carrots", 5, 12), ("Cauliflower", 8,9), ("Celery", 9,12), ("Chard", 5, 9), ("Chinese Cabbage", 8,9), ("Collards", 5, 12), ("Corn", 8,9), ("Cucumber", 7,9), ("Eggplant", 8,9), ("Figs", 8,9), ("Garlic", 9,12), ("Grapes", 7,9), ("Head Lettuce", 5,7), ("Hot Peppers", 8,9), ("Kale", 9,12), ("Kohlrabi", 1, 12), ("Leeks", 10, 12), ("Lettuce Mix", 1, 7), ("Melons", 8,9), ("Onions", 5, 12), ("Oriental Greens", 1, 6), ("Ornamental Corn", 9, 12), ("Parsnips", 10, 12), ("Peaches", 7,8), ("Pearl Onions", 5, 8), ("Pears", 8,9), ("Peppers", 8,9), ("Potatoes", 7,12), ("Pumpkins", 9, 12), ("Raspberries", 7, 10), ("Shell Peas", 5, 7), ("Snap Peas", 5,7), ("Snow Peas", 5,7), ("Spinach", 1, 6), ("Strawberries", 5,6), ("String Beans", 7,9), ("Summer Squash", 7,9), ("Sunflowers", 8,9), ("Tomatillas", 8,9), ("Tomatoes", 7,9), ("Turnips", 5,7), ("Winter Squash", 10, 12) ]

        //let or_foods = [("Apples",1, 12), ("Apricots", 7,8), ("Asparagus", 4,6), ("Beets", 7,8), ("Blackberries", 6,8), ("Blueberries", 7,9), ("Broccoli", 6, 11), ("Brussel Sprouts", 7,10), ("Cabbage", 7,10), ("Carrots", 7,11), ("Cauliflower", 5, 11), ("Cherries", 6, 8), ("Corn", 8, 10),("Cucumber", 7,10), ("Eggplant", 7, 10), ("Garlic", 1, 5), ("Grapes", 9,10), ("Green Beans", 7,9), ("Hazelnuts", 1, 7), ("Kohlrabi", 6,10), ("Lettuce", 4, 10), ("Melons", 7,10), ("Mushrooms", 1,11), ("Nectarines", 7,8), ("Onions", 1, 4), ("Parsnips", 7,11), ("Peaches", 7, 10), ("Pears", 1, 12), ("Peas", 8,9), ("Peppers", 8,10), ("Plums", 8,9), ("Potatoes", 1, 11), ("Pumpkins", 10,10), ("Radishes", 5,10), ("Red Raspberries", 6,9), ("Rhubarb", 3,8), ("Rutabagas", 1,1), ("Salad Greens", 5,11), ("Strawberries", 5,8), ("Squash", 6, 11), ("Tomatoes", 7, 10), ("Turnips", 1,1)]

        ///let pa_foods = [("Apricots", 7,7), ("Apples", 7,10), ("Asparagus", 4,6), ("Blackberries", 7,8), ("Blueberries", 6,8), ("Broccoli", 6,11), ("Cabbage", 6,11), ("Cauliflower", 9,12), ("Cherries", 6,7), ("Collards", 5,11), ("Cucumbers", 6,9), ("Eggplant", 7,10), ("Grapes", 8,9), ("Flowers", 7,10), ("Herbs", 7,10), ("Lima Beans", 7,10), ("Nectarines", 7,9), ("Okra", 7,10), ("Onions", 6,9), ("Peaches", 7,9), ("Pears", 8,9), ("Peas", 5,7), ("Peppers", 7,11), ("Plums", 7,8), ("Potatoes", 7,10), ("Pumpkins", 9,10), ("Raspberries", 7,8), ("Rhubarb", 5,6), ("Snap Beans", 6, 8), ("Squash", 6,9), ("Spinach", 4,6), ("Strawberries", 5,6), ("Sweet Corn", 7,9), ("Tomatoes", 7,10)]

        ///let ri_foods = [("Apples",7,10), ("Asparagus", 4,6), ("Beans", 7,10), ("Beets", 5,10), ("Blackberries", 7,8), ("Blueberries", 7,10), ("Broccoli", 6,11), ("Cabbage", 6,11), ("Cauliflower", 9,12), ("Cherries", 6,6), ("Collards", 5,11), ("Cucumbers", 6,9), ("Eggplant", 7,10), ("Flowers", 7,10), ("Herbs", 7,10), ("Grapes", 8,9), ("Lima Beans", 7,10), ("Nectarines", 7,9), ("Okra", 7,10), ("Onions", 6, 9), ("Peaches", 7,9), ("Pears", 8,9), ("Peas", 5,10), ("Peppers", 7,11), ("Potatoes", 7,10), ("Pumpkins", 9,10), ("Raspberries", 7,10), ("Rhubarb", 5,8), ("Snap Beans", 6,8), ("Squash", 6,9), ("Spinach", 4,7), ("Strawberries", 5,7), ("Sweet Corn", 7,10), ("Tomatoes", 7,10)]

        ///let sc_foods = [("Apples",9,11), ("Asian Pears", 9,10), ("Asparagus", 4,5), ("Beans", 7,8), ("Blackberries", 8,9), ("Blueberries", 7,8), ("Broccoli", 4,5), ("Cabbage", 4,5), ("Cantaloupes", 8,9), ("Cherries", 6,7), ("Cucumbers", 6,8), ("Eggplant", 8,9), ("Gooseberries", 7,8), ("Grapes", 8,9), ("Greens", 3,5), ("Herbs", 4, 10), ("Kale", 9,11), ("Nectarines", 7,8), ("Peaches", 7,9), ("Peas", 5,5), ("Peppers", 8,9), ("Plums", 9,9), ("Potatoes", 9,10), ("Raspberries", 6,6), ("Rhubarb", 6,6), ("Pumpkins", 9,10), ("Squash", 6,10), ("Strawberries", 5,6), ("Sweet Corn", 8,9), ("Sweet Potatoes", 9,10), ("Tomatoes", 7,10), ("Watermelons", 8,9)]
        
        ///let la_foods = [("Apples", 6,10), ("Asian Pears", 7, 10), ("Asparagus", 2,6), ("Beans", 5,10), ("Blackberries",5,7), ("Blueberries", 5,8), ("Broccoli", 1,5), ("Cabbage", 1,5), ("Cantaloupes", 7,10), ("Carrots",1,12), ("Cauliflower", 1,12), ("Celery", 1,12), ("Cherries", 6,7), ("Collards", 1,12),("Cucumbers",5,8), ("Eggplant",7,9), ("Figs",6,10), ("Garlic",3,7), ("Gooseberries",7,8), ("Grapefruit",7,8), ("Grapes", 7,8), ("Greens",3,5), ("Herbs",4,10), ("Kale", 7,11), ("Lemons",1,12), ("Lettuce",1,12), ("Mandarains", 1,12), ("Mayhaws",4,5), ("Muscadines", 8,10), ("Nectarines", 7,8), ("Okra", 6,11), ("Onions", 3,8), ("Oranges",1,12), ("Peaches", 6,9), ("Pears",7,9), ("Peas", 5,5), ("Peppers",7,9), ("Persimmons", 9,11), ("Plums", 9,9), ("Pomegranates", 9,11), ("Potatoes", 5,7), ("Pumpkins",9,10), ("Raspberries", 7,10), ("Rhubarb", 5,6), ("Spinach", 1,5), ("Summer Squash", 6,10), ("Strawberries",3,5), ("Sweet Corn", 8,9), ("Sweet Potatoes", 9,10), ("Swiss Chard", 1,12), ("Tangerines", 1,12), ("Tomatoes", 6,10), ("Turnip", 1,12), ("Watermelons", 8,10)]
     
        let co_foods = [("Apples", 8,11), ("Apricots", 7,8), ("Arugula", 5,10), ("Asparagus", 5,6), ("Beets", 7,10), ("Bell Peppers", 8,9), ("Broccoli", 7,10), ("Cabbage", 7,10), ("Cauliflower", 7,10), ("Cantaloupe", 7,9), ("Carrots", 8,11), ("Celery", 7,10), ("Chard", 6,10), ("Cherries", 6,7), ("Chile Peppers", 8,10), ("Chinese Cabbage", 6,10), ("Collards", 5,10), ("Cucumbers", 1, 12), ("Eggplant", 8,10), ("Grapes", 9,10), ("Green Beans", 7,9), ("Herbs", 8,10), ("Honeydew", 8,10), ("Kale", 5,10), ("Lettuce", 5,10), ("Mustard", 5,10), ("Onions", 8,11), ("Peaches", 7,9), ("Pears", 8,10), ("Plums", 8,9), ("Potatoes", 1,12), ("Pumpkins", 9,10), ("Raspberries", 8,10), ("Summer Squash", 7,9), ("Spinach", 4,11), ("Strawberries", 6,9), ("Sweet Corn", 7,10), ("Tomatoes", 1, 12), ("Turnips", 5,10), ("Watermelon", 7,9), ("Winter Squash", 1,2)]

        let ct_foods = [("Apples", 7,10), ("Asparagus", 4,6), ("Beans", 7,10), ("Beets", 5,10), ("Blackberries", 7,8), ("Blueberries", 7,10), ("Broccoli", 6,11), ("Cabbage", 6,11), ("Cauliflower", 9,12), ("Cherries", 6,6), ("Collards", 5, 11), ("Cucumbers", 6,9), ("Eggplant", 7,10), ("Grapes", 8,9), ("Lima Beans", 7,10), ("Okra", 7,10), ("Onions", 6,9), ("Nectarines", 7,9), ("Peaches", 7,9), ("Pears", 8,9), ("Peas", 5,10), ("Peppers", 7,11), ("Potatoes", 7,10), ("Pumpkins", 9,10), ("Raspberries", 7,10), ("Rhubarb", 5,8), ("Snap Beans", 6,8), ("Squash", 6,9), ("Spinach", 4,6), ("Strawberries", 5,7), ("Sweet Corn", 7,10), ("Tomatoes", 7,10)]

        let de_foods = [("Apples", 7,11), ("Asparagus", 4,6), ("Black Eyed Peas", 7,10), ("Blueberries", 6,8), ("Broccoli", 6,8), ("Brussels Sprouts", 7,11), ("Cabbage", 6,11), ("Cantaloupe", 6,9), ("Carrots", 7,11), ("Cauliflower", 6,11), ("Celery", 6,7), ("Chesnuts", 9,11), ("Collard Greens", 9,11), ("Cucumbers", 6,10), ("Eggplant", 7,10), ("Green Onions", 5,11), ("Herbs", 6,10), ("Kale", 9,11), ("Leaf Lettuce", 5,7), ("Lima Beans", 7,10), ("Mushrooms", 4,11), ("Nectarines", 7,9), ("Okra", 7,9), ("Onions", 6,9), ("Parsley", 5,11), ("Peaches", 6,9), ("Pears", 8,10), ("Peas", 5,7), ("Peppers", 8,10), ("Plums", 6,8), ("Potatoes", 6,8), ("Pumpkins", 8,11), ("Radishes", 5,10), ("Raspberries", 6,8), ("Snap Beans", 6,10), ("Snow Peas", 5,6), ("Spinach", 4,6), ("Squash", 7,9), ("Strawberries", 5,6), ("Sugar Peas", 5,6), ("Sweet Cherries", 6,7), ("Sweet Corn", 6,10), ("Sweet Potatoes", 8,11), ("Tomatoes", 6,10), ("Turnip Greens", 9,11), ("Turnips", 1,5), ("Watermelon", 7,10)]

        let fl_foods = [("Avocado", 1,1), ("Bell Peppers", 1,5), ("Blueberries", 4,5), ("Broccoli", 1,3), ("Cabbage", 1,5), ("Cantaloupe", 4,6), ("Carambola", 1,4), ("Carrots", 4,5), ("Cauliflower", 1,4), ("Celery", 1,5), ("Cucumber", 3,5), ("Eggplant", 1,6), ("Grapefruit", 1,5), ("Guava", 1,12), ("Lettuce", 1,4), ("Longan", 7,8), ("Lychee", 6,7), ("Mango", 5,8), ("Mushrooms", 1, 12), ("Oranges", 1, 6), ("Papaya", 2,6), ("Passion Fruit", 1,1), ("Peaches", 4,5), ("Peanuts", 1,11), ("Potatoes", 2,6), ("Radishes", 1,5), ("Snap Beans", 1,5), ("Spinach", 3,4), ("Squash", 1,5), ("Strawberries", 1,4), ("Sweet Corn", 1,6), ("Tangerines", 1,5), ("Tomatoes", 1,6), ("Watermelon", 4,7)]

//        writeFoodDataToFirebase(forState: self.state, foodData: az_foods)


        let ga_foods = [("Apples", 7,11), ("Blackberries", 6,7), ("Blueberries", 6,8), ("Cabbage", 5,9), ("Cantaloupe", 6,8), ("Collards", 1,6), ("Cucumbers", 6,8), ("Field Peas", 5,10), ("Green Onions", 1, 6), ("Irish Potatoes", 5,9), ("Lima Beans", 5,6), ("Muscadines", 7,10), ("Okra", 5,10), ("Peaches", 5,8), ("Peanuts", 8,11), ("Pears", 8,11), ("Pecans", 9,12), ("Peppers", 6,9), ("Plums", 7,8), ("Pole Beans", 5,11), ("Snap Beans", 5, 11), ("Pumpkins", 9,11), ("Strawberries", 3,6), ("Sweet Corn", 6,8), ("Sweet Potatoes", 7,11), ("Turnips", 1,3), ("Vidalia Onions", 4,6), ("Watermelons", 6,9)]

        let hi_foods = [("American Parsley", 3,6), ("Asian Cabbage", 8,12), ("Atemoya", 10, 12), ("Avocado", 1,2), ("Baby Greens Lettuce", 8,12), ("Bananas", 6,10), ("Beans", 4,8), ("Bittermelon",2,6), ("Burdock", 8,12), ("Chinese Cabbage", 1,11), ("Cantaloupe", 6,8), ("Celery", 4,8), ("Sweet Corn", 2,6), ("Cucumbers", 4,8), ("Daikon", 7,10), ("Eggplant", 3,6), ("Ginger Root",4,8), ("Green Onion", 7,10), ("Green Pepper", 4,8), ("Head Cabbage", 2,6), ("Heart of Palm", 1,12), ("Herbs", 1,12), ("Honeydew", 5,9), ("Leaf Lettuce", 3,7), ("Limes", 1,3), ("Longan", 8,10), ("Luau Leaf", 6,8), ("Lychee", 5,9), ("Mangos", 3,11), ("Mushrooms", 1,12), ("Oranges", 1,4), ("Oriental Squash",6,9), ("Papayas",3,11),("Persimmon",9,10), ("Pineapple",4,9), ("Pumpkins",8,12), ("Rambutan",1,3), ("Romaine Lettuce", 6,9), ("Round Onion", 4,8), ("Sprouts", 1,12), ("Strawberry",1,4), ("Starfruit",1,4), ("Sweet Potatoes",2,6), ("Tangerine",1,1), ("Taro", 3,7), ("Tomatoes", 5,9), ("Watercress",5,9), ("Watermelon",6,9), ("Zucchini",8,12)]

        let id_foods = [("Apples", 1,4), ("Apricots", 7,8), ("Asparagus",4,5), ("Beets",7,10), ("Berries", 6,9), ("Carrots", 7,10), ("Cherries", 7,8), ("Corn", 7,9), ("Cucumbers", 7,9), ("Flowers", 3,12), ("Plants", 3,12), ("Fresh Herbs", 3,11), ("Garden Beans", 7,9), ("Grapes", 9,10), ("Greens", 3,11), ("Melons", 7,9), ("Nectarines", 8,9), ("Onions", 1,12), ("Peaches",8,9), ("Pears", 9,11), ("Peas", 5,6), ("Peppers",7,9), ("Plums", 8,9), ("Potatoes", 1,12), ("Pumpkins",9,11), ("Radishes", 5,8), ("Rhubarb", 5,8), ("Summer Squash", 7,9), ("Tomatoes", 7,10), ("Winter Squash", 8,12)]

        let il_foods = [("Apples", 6,11), ("Artichokes",7,8), ("Asparagus",4,6), ("Beans",6,8), ("Bell Peppers", 7,11), ("Berries", 6,9), ("Cabbage",5,7), ("Carrots", 6,9), ("Cauliflower", 8,10), ("Cherries", 5,7), ("Corn", 7,10), ("Cucumbers", 8,10), ("Eggplant", 6,10), ("Garlic", 6,11), ("Grapes", 7,10), ("Greens", 5,5), ("Herbs", 8,10), ("Horseradish", 6,11), ("Leeks", 5,8), ("Lettuce", 4,6), ("Melons", 6,9), ("Nectarines", 6,9), ("Okra", 6,10), ("Onions", 4,11), ("Peaches", 6,9), ("Peas", 4,11), ("Plums", 6,10), ("Potatoes", 6,11), ("Pumpkins", 8,11), ("Radishes", 5,10), ("Rhubarb", 5,10), ("Spinach", 4,6), ("Sprouts", 5,5), ("Squash", 5,11), ("Strawberries", 5,6), ("Sweet Potatoes", 8,11), ("Tomatoes", 6,10), ("Turnips", 6,10)]

        let in_foods = [("Apples", 7,10), ("Asparagus", 4,6), ("Beets", 5,12), ("Blackberries", 6,8), ("Blueberries", 6,9), ("Broccoli", 5,7), ("Brussels Sprouts", 7,10), ("Cabbage", 5,10), ("Cantaloupe", 7,10), ("Carrots", 7, 11), ("Cauliflower", 5,6), ("Cherries", 6,7), ("Collards", 4,6), ("Eggplant", 7,9), ("Grapes", 7,10), ("Green Peas", 4,6), ("Hot Peppers", 7,9), ("Lettuce", 4,6), ("Lima Beans", 9,10), ("Mushrooms", 4,11), ("Onions", 7,11), ("Peaches", 6,9), ("Plums", 7,8), ("Potatoes", 7,10), ("Pumpkins", 9,10), ("Radishes", 4,5), ("Raspberries", 6,9), ("Snap Beans", 6,10), ("Spinach", 4,6), ("Strawberries", 5,7), ("Summer Squash", 5,10), ("Sweet Corn", 5,9), ("Tomatoes", 5,9), ("Turnips", 4,6), ("Watermelon", 7,10), ("Winter Squash", 8,11)]
        

    //override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
      //  switch segue.identifier{
       // case "tabVCSegue":
         //   let tabBarVC = segue.destination as! UITabBarController
           // let mainVC = tabBarVC.viewControllers![indexTabVC] as! ViewController
          //  let foodVC = tabBarVC.viewControllers![indexTabVC+1] as! FoodListVC
    //    default:
    //        print("Unknown segue: \(segue.identifier ?? "nil")")
    //    }
        
    }
    
// MARK: Firebase Methods
    
    /// This function queries Firestore to retrieve all of the seasonal foods for the passed in month and state. The return will be an array of strings of all of the foods' names.
    /// - Parameters:
    ///   - state: a String representing the state that the user is currently in
    ///   - currentMonth: an Int representing the current month of where the user is
    /// - Returns: an array of Strings that consists of the names of all the foods currently in season
    func getFoodsInSeason(forState state: String,
                            currentMonth: Int,
                            completion: @escaping (_ foods:[String]) -> Void) {

        var foodsInSeason = [String]()
        db.collection("States").document(state).collection("Produce").whereField("begin", isLessThanOrEqualTo: currentMonth).getDocuments() { (querySnapshot, err) in
            if let err = err {
                print("Error getting documents: \(err)")
            } else {
                for document in querySnapshot!.documents {
                    
                    guard let data = try?  JSONSerialization.data(withJSONObject: document.data(), options: []) else { return }
                    
                    guard let food = try? JSONDecoder().decode(FBSeasonalFood.self, from: data) else { return }
                    
                    if food.end > currentMonth {
                        foodsInSeason.append(food.name)
                    }
                    
//                    if let data = try?  JSONSerialization.data(withJSONObject: document.data(), options: []) {
//                        if let food = try? JSONDecoder().decode(FBSeasonalFood.self, from: data) {
//                            if food.end > currentMonth {
//                                foodsInSeason.append(food.name)
//                            }
//                        }
//                    }
                }
                
                completion(foodsInSeason)
            }
        }
    }
    
    
    
    /// This function writes data to the Firebase database, specifically foods and the beginning and end months to their seasons
    /// - Parameters:
    ///   - forState: String representing the state that the data is for
    ///   - foodData: array of FoodInfo tuples representing the data to be written to the database
    func writeFoodDataToFirebase(forState state:String, foodData:[FoodInfo]) {
        for food in foodData {
            let name = food.0
            let begin_month = food.1
            let end_month = food.2
            db.collection("States").document(state).collection("Produce").document(name).setData([
                "name": name.capitalized,
                "begin": begin_month,
                "end": end_month
            ]) { err in
                if let err = err {
                    print("Error writing document: \(err)")
                } else {
                    print("Document successfully written!")
                }
            }

        }
        
    }
    
    
    
// MARK: Recipe API Methods
    
    
    /// This function gets the recipe details for a given recipe ID.
    /// - Parameter recipeId: A unique identifier for the recipe in Spoonacular's API.
    func getRecipeDetails(forRecipeId recipeId: Int) -> RecipeDetails {
        let requestUrl = URL(string:"https://api.spoonacular.com/recipes/\(recipeId)/information?apiKey=\(recipeAPIKey)&includeNutrition=false")
        
        
        let recipeDetails = RecipeDetails(id: 0, title: "", image: "", imageType: "", summary: nil, servings: 0, readyInMinutes: 0, license: "", sourceName: "", sourceUrl: "", spoonacularSourceUrl: "", aggregateLikes: 0, healthScore: 0.0, spoonacularScore: 0.0, pricePerServing: 0.0, analyzedInstructions: nil, cheap: false, creditsText: "", cuisines: [nil], dairyFree: true, diets: [nil], gaps: "", glutenFree: nil, instructions: nil, ketogenic: nil, lowFodmap: nil, occasions: [nil], sustainable: nil, vegan: nil, vegetarian: nil, veryHealthy: nil, veryPopular: nil, whole30: nil, weightWatcherSmartPoints: nil, dishTypes: [nil], extendedIngredients: nil)
        
        do {
            let data = try Data(contentsOf: requestUrl!)
            let theData = try JSONDecoder().decode(RecipeDetails.self, from:data)
            return theData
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
        
//        let data = try! Data(contentsOf: requestUrl!)
//        let theData = try! JSONDecoder().decode(RecipeDetails.self, from:data)
//        print(theData)
//        return theData
                                          
        return recipeDetails
        
    }
    
    
    func recipeAPICall() {
        //spoonacular api use for recipes: https://spoonacular.com/food-api/docs
        //api key = a5c5ba3605644bdda0cdd175fcd4416f
        //DISCLAIMER -- we have a limit of 150 points per day on free account, this will likely run out quick? so test sparingly
//        https://api.spoonacular.com/recipes/findByIngredients
        let julySeasonal = "apples,+beans,+blackberries,+cantaloupes,+cucumbers,+eggplant,+herbs,+nectarines,+peaches,+peppers,+potatoes,+raspberries,+squash,+tomatoes"
        let numberOfFoods = "14"
        
//        let apiKey = "a5c5ba3605644bdda0cdd175fcd4416f"
        let requestUrl = URL(string: "https://api.spoonacular.com/recipes/findByIngredients?apiKey=\(recipeAPIKey)&ingredients=\(julySeasonal)&number=\(numberOfFoods)")
        
        let data = try! Data(contentsOf: requestUrl!)
        let theData = try! JSONDecoder().decode([RecipeAPIResults].self, from:data)
        print(theData[1])
        print(getRecipeDetails(forRecipeId: theData[1].id))
    }
    
    
    
    
// MARK: Nutrition API Methods
    
    
    
    /// This function calls the USDA Nutrition API using an FDC ID, which is a unique Int that represents a unique item of food in the USDA's API system.
    /// - Parameter fdcId: An Int representing a unique identifier for a food item in the USDA's API system.
    /// - Returns: A list of LabelNutrients, which includes the name of the nutrients as well as their values.
    func getNutrientData(withFdcID fdcId: Int) -> LabelNutrients {
//        let fdcId = "2015943"
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/food/\(fdcId)?api_key=\(nutritionAPIKey)")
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
    
    
    
    /// This function gets the nutrient data for a given food.
    /// - Parameter food: String representing the food whose nutrients are to be found
    /// - Returns: An array of SearchNutrients that contains information about common nutrients in the food
    func getFoodNutrientData(forFood food:String) -> [SearchNutrient] {
        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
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
    
    
    
    /// This function is similar to `getFoodNutrientData` except that it gets *all* nutrition data associated with the food. This includes packaging details, brand information, and other pieces of data.
    /// - Parameter food: A String representing the food for which the nutrition data should be returned
    /// - Returns: A struct containing all of the relevant information returned from the USDA API call
    func getAllNutritionData(forFood food:String ) -> NutritionAPIFoodSearchResults {
        //usda nutrition api used, homepage: https://fdc.nal.usda.gov/
        //documentation: https://fdc.nal.usda.gov/api-guide.html#bkmk-6

        let foodNameNoSpaces = food.replacingOccurrences(of: " ", with: "%20")
        
        let requestUrl = URL(string: "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=\(nutritionAPIKey)&query=\(foodNameNoSpaces)&pageSize=1")
        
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
    
    
    // MARK: Location and Time Setter Methods
    

    func setState() {
        let locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.requestLocation()
    }
    

    
    
    /// This function sets the current month variable using Swift's built-in Date and Calendar classes.
    func setCurrentMonth() {
        let date = Date() // gets current date
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: date)
        self.currentMonth = currentMonth
    }
    
    
    // MARK: Location and Time Getter Methods

    
    /// This function is a simple getter method for the state the user is in.
    /// - Returns: String representing the state that the user is currently in.
    func getState() -> String {
        return state
    }
    
    
    /// This function is a simple getter method for the current month.
    /// - Returns: Int representing the current month.
    func getCurrentMonth() -> Int {
        return currentMonth
    }
    
    
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    func presentPickerView() {
        let bridge = ViewModel()
        
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in

            let defaults = UserDefaults.standard
            defaults.set(state, forKey:"currentState")
            self.state = state
        }
        self.present(statePickerView, animated: true, completion: nil)

    }
    
    
    // MARK: CLLocationManagerDelegate
    
    // Location manager function stubs taken from: https://www.advancedswift.com/user-location-in-swift/
    
    
    /// This function is part of the `CLLocationManagerDelegate` and it is used to reverse geocode the location returned from the request. This allows us to set the view controller's state variable as an understandable and printable String instead of a coordinate of latitude and longitude.
    /// - Parameters:
    ///   - manager: CLLocationManager
    ///   - locations: [CLLocation]
    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        if let location = locations.first {
            // Handle location update
            
            geocoder.reverseGeocodeLocation(location, completionHandler: { (placemarks, error) in
                if let error = error {
                    print("Unable to reverse geocode location.")
                    print("\(error.localizedDescription)")
                } else {
                    if let placemarks = placemarks {
                        let placemark = placemarks.first
                        if let state = placemark?.administrativeArea {
                            // set state
                            self.state = state.longStateName()
                            return
                            
                        }
    
                    }
                }
                couldNotFindLocationError(view:self)

            })
        }
    }
    
    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        guard let err = error as? CLError else { return }
        
        if err.code == CLError.locationUnknown {
            print("error: \(err.localizedDescription)")
        } else if err.code == CLError.headingFailure {
            couldNotFindLocationError(view:self)
        } else if err.code == CLError.denied {
            couldNotFindLocationError(view:self)
        }

    
        
        // Handle failure to get a user’s location
//        couldNotFindLocationError(view: self)
        
    }
    
    
    // stub from https://sarunw.com/posts/how-to-request-user-location/
    /// This function checks the user's location settings for the app. If the location has not been determined, the user is prompted for their preference with Apple's built-in dialog box. If the location has been denied, a picker view will pop up and have the user input their state, which will be stored in User Defaults. If the location has been granted, the backend automatically requests the user's location and updates the `state` field.
    /// - Parameters:
    ///   - manager: CLLocationManager
    ///   - status: CLAuthorizationStatus representing the user's settings for location access
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
                case .notDetermined:
                    print("notDetermined")
                    manager.requestWhenInUseAuthorization()
                case .restricted:
                    print("restricted")
                    // Inform user about the restriction
                    break
                case .denied:
                    print("denied")
            
                    let defaults = UserDefaults.standard
                    if let state = defaults.string(forKey: "currentState") {
                        print("current state: \(state)")
                        self.state = state
                    } else {
                        presentPickerView()
                    }
                    break
                case .authorizedAlways, .authorizedWhenInUse:
                    print("authorized")
                    manager.requestLocation()
        @unknown default:
            // handle other cases
            self.state = "Missouri"
//            couldNotFindLocationError(view: self)
        }
    }

}

