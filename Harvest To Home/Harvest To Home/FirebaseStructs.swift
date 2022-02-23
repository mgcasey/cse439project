//
//  FirebaseStructs.swift
//  Harvest To Home
//
//  Created by Michael Casey on 2/21/22.
//

import Foundation
import UIKit

struct FBSeasonalFood: Decodable {
    let name: String
    let begin: Int
    let end: Int
}
