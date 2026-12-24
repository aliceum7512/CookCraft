////
////  RecipeDetailView.swift
////  CookCraft
////
////  Created by Lily Pham on 11/22/24.
////
//
//import UIKit
//
//class RecipeDetailViewController: UIViewController {
//    var recipe: Recipe?
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        view.backgroundColor = .white
//        setupUI()
//    }
//    
//    private func setupUI() {
//        guard let recipe = recipe else { return }
//        
//        let titleLabel = UILabel()
//        titleLabel.text = recipe.name
//        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
//        titleLabel.textAlignment = .center
//        
//        let imageView = UIImageView(image: recipe.picture)
//        imageView.contentMode = .scaleAspectFill
//        imageView.clipsToBounds = true
//        
//        let ingredientsLabel = UILabel()
//        ingredientsLabel.text = "Ingredients:\n" + recipe.ingredients.joined(separator: "\n")
//        ingredientsLabel.numberOfLines = 0
//        ingredientsLabel.font = UIFont.systemFont(ofSize: 16)
//        
//        let descriptionLabel = UILabel()
//        descriptionLabel.text = "Description:\n" + recipe.description
//        descriptionLabel.numberOfLines = 0
//        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
//        
//        let linkButton = UIButton(type: .system)
//        linkButton.setTitle("View Full Recipe", for: .normal)
//        linkButton.addTarget(self, action: #selector(openRecipeLink), for: .touchUpInside)
//        
//        let stackView = UIStackView(arrangedSubviews: [titleLabel, imageView, ingredientsLabel, descriptionLabel, linkButton])
//        stackView.axis = .vertical
//        stackView.spacing = 16
//        stackView.alignment = .center
//        stackView.translatesAutoresizingMaskIntoConstraints = false
//        
//        view.addSubview(stackView)
//        
//        NSLayoutConstraint.activate([
//            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
//            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
//            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
//            imageView.heightAnchor.constraint(equalToConstant: 200),
//            imageView.widthAnchor.constraint(equalToConstant: 200)
//        ])
//    }
//    
//    @objc private func openRecipeLink() {
//        guard let url = recipe?.link else { return }
//        UIApplication.shared.open(url, options: [:], completionHandler: nil)
//    }
//}
//
//#if DEBUG
//import SwiftUI
//
//struct RecipeDetailView_Preview: PreviewProvider {
//    static var previews: some View {
//        ViewControllerPreview {
//            let recipe = Recipe(
//                name: "Delicious Cake",
//                picture: UIImage(systemName: "photo")!,
//                ingredients: ["2 cups of flour", "1 cup of sugar", "1 tsp vanilla extract", "1/2 cup of butter"],
//                description: "A simple and tasty cake recipe that's perfect for any occasion!",
//                link: URL(string: "https://example.com/full-recipe")!
//            )
//            
//            let viewController = RecipeDetailViewController()
//            viewController.recipe = recipe
//            return viewController
//        }
//    }
//}
//
//struct ViewControllerPreview<ViewController: UIViewController>: UIViewControllerRepresentable {
//    let viewController: ViewController
//
//    init(_ builder: @escaping () -> ViewController) {
//        viewController = builder()
//    }
//
//    func makeUIViewController(context: Context) -> ViewController {
//        viewController
//    }
//
//    func updateUIViewController(_ uiViewController: ViewController, context: Context) { }
//}
//#endif
