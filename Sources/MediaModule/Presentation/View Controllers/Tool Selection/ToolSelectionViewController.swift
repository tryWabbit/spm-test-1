//
//  ToolSelectionViewController.swift
//  BG App Module
//
//  Created by Kuldeep Tanwar on 08/09/25.
//

import UIKit

class ToolSelectionViewController: UIViewController {
    @IBOutlet weak var imgViewPreview: UIImageView!
    var processedImage: UIImage!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    
    func setupView() {
        imgViewPreview.image = processedImage
        imgViewPreview.contentMode = .scaleAspectFit
    }

    @IBAction func bgRemovePressed(_ sender: Any) {
        MediaModuleManager.shared.openEditorFor(image: processedImage, tool: .eraser, on: self, delegate: self)
    }
    
    @IBAction func objectRemovePressed(_ sender: Any) {
        MediaModuleManager.shared.openEditorFor(image: processedImage, tool: .objectRemover, on: self, delegate: self)
    }
    
    @IBAction func sharePressed(_ sender: Any) {
        UIImageWriteToSavedPhotosAlbum(processedImage, nil, nil, nil)
        // 1007 - Fix mLocalised()
        //showAlert("Success", message: "image_saved_successfully") { _ in}
    }
    @IBAction func backPressed(_ sender: Any) {
        dismissController()
    }
}

extension ToolSelectionViewController: @MainActor EditorDelegate {
    func processedPicture(picture: UIImage?) {
        processedImage = picture
        imgViewPreview.image = picture
    }
}
