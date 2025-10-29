//
//  MediaModuleManager.swift
//  BG App Module
//
//  Created by Kuldeep Tanwar on 04/09/25.
//

import Foundation
import PhotosUI

public protocol MediaModuleDelegate {
    // Delegate method fired when image is processed from any tool
    func imageProcessed(_ image: UIImage)
}

public class MediaModuleManager {
    // Shared instance
    @MainActor public static let shared = MediaModuleManager()
    
    // Module Delegate
    public var delegate: MediaModuleDelegate?
    
    public var navigationController: UINavigationController?
    
    // Tool type to initialise the module
    var tool: MediaToolType = .eraser
    
    // Controller from which the module was presented
    var lastController: UIViewController?
    
    // Last processed image
    var lastProcessedImage: UIImage?
    
    // Used to define module tools
    public enum MediaToolType {
        // Eraser is used for Background remover tool
        case eraser
        // Object Remover is used for Objecr Remover tool
        case objectRemover
    }
    
    // Show Image Picker on controller then presents the required tool
    public func ShowImagePicker(on viewController: UIViewController, forTool: MediaToolType) {
        //LanguageManager.shared.defaultLanguage = .deviceLanguage // you can use .deviceLanguage to keep the device default language.
        self.tool = forTool
        self.lastController = viewController
        openImagePicker()
    }
    
    public func removeReferences() {
        // Remove the reference of last view controller
        lastController = nil
        
        // Remove the reference of delegate
        delegate = nil
    }
    
    // This will open tool selection screen after image is processed from another tool
    public func openToolSelectionWith(image: UIImage, on: UIViewController) {
        let controller = ToolSelectionViewController.loadNib()
        controller.processedImage = image
        controller.modalPresentationStyle = .fullScreen
        on.present(controller, animated: true)
    }
    
    // Open image picker to pick image
    public func openImagePicker() {
        guard let viewController = lastController else { return }
        var phPickerConfig = PHPickerConfiguration(photoLibrary: .shared())
        phPickerConfig.selectionLimit = 1
        phPickerConfig.filter = PHPickerFilter.any(of: [.images])
        let phPickerVC = PHPickerViewController(configuration: phPickerConfig)
        phPickerVC.delegate = self
        viewController.present(phPickerVC, animated: true)
    }
    
    
    
    // Open the Editor after image is selected for processing
    public  func editImage(image: UIImage) {
        
        // Initialise navigation controller
        let navigationController = UINavigationController()
        navigationController.modalPresentationStyle = .fullScreen
        navigationController.navigationBar.isHidden = true
        self.navigationController = navigationController
        
        if tool == .eraser {
            let controller = ConfirmImageViewController.loadNib()
            controller.toolType = tool
            controller.editImage = image
            navigationController.viewControllers = [controller]
            lastController?.present(navigationController, animated: true)
        } else if tool == .objectRemover {
            let controller = EditViewController.loadNib()
            controller.toolType = tool
            controller.editImage = image
            navigationController.viewControllers = [controller]
            lastController?.present(navigationController, animated: true)
        }
    }
    
    // This method will directly open the editor with image and required tool
    public func openEditorFor(image: UIImage, tool: MediaToolType, on: UIViewController, delegate: EditorDelegate? = nil) {
        // Initialise navigation controller
        let navigationController = UINavigationController()
        navigationController.modalPresentationStyle = .fullScreen
        navigationController.navigationBar.isHidden = true
        self.navigationController = navigationController
        
        
        if tool == .eraser {
            let controller = LoadingViewController.loadNib()
            controller.editorDelegate = delegate
            controller.selectedImage = image
            controller.toolType = tool
            navigationController.viewControllers = [controller]
        } else if tool == .objectRemover {
            // In case of Object Removal screen it doesn't need to show loading
            let controller = EditViewController.loadNib()
            controller.editImage = image
            controller.delegate = delegate
            controller.toolType = tool
            navigationController.viewControllers = [controller]
        }
        
        // Update the last controller
        lastController = on
        lastController?.present(navigationController, animated: true)
    }
 
}


// PHPickerView Delegate to pick images from Camera Roll
extension MediaModuleManager: PHPickerViewControllerDelegate {
    public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        
        defer { picker.dismiss(animated: true) }
        
        if let itemProvider = results.first?.itemProvider, itemProvider.canLoadObject(ofClass: UIImage.self) {
            itemProvider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
                guard let self = self else { return }
                if let image = image as? UIImage {
                    DispatchQueue.main.async {
                        self.editImage(image: image)
                    }
                }
            }
        }
    }
}
