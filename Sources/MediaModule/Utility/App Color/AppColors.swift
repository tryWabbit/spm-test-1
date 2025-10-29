//
//  AppColors.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 08/07/25.
//

import Foundation
import UIKit
struct AppColors {
    static let borderUndoRedo: UIColor = .moduleColor("bdr_undo_redo")
    static let backgroundEditTool1: UIColor = .moduleColor("bg_edit_tool_1")
    static let backgroundEditTool2: UIColor = .moduleColor("bg_edit_tool_2")
    static let backgroundPrimary: UIColor = .moduleColor("bg_primary")
    static let buttonBackground: UIColor = .moduleColor("btn_bg")
    static let buttonSetting: UIColor = .moduleColor("btn_setting")
    static let buttonTitle: UIColor = .moduleColor("btn_title")
    static let buttonTitle2: UIColor = .moduleColor("btn_title2")
    static let buttonUndoRedoBG: UIColor = .moduleColor("btn_undo_redo_bg")
    static let desc: UIColor = .moduleColor("desc")
    static let dummyBG: UIColor = .moduleColor("dummy_bg")
    static let iconSetting: UIColor = .moduleColor("ic_settings")
    static let settingSecondaryBG: UIColor = .moduleColor("setting_secondary_bg")
    static let sliderPrimary: UIColor = .moduleColor("slider_pri")
    static let sliderSecondary: UIColor = .moduleColor("slider_sec")
    static let title: UIColor = .moduleColor("title")
    static let title2: UIColor = .moduleColor("title2")
    static let undoRedoActive: UIColor = .moduleColor("undo_redo_act")
    static let undoRedoDeactive: UIColor = .moduleColor("undo_redo_deact")
    static let clear: UIColor = .clear
    static let white: UIColor = .white
    static let black: UIColor = .black
    
    
//    static let borderUndoRedo: UIColor = .black
//    static let backgroundEditTool1: UIColor = .white
//    static let backgroundEditTool2: UIColor = .black
//    static let backgroundPrimary: UIColor = .white
//    static let buttonBackground: UIColor = .black
//    static let buttonSetting: UIColor = .white
//    static let buttonTitle: UIColor = .black
//    static let buttonTitle2: UIColor = .white
//    static let buttonUndoRedoBG: UIColor = .black
//    static let desc: UIColor = .white
//    static let dummyBG: UIColor = .black
//    static let sliderPrimary: UIColor = .white
//    static let sliderSecondary: UIColor = .black
//    static let title: UIColor = .white
//    static let title2: UIColor = .black
//    static let undoRedoActive: UIColor = .white
//    static let undoRedoDeactive: UIColor = .black
//    static let clear: UIColor = .clear
//    static let white: UIColor = .white
//    static let black: UIColor = .black
}

extension UIColor {
    static func moduleColor(_ name: String) -> UIColor {
        return UIColor(named: name, in: .module, compatibleWith: nil)!
    }
}
