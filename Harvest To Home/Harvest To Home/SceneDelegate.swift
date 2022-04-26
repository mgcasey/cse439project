//
//  SceneDelegate.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/2/22.
//

import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
    
    // from this tutorial: https://gits.id/blog/how-to-make-app-widgets-ios-different-sizes/
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            return NSLog("No URL passed to open the app")
        }
        
        handleURL(url: url)
    }


}

// Also from https://gits.id/blog/how-to-make-app-widgets-ios-different-sizes/
extension SceneDelegate {
    
    func handleURL(url: URL) {
        // Read/Get Data
        guard let groupDefaults = UserDefaults(suiteName: "group.com.harvesttohome.harvesttohome") else {
            return
        }
        
        guard let data = groupDefaults.data(forKey: "widgetRecipe") else {
            showNoRecipeAlert(forURL: url)
            return
        }
        
        do {
            // Create JSON Decoder
            let decoder = JSONDecoder()

            // Decode Note
            let recipe = try decoder.decode(RecipeForWidget.self, from: data)
            
            let detailedRecipe = DetailedRecipe()
            detailedRecipe.name = recipe.recipeDetails?.title ?? "Recipe Title"
            if let image = recipe.image {
                detailedRecipe.image = UIImage(data: image)!
            } else {
                detailedRecipe.image = UIImage(named: "BlankImage")!

            }
            detailedRecipe.recipeId = recipe.recipeDetails?.id ?? 0
            
            if let nc = window?.rootViewController?.children.first?.children.first as? UINavigationController {
                nc.pushViewController(detailedRecipe, animated: true)
            } else {
                
                window?.rootViewController?.present(detailedRecipe, animated: true, completion: nil)
            }
            
            

        } catch {
            print("Unable to Decode Recipe (\(error))")
            showNoRecipeAlert(forURL: url)
        }

        
    }
    
    func showNoRecipeAlert(forURL url: URL) {
        let message = "Sorry, we can't find the recipe named \'\(url.host?.removingPercentEncoding ?? "")\'"
        let alertController = UIAlertController(title: "Recipe Not Found", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil)
        alertController.addAction(okAction)

        window?.rootViewController?.present(alertController, animated: true, completion: nil)

        return
    }
    
}

