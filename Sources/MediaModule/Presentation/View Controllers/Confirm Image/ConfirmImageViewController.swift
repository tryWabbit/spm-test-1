//
//  ConfirmImageViewController.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 17/06/25.
//

import UIKit

class ConfirmImageViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var lblHeading: UILabel!
    @IBOutlet weak var labelConfirmImage: UILabel!
    @IBOutlet weak var btnNext: UIButton!
    
    @IBOutlet weak var imageViewPreview: UIImageView!
    
    // MARK: - Variables
    var editImage: UIImage?
    var toolType: MediaModuleManager.MediaToolType = .eraser
    var toolData: ToolData?
    
    // MARK: - View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        // Do any additional setup after loading the view.
    }
    
    // MARK: - Custom Methods
    func setupView() {
        guard let image = editImage else {
            return
        }
        imageViewPreview.image = image
        labelConfirmImage.text = "confirm_image".moduleLocalized
        btnNext.setTitle("next".moduleLocalized, for: .normal)
    }
    
    // MARK: - Actions
    @IBAction func btnBackPressed(_ sender: UIButton) {
        self.popController()
    }
    
    @IBAction func btnNextPressed(_ sender: UIButton) {
        let controller = LoadingViewController.loadNib()
        controller.selectedImage = self.editImage
        controller.toolType = toolType
        controller.toolData = toolData
        self.pushController(controller)
    }
}
