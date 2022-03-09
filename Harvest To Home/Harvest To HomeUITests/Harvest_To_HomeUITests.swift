//
//  Harvest_To_HomeUITests.swift
//  Harvest To HomeUITests
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import XCTest
import CoreLocation

class Harvest_To_HomeUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testTabBarButtons() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssert(app.tabBars["Tab Bar"].exists)
        XCTAssert(app.tabBars["Tab Bar"].buttons["Recipe"].exists)
        XCTAssert(app.tabBars["Tab Bar"].buttons["Foods"].exists)
    }

    func testRecipeTab() throws {
        // UI tests must launch the application that they test.
//        let app = XCUIApplication()
//        app.launch()
        
        let app = XCUIApplication()
        app.launch()
        
        XCTAssert(app.tabBars["Tab Bar"].buttons["Recipe"].exists)
        app.tabBars["Tab Bar"].buttons["Recipe"].tap()
        XCTAssert(app.tables.element(boundBy: 0).exists)
        
        XCTAssert(app.tables.element(boundBy: 0).cells.element.waitForExistence(timeout: 3))
        
        XCTAssertGreaterThan(app.tables.element(boundBy: 0).cells.count, 0)
        XCTAssert(app.tables.cells.staticTexts["Recipe Title"].exists)
        XCTAssert(app.tables.cells.images["Recipe Image"].exists)
        
        
            
    }
    
    func testRecipeDetailView() throws {
        let app = XCUIApplication()
        app.launch()
        
        app.tabBars["Tab Bar"].buttons["Recipe"].tap()
        XCTAssert(app.tables.element(boundBy: 0).cells.element(boundBy: 0).waitForExistence(timeout: 3))
        app.tables.element(boundBy: 0).cells.element(boundBy: 0).tap()
        
        XCTAssert(app.staticTexts["Recipe Title"].exists)
        XCTAssert(app.images["Recipe Image"].exists)
        
        
        app.navigationBars["Harvest_To_Home.DetailedRecipe"].buttons["Recipes"].tap()

//        XCTAssert(app.textViews.element.waitForExistence(timeout: 2))

    }
    
    
    func testPickerView() throws {
        let app = XCUIApplication()
        app.launch()
        
        //        let defaults = UserDefaults.standard
        //
        //        if let state = defaults.string(forKey: "currentState") {
        //            XCTAssertNotNil(state)
        //
        //        } else {
        //            XCUIApplication().alerts["Allow “Harvest To Home” to use your location?"].scrollViews.otherElements.buttons["Allow While Using App"].tap()
        //
        //
        //        }
        
                
//        XCUIApplication().alerts["Allow “Harvest To Home” to use your location?"].scrollViews.otherElements.buttons["Don’t Allow"].tap()
        
    
                
//        if let state = defaults.string(forKey: "currentState") {
//            XCTAssertNotNil(state)
//
//        }
        
        
    }

    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
    
    
}
