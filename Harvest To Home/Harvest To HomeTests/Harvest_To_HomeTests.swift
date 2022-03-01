//
//  Harvest_To_HomeTests.swift
//  Harvest To HomeTests
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import XCTest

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
        
        let foodsInSeason = ["asparagus", "spnach", "green onions", "green peas", "lettuce", "beets", "brocooli", "brussels sprouts", "cabbage", "cauliflower", "cherries", "cucumbers", "dry onions", "gooseberries", "greens", "kohlrabi", "leeks", "radishes", "rhubarb", "strawberries", "summer squash", "tomatoes", "turnips"]
        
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
        XCTAssertEqual(2, vc.getCurrentMonth())
    }

}
