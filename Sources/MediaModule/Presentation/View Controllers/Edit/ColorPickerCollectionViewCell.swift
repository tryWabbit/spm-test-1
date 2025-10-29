//
//  ColorPickerCollectionViewCell.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 18/06/25.
//

import UIKit

class ColorPickerCollectionViewCell: UICollectionViewCell {
    
    // MARK: - Outlets
    @IBOutlet weak var viewMain: UIView!
    
    @IBOutlet weak var viewColor: UIView!
    
    @IBOutlet weak var imageViewTransparent: UIImageView!
    
    @IBOutlet weak var imageViewColorSelection: UIImageView!
    
    // MARK: - Variables
    
    
    // MARK: - View Methods
    
    public static func nib() -> UINib {
        return UINib(nibName: "ColorPickerCollectionViewCell", bundle: .module)
    }

    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setupView()
    }
    
    // MARK: - Custom Methods
    func setupView() {
        viewMain.makeCircle = true
        imageViewTransparent.isHidden = false
        imageViewColorSelection.isHidden = false
    }
    
    func setupColorPicker() {
        viewColor.backgroundColor = .clear
        imageViewTransparent.isHidden = true
        imageViewColorSelection.isHidden = false
    }
    
    // MARK: - Actions
    
}
