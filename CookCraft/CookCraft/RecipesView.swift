//
//  RecipiesView.swift
//  CookCraft
//
//  Created by Lily Pham on 11/23/24.
//

import SwiftUI

struct RecipesView: View {
    let username: String
    @State private var recipes: [Recipe] = []
    @State private var isLoading: Bool = false
    @State private var fetchError: String? = nil

    var body: some View {
        NavigationView {
            VStack {
                Text("All Recipes")
                    .font(.custom("Comfortaa", size: 30))
                    .foregroundColor(.black)
                    .padding(.vertical, 10)

                if fetchError != nil && recipes.isEmpty {
                    Text("Error: \(fetchError!)")
                        .foregroundColor(.red)
                        .padding()
                } else if recipes.isEmpty && !isLoading {
                    Text("No recipes available.")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(recipes) { recipe in
                                NavigationLink(destination: RecipeView(recipe: recipe)) {
                                    RecipeCardView(recipe: recipe)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.top)
                        .refreshable {
                            fetchRecipes()
                        }
                    }
                }

                // Recommend Button
                NavigationLink(destination: RecommendView(username: username)) {
                    Text("Recommend New Recipes")
                        .frame(minWidth: 200, maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding()
                }
            }
            .onAppear {
                fetchRecipes()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        fetchRecipes()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }

    func fetchRecipes() {
        guard let url = URL(string: "http://127.0.0.1:5000/get-recipes?username=\(username)") else {
            DispatchQueue.main.async {
                fetchError = "Invalid URL"
                isLoading = false
            }
            return
        }

        isLoading = true
        fetchError = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                if let error = error {
                    fetchError = "Failed to fetch recipes: \(error.localizedDescription)"
                } else if let data = data {
                    do {
                        // Decode and replace recipes
                        let decodedResponse = try JSONDecoder().decode(RecipeResponse.self, from: data)
                        self.recipes = decodedResponse.recipes // Update recipes array
                    } catch {
                        fetchError = "Failed to decode response: \(error.localizedDescription)"
                    }
                }
            }
        }.resume()
    }
}

// Models
struct RecipeResponse: Codable {
    let recipes: [Recipe]
}

struct Recipe: Identifiable, Codable {
    let id = UUID()
    let name: String
    let description: String
    let ingredients: String
    let imageLink: String
    let link: String
    let liked: Bool // Matches the JSON structure

    enum CodingKeys: String, CodingKey {
        case name
        case description
        case ingredients
        case imageLink
        case link
        case liked
    }
}

struct RecipeCardView: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(recipe.name)
                .font(.headline)
                .foregroundColor(.white)
            Text(recipe.description)
                .font(.subheadline)
                .foregroundColor(.white)
                .lineLimit(2)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(UIColor(red: 0.56, green: 0.74, blue: 0.56, alpha: 1.0)))
        .cornerRadius(10)
        .shadow(radius: 3)
        .padding(.horizontal)
    }
}

struct RecipeView: View {
    let recipe: Recipe

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: URL(string: recipe.imageLink)) { image in
                    image.resizable()
                        .scaledToFit()
                        .frame(height: 250)
                        .cornerRadius(10)
                } placeholder: {
                    ProgressView()
                        .frame(height: 250)
                }

                Text(recipe.name)
                    .font(.largeTitle)
                    .bold()
                    .padding(.horizontal)

                Text(recipe.description)
                    .font(.body)
                    .padding(.horizontal)

                Text("Ingredients:")
                    .font(.headline)
                    .padding(.horizontal)

                Text(recipe.ingredients)
                    .font(.subheadline)
                    .padding(.horizontal)

                Button(action: {
                    if let url = URL(string: recipe.link) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("See Full Recipe")
                        .frame(minWidth: 100, maxWidth: 200)
                        .padding()
                        .foregroundColor(.white)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
            }
        }
    }
}

#Preview {
    RecipesView(username: "person1")
}
