//
//  EditViewController.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 18/06/25.
//

import UIKit
import Photos

public protocol EditorDelegate {
    func processedPicture(picture:UIImage?)
}

class EditViewController: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var lblHeadin: UILabel!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var imageViewEditImage: UIImageView!
    @IBOutlet weak var btnUndo: UIButton!
    @IBOutlet weak var btnRedo: UIButton!
    @IBOutlet weak var collectionViewColorPicker: UICollectionView!
    @IBOutlet weak var lblSize: UILabel!
    @IBOutlet weak var sliderBrushSize: UISlider!
    @IBOutlet weak var viewBrushSizeCircle: UIView!
    @IBOutlet weak var constraintBrushSize: NSLayoutConstraint!
    @IBOutlet weak var viewEditorView: UIView!
    @IBOutlet weak var viewObjSelection: UIView!
    @IBOutlet weak var btnRemove: UIButton!
    @IBOutlet weak var lblHeading: UILabel!
    @IBOutlet weak var labelBrushSize: UILabel!
    @IBOutlet weak var btnDone: UIButton!
    
    // MARK: - Variables
    var colorPickerData: [UIColor] = [.clear, .white, .black, .systemFill]
    var selectedColor: Int? = 0
    var editImage: UIImage?
    var pixelEdit: PixelEditView!
    var isEraser: Bool = true
    var inpenting = LaMaImageInpenting.init()
    var toolType: MediaModuleManager.MediaToolType = .eraser
    var toolData: ToolData?
    var undoImage: [UIImage] = []
    var redoImage: [UIImage] = []
    
    enum imageFormat: String {
        case png
        case jpegLow
        case jpegMedium
        case jpegHigh
    }
    
    var delegate: EditorDelegate?
    
    // MARK: - View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        // Do any additional setup after loading the view.
    }
    
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    // MARK: - Custom Methods
    func setupView() {
        if toolType == .eraser {
            toolData = ToolData(heading: "remove_background".moduleLocalized, description: "automatically_remove_backgrounds_from_your_photos".moduleLocalized, image: UIImage(named: "removeBgPoster") )
            isEraser = true
        } else if toolType == .objectRemover {
            isEraser = false
            toolData = ToolData(heading: "remove_object".moduleLocalized, description: "clean_up_your_images_by_removing_unwanted".moduleLocalized, image: UIImage(named: "removeObjPoster"))
        }
        
        labelBrushSize.text = "brush_size".moduleLocalized
        btnRemove.setTitle( "remove".moduleLocalized, for: .normal)
        btnDone.setTitle( "done".moduleLocalized, for: .normal)
        
        if let tool = toolData {
            lblHeading.text = tool.heading
        }
        
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        btnUndo.makeCircle = true
        btnRedo.makeCircle = true
        btnUndo.vborderColor = AppColors.borderUndoRedo
        btnUndo.vborderWidth = 1.0
        btnRedo.vborderColor = AppColors.borderUndoRedo
        btnRedo.vborderWidth = 1.0
        collectionViewColorPicker.dataSource = self
        collectionViewColorPicker.delegate = self
        let nib = UINib(nibName: ColorPickerCollectionViewCell.identifier, bundle: .module)
        collectionViewColorPicker.register(nib, forCellWithReuseIdentifier: ColorPickerCollectionViewCell.identifier)
        viewBrushSizeCircle.makeCircle = true
        viewBrushSizeCircle.vborderColor = AppColors.white
        viewBrushSizeCircle.vborderWidth = 3.0
        imageViewEditImage.contentMode = .scaleAspectFit
        imageViewEditImage.image = editImage
        imageViewEditImage.isHidden = isEraser
        btnRemove.isHidden = isEraser
        collectionViewColorPicker.isHidden = !isEraser
        setupEditor()
    }
    
    func setupEditor() {
        guard var original = editImage?.fixedOrientation() else { return }
        
        // Create a low-res version for editing (max 1024px dimension)
        let working = original.scaledToMaxDimension(1024)
        if !isEraser {
            original = original.scaledToMaxDimension(1024)
        }
        pixelEdit?.removeFromSuperview()
        pixelEdit = nil
        
        let editor = PixelEditView(originalImage: original, workingImage: working, brushSize: CGFloat(sliderBrushSize.value), isEraser: isEraser, undo: btnUndo, redo: btnRedo)
        editor.frame = viewEditorView.frame
        editor.backgroundColor = AppColors.clear
        editor.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        editor.contentMode = .scaleAspectFit
        editor.brushSize = CGFloat(sliderBrushSize.value)
        self.viewEditorView.addSubview(editor)
        self.pixelEdit = editor
        
    }
    
    func showSaveBottomAlert() {
        let alert = UIAlertController(title: "", message: "which_format_would_you_like_to".moduleLocalized, preferredStyle: .actionSheet)
        let actionPNG = UIAlertAction(title: "png".moduleLocalized, style: .default) { _ in
            self.saveImage(format: .png)
            alert.dismiss(animated: true)
        }
        let actionJPEGHigh = UIAlertAction(title: "jpeg_high".moduleLocalized, style: .default) { _ in
            self.saveImage(format: .jpegHigh)
            alert.dismiss(animated: true)
        }
        let actionJPEGMedium = UIAlertAction(title: "jpeg_medium".moduleLocalized, style: .default) { _ in
            self.saveImage(format: .jpegMedium)
            alert.dismiss(animated: true)
        }
        let actionJPEGLow = UIAlertAction(title: "jpeg_low".moduleLocalized, style: .default) { _ in
            self.saveImage(format: .jpegLow)
            alert.dismiss(animated: true)
        }
        let actionCancel = UIAlertAction(title: "cancel".moduleLocalized, style: .cancel)
        
        alert.addAction(actionPNG)
        alert.addAction(actionJPEGHigh)
        alert.addAction(actionJPEGMedium)
        alert.addAction(actionJPEGLow)
        alert.addAction(actionCancel)
        self.present(alert, animated: true)
    }
    
    func setupUndoRedo() {
        if !isEraser {
            if undoImage.isEmpty || undoImage.count == 1 {
                btnUndo.tintColor = AppColors.undoRedoDeactive
                btnUndo.isEnabled = false
            } else {
                btnUndo.tintColor = AppColors.undoRedoActive
                btnUndo.isEnabled = true
            }
            
            if redoImage.isEmpty {
                btnRedo.tintColor = AppColors.undoRedoDeactive
                btnRedo.isEnabled = false
            } else {
                btnRedo.tintColor = AppColors.undoRedoActive
                btnRedo.isEnabled = true
            }
        }
    }
    
    func getFinalImage() -> UIImage? {
        var imageToBeSaved: UIImage?
        if isEraser {
            if let image = pixelEdit.exportErasedImageWithColorBG() {
                imageToBeSaved = image
            }
        } else {
            imageToBeSaved = imageViewEditImage.image
        }
        return imageToBeSaved
    }
    
    func saveImage(format: imageFormat) {
        let imageToBeSaved = getFinalImage()
        
        let imageData: Data?
        switch format {
        case .png:
            imageData = imageToBeSaved?.pngData()
        case .jpegLow:
            imageData = imageToBeSaved?.jpegData(compressionQuality: 0.2)
        case .jpegMedium:
            imageData = imageToBeSaved?.jpegData(compressionQuality: 0.5)
        case .jpegHigh:
            imageData = imageToBeSaved?.jpegData(compressionQuality: 1.0)
        }
        
        
        if let data = imageData, let image = UIImage(data: data) {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            showAlert("success".moduleLocalized, message: "image_saved_successfully".moduleLocalized) { _ in}
        }
    }
    
    
    // MARK: - Actions
    
    @IBAction func donePressed(_ sender: Any) {
        guard let image = getFinalImage() else { return }
        delegate?.processedPicture(picture: image)
        dismissController()
        MediaModuleManager.shared.lastProcessedImage = image
        MediaModuleManager.shared.delegate?.imageProcessed(image)
        
    }
    @IBAction func btnBackPressed(_ sender: UIButton) {
        
        let yes = UIAlertAction(title: "cancel".moduleLocalized, style: .default) { _ in}
        let no = UIAlertAction(title: "go_back".moduleLocalized, style: .destructive) { _ in
            self.dismissController()
        }
        self.showAlert("are_you_sure_you_want_to_go_back".moduleLocalized, message: "you_will_loose_all_progress".moduleLocalized, actions: [no, yes], handler: nil, textFields: [])
    }
    
    @IBAction func sharePressed(_ sender: UIButton) {
        
        showSaveBottomAlert()
    }
    
    
    @IBAction func btnUndoPressed(_ sender: UIButton) {
        if isEraser {
            pixelEdit.undo()
        } else {
            self.pixelEdit.resetSelection()
            if let last = undoImage.popLast() {
                redoImage.append(last)
            }
            
            if let image = undoImage.last {
                imageViewEditImage.image = image
            }
            setupUndoRedo()
        }
        
    }
    
    @IBAction func btnRedoPressed(_ sender: UIButton) {
        if isEraser {
            pixelEdit.redo()
        } else {
            self.pixelEdit.resetSelection()
            if let last = redoImage.popLast() {
                undoImage.append(last)
            }
            
            if let image = undoImage.last {
                imageViewEditImage.image = image
            }
            setupUndoRedo()
        }
    }
    
    @IBAction func sliderBrushSizeChanged(_ sender: UISlider) {
        let value = sender.value
        let valueInt = Int(value)
        constraintBrushSize.constant = CGFloat(valueInt)
        viewBrushSizeCircle.makeCircle = true
        let sizeToShow = String(valueInt - 15)
        sizeToShow == "0" ? ( lblSize.text = String(1)) : ( lblSize.text = String(valueInt - 15))
       
        pixelEdit.brushSize = CGFloat(valueInt)
    }
    
    @IBAction func btnRemovePressed(_ sender: UIButton) {
        self.showLoadingIndicator()

            // Let the runloop finish so UI updates before heavy work starts
            DispatchQueue.main.async {
                guard let maskImage = self.pixelEdit.exportErasedOriginalImage(),
                      let originalImage = self.imageViewEditImage.image?.fixedOrientation() else {
                    self.hideLoadingIndicator()
                    return
                }

                if self.undoImage.isEmpty || self.undoImage.count == 1 {
                    self.undoImage.append(originalImage)
                    self.redoImage.removeAll()
                }

                var backgroundTask: UIBackgroundTaskIdentifier = .invalid
                backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "ImageInpainting") {
                    UIApplication.shared.endBackgroundTask(backgroundTask)
                    backgroundTask = .invalid
                }

                self.inpenting.inpent(image: originalImage, mask: maskImage) { outImage, error in
                    defer {
                        UIApplication.shared.endBackgroundTask(backgroundTask)
                        backgroundTask = .invalid
                    }

                    guard let outputImage = outImage?.pngData(),
                          let outputUIImage = UIImage(data: outputImage) else {
                        DispatchQueue.main.async { self.hideLoadingIndicator() }
                        return
                    }

                    DispatchQueue.main.async {
                        self.undoImage.append(outputUIImage)
                        self.imageViewEditImage.image = outputUIImage
                        self.pixelEdit.resetSelection()
                        self.setupUndoRedo()
                        self.hideLoadingIndicator()
                    }
                }
            }
    }
}


