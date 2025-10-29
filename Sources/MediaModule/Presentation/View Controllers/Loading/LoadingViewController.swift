//
//  LoadingViewController.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 18/06/25.
//

import UIKit

class LoadingViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var btnCross: UIButton!
    @IBOutlet weak var imageViewPreview: UIImageView!
    @IBOutlet weak var lblRemovingBG: UILabel!
    @IBOutlet weak var viewLoadingBG: UIView!
    @IBOutlet weak var viewBlur: UIView!
    
    var selectedImage: UIImage!
    var editorDelegate: EditorDelegate?
    
    // MARK: - Variables
    var toolType: MediaModuleManager.MediaToolType = .eraser
    var toolData: ToolData?
    
    // MARK: - View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        callBackgroundRemoveApi()
    }
    
    // MARK: - Custom Methods
    func setupView() {
        viewLoadingBG.cornerRadius = 15
        viewLoadingBG.vborderColor = AppColors.desc
        viewLoadingBG.vborderWidth = 1.5
        imageViewPreview.cornerRadius = 16.0
        viewBlur.addBlur(style: .light)
        guard let image = selectedImage else {
            return
        }
        imageViewPreview.image = image
        lblRemovingBG.text = "removing_background".moduleLocalized
    }
    
    func bypassTest() {
        let controller = EditViewController.loadNib()
        controller.editImage = selectedImage
        controller.delegate = editorDelegate
        controller.toolType = toolType
        controller.toolData = toolData
        self.pushController(controller)
    }
    
    func callBackgroundRemoveApi() {
        
        Task {
            let response = await BackgroundTaskManager.shared.startBackgroundNetworkRequest(self.selectedImage)
            print(response)
            if let data = response.data as? [String: Any], response.status == .success {
                let imageData = data["data"] as? String ?? ""
                // imageData is a base64 string, we need to convert it into uiimage
                if let imageData = Data(base64Encoded: imageData), let image = UIImage(data: imageData) {
                    let controller = EditViewController.loadNib()
                    controller.editImage = image
                    controller.delegate = editorDelegate
                    controller.toolType = toolType
                    controller.toolData = toolData
                    self.pushController(controller)
                }
            } else if response.status == .noInternet {
                showAlert("internet_unavailable".moduleLocalized, message: "please_check_your_internet_connection".moduleLocalized) { _ in
                    self.popController()
                }
            } else {
                showAlert("failed".moduleLocalized, message: "unable_to_remove_background_please_try".moduleLocalized, actions: []) { _ in
                    self.popController()
                }
            }
        }
    }
    
    // MARK: - Actions
    @IBAction func btnCrossPressed(_ sender: UIButton) {
        self.popController()
    }
    
}


