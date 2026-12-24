//
//  RecommendView.swift
//  CookCraft
//
//  Created by Lily Pham on 12/18/24.
//
import SwiftUI

struct RecommendResponse: Codable {
    let recommendedRecipes: [RecommendedRecipe]

    enum CodingKeys: String, CodingKey {
        case recommendedRecipes = "recommended_recipes"
    }
}

struct RecommendedRecipe: Identifiable, Codable {
    let id: UUID = UUID()
    let name: String
    let description: String
    let ingredients: [String]
    let image: String
    let url: String

    enum CodingKeys: String, CodingKey {
        case name
        case description
        case ingredients
        case image
        case url
    }
}

struct RecommendView: View {
    let username: String
    @State private var recommendedRecipes: [RecommendedRecipe] = []
    @State private var isLoading: Bool = true
    @State private var fetchError: String? = nil
    @State private var likedRecipes: Set<UUID> = []
    

    


    var body: some View {
        VStack {
            Text("Recommended Recipes")
                .font(.custom("Comfortaa", size: 30))
                .foregroundColor(.black)
                .padding(.vertical, 10)

            if isLoading {
                ProgressView("Loading recommendations...")
                    .scaleEffect(1.5)
                    .padding()
            } else if let error = fetchError {
                Text("Error: \(error)")
                    .foregroundColor(.red)
                    .padding()
            } else if recommendedRecipes.isEmpty {
                Text("No recommendations available.")
                    .foregroundColor(.gray)
                    .padding()
            } else {
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(recommendedRecipes) { recipe in
                            VStack {
                                RecipeCardView2(recipe: recipe) // Ensure `RecipeCardView` accepts `RecommendedRecipe`
                                
                                Button(action: {
                                    toggleLike(recipe: recipe)
                                }) {
                                    HStack {
                                        Image(systemName: likedRecipes.contains(recipe.id) ? "heart.fill" : "heart")
                                            .foregroundColor(likedRecipes.contains(recipe.id) ? .red : .gray)
                                        Text(likedRecipes.contains(recipe.id) ? "Liked" : "Like")
                                            .foregroundColor(.blue)
                                    }
                                    .padding(.top, 5)
                                }
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            fetchRecommendedRecipes()
        }
    }

    func fetchRecommendedRecipes() {
        guard let url = URL(string: "\(APIConstants.apiBaseURL)/recommend?username=\(username)") else {
            fetchError = "Invalid URL"
            isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    fetchError = "Failed to fetch recommendations: \(error.localizedDescription)"
                    isLoading = false
                    return
                }

                guard let data = data else {
                    fetchError = "No data received"
                    isLoading = false
                    return
                }

                do {
                    let decodedResponse = try JSONDecoder().decode(RecommendResponse.self, from: data)
                    self.recommendedRecipes = decodedResponse.recommendedRecipes
                } catch {
                    print("Raw data: \(String(data: data, encoding: .utf8) ?? "Invalid UTF-8")")
                    fetchError = "Failed to decode response: \(error.localizedDescription)"
                }
                isLoading = false
            }
        }.resume()
    }

    func toggleLike(recipe: RecommendedRecipe) {
        if likedRecipes.contains(recipe.id) {
            likedRecipes.remove(recipe.id)
        } else {
            likedRecipes.insert(recipe.id)
        }
    }
}

struct RecipeCardView2: View {
    let recipe: RecommendedRecipe // Change from `Recipe` to `RecommendedRecipe`

    var body: some View {
        VStack(alignment: .leading) {
            AsyncImage(url: URL(string: recipe.image)) { image in
                image.resizable()
            } placeholder: {
                ProgressView()
            }
            .frame(height: 200)
            .cornerRadius(10)

            Text(recipe.name)
                .font(.headline)
                .padding(.top, 5)

            Text(recipe.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)

            Link("View Recipe", destination: URL(string: recipe.url)!)
                .font(.subheadline)
                .foregroundColor(.blue)
                .padding(.top, 5)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(radius: 5)
    }
}