extension EditViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return colorPickerData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ColorPickerCollectionViewCell.identifier,
            for: indexPath
        ) as! ColorPickerCollectionViewCell
        
        if let sIndex = selectedColor {
            if sIndex == indexPath.row && sIndex != colorPickerData.count - 1 {
                cell.vborderColor = AppColors.buttonBackground
                cell.vborderWidth = 2.0
            } else {
                cell.vborderColor = AppColors.buttonBackground
                cell.vborderWidth = 0.0
            }
        }
        
        if colorPickerData.last == colorPickerData[indexPath.row] {
            cell.setupColorPicker()
        } else {
            cell.viewColor.backgroundColor = colorPickerData[indexPath.row]
            cell.imageViewTransparent.isHidden = false
            cell.imageViewColorSelection.isHidden = false
        }
        
        
        cell.makeCircle = true
        return cell
    }
    
    
}

extension EditViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == colorPickerData.count - 1 {
            let colorPickerVC = UIColorPickerViewController()
            colorPickerVC.delegate = self
            //            colorPickerVC.selectedColor =
            present(colorPickerVC, animated: true)
        }
        selectedColor = indexPath.row
        collectionViewColorPicker.reloadData()
        switch indexPath.row {
        case 0:
            pixelEdit.backgroundStyle = .checkerboard(tileSize: 10.0)
            break
        case 1:
            pixelEdit.backgroundStyle = .white
            break
        case 2:
            pixelEdit.backgroundStyle = .black
            break
        default:
            break
        }
        pixelEdit.setNeedsDisplay()
    }
}

extension EditViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let height = collectionViewColorPicker.frame.height
        return CGSize(width: height, height: height)
    }
}


extension EditViewController: UIColorPickerViewControllerDelegate {
    
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        let selectedColor = viewController.selectedColor
        pixelEdit.backgroundStyle = .solid(selectedColor)
        pixelEdit.setNeedsDisplay()
        // TODO :- Implement selected color
    }
}
