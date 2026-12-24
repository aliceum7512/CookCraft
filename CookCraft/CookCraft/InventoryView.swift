import SwiftUI

struct Ingredient: Identifiable {
    let id = UUID()
    let name: String
    let quantity: Int
}

struct InventoryView: View {
    let username: String
    @State private var ingredients: [Ingredient] = []
    @State private var isLoading: Bool = true
    @State private var errorMessage: String?
    @State private var showUploadView: Bool = false

    var body: some View {
        NavigationView {
            VStack {
                Text("All Inventory")
                    .font(.custom("Comfortaa", size: 30))
                    .foregroundColor(.black)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .cornerRadius(20)
                    .padding(.horizontal)
                
                if isLoading {
                    ProgressView("Loading ingredients...")
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(ingredients) { ingredient in
                                HStack {
                                    Text(ingredient.name.capitalized)
                                        .font(.custom("Comfortaa", size: 16))
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                    
                                    Text("Qty: \(ingredient.quantity)")
                                        .font(.custom("Comfortaa", size: 14))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(UIColor.systemGray5))
                                .cornerRadius(10)
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                
                Spacer()
                
                HStack {
                    NavigationLink(destination: RecipesView(username: username)) {
                        Text("Recipes")
                            .font(.custom("Comfortaa", size: 14))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color(UIColor(red: 0.58, green: 0.74, blue: 0.60, alpha: 1.0)))
                            .cornerRadius(20)
                    }
                    .padding(.leading, 20)
                    
                    Spacer()
                    
                    Button(action: {
                        showUploadView = true // Trigger the sheet to show
                    }) {
                        Image(systemName: "plus")
                            .resizable()
                            .frame(width: 20, height: 20)
                            .foregroundColor(.white)
                            .padding(20)
                            .background(Color.gray.opacity(0.2))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    }
                    .padding(.trailing, 20)
                    .sheet(isPresented: $showUploadView) {
                        UploadView(username: username)
                    }
                }
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white)
            .onAppear(perform: fetchIngredients) // Fetch ingredients on view load
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        fetchIngredients()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }
    
    private func fetchIngredients() {
        guard let url = URL(string: "\(APIConstants.apiBaseURL)/get-ingredients?username=\(username)") else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }
        
        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    errorMessage = "Failed to load: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data else {
                    errorMessage = "No data received"
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let ingredientsList = json["ingredients"] as? [[String: Any]] {
                        self.ingredients = ingredientsList.compactMap { dict in
                            if let name = dict["ingredient"] as? String,
                               let quantity = dict["quantity"] as? Int {
                                return Ingredient(name: name, quantity: quantity)
                            }
                            return nil
                        }
                    } else {
                        errorMessage = "Invalid data format"
                    }
                } catch {
                    errorMessage = "Failed to decode response: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}

#Preview {
    InventoryView(username: "person1")
}
