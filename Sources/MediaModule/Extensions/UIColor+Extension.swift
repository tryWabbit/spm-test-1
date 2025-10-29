//
//  Colors.swift
//  Wallpaper Shuffle
//
//  Created by Kuldeep Tanwar on 10/08/22.
//

import UIKit

enum Color {
    
    case theme
    case border
    case shadow
    case skyBlue
    
    case themeOrange
    
    case darkBackground
    case lightBackground
    case intermidiateBackground
    
    case darkText
    case lightText
    case intermidiateText
    
    case affirmation
    case negation
    // 1
    case custom(hexString: String, alpha: Double)
    // 2
    func withAlpha(_ alpha: Double) -> UIColor {
        return self.value.withAlphaComponent(CGFloat(alpha))
    }
}

extension UIColor {
  
   /**
   Creates an UIColor from HEX String in "#363636" format
  
   - parameter hexString: HEX String in "#363636" format
   - returns: UIColor from HexString
   */
    convenience init(hexString: String) {
            let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            var int = UInt64()
            Scanner(string: hex).scanHexInt64(&int)
            let val, red, green, blue: UInt64
            switch hex.count {
            case 3: // RGB (12-bit)
                (val, red, green, blue) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
            case 6: // RGB (24-bit)
                (val, red, green, blue) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
            case 8: // ARGB (32-bit)
                (val, red, green, blue) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
            default:
                (val, red, green, blue) = (255, 0, 0, 0)
            }
            self.init(red: CGFloat(red) / 255, green: CGFloat(green) / 255, blue: CGFloat(blue) / 255, alpha: CGFloat(val) / 255)
    }
  
  /**
   Creates an UIColor Object based on provided RGB value in integer
   - parameter red:   Red Value in integer (0-255)
   - parameter green: Green Value in integer (0-255)
   - parameter blue:  Blue Value in integer (0-255)
   - returns: UIColor with specified RGB values
   */
    convenience init(red: Int, green: Int, blue: Int) {
      assert(red >= 0 && red <= 255, "Invalid red component")
      assert(green >= 0 && green <= 255, "Invalid green component")
      assert(blue >= 0 && blue <= 255, "Invalid blue component")
      self.init(red: CGFloat(red) / 255.0, green: CGFloat(green) / 255.0, blue: CGFloat(blue) / 255.0, alpha: 1.0)
    }
}

extension Color {
    var value: UIColor {
        var instanceColor = UIColor.clear
        
        switch self {
        case .border:
            instanceColor = UIColor(hexString: "#333333")
        case .theme:
            instanceColor = UIColor(hexString: "#10161E")
        case .shadow:
            instanceColor = UIColor(hexString: "#cccccc")
        case .themeOrange:
            instanceColor = UIColor(hexString: "#F9973A")
        case .darkBackground:
            instanceColor = UIColor(hexString: "#999966")
        case .lightBackground:
            instanceColor = UIColor(hexString: "#cccc66")
        case .intermidiateBackground:
            instanceColor = UIColor(hexString: "#cccc99")
        case .darkText:
            instanceColor = UIColor(hexString: "#333333")
        case .intermidiateText:
            instanceColor = UIColor(hexString: "#999999")
        case .lightText:
            instanceColor = UIColor(hexString: "#cccccc")
        case .affirmation:
            instanceColor = UIColor(hexString: "#00ff66")
        case .negation:
            instanceColor = UIColor(hexString: "#ff3300")
        case .custom(let hexValue, let opacity):
            instanceColor = UIColor(hexString: hexValue).withAlphaComponent(CGFloat(opacity))
        case .skyBlue:
            instanceColor = UIColor(hexString: "#1DA1F2")
        }
        return instanceColor
    }
}
