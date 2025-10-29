//
//  ToolData.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 10/07/25.
//

import Foundation
import UIKit

struct ToolData {
    var heading: String = ""
    var description: String = ""
    var image: UIImage?
    
    init(heading: String, description: String, image: UIImage? = nil) {
        self.heading = heading
        self.description = description
        self.image = image
    }
}
