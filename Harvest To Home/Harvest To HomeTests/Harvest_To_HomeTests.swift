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
    
    func testGetFoodsInSeason() throws {
        
        let expectation = self.expectation(description: "Getting foods in season from Firebase")
        
        let foodsInSeason = ["Asparagus", "Spinach", "Green Onions", "Green Peas", "Lettuce", "Beets", "Broccoli", "Brussels Sprouts", "Cabbage", "Cauliflower", "Cherries", "Cucumbers", "Dry Onions", "Gooseberries", "Greens", "Kohlrabi", "Leeks", "Radishes", "Rhubarb", "Strawberries", "Summer Squash", "Tomatoes", "Turnips"]
        
        let vc = ViewController()
        
        vc.getFoodsInSeason(forState: "Missouri", currentMonth: 5, completion: {functionFoods in
            XCTAssertEqual(foodsInSeason, functionFoods)
            
            expectation.fulfill()
        })
        
        waitForExpectations(timeout: 3.0, handler: nil)
    }
    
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

}
