//
//  ContentView.swift
//  CookCraft
//
//  Created by Lily Pham on 10/19/24.
//

import SwiftUI

struct ContentView: View {
    @State private var username: String = ""
    @State private var isLoading: Bool = false
    @State private var apiMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var navigateToInventory: Bool = false
    @State private var isNewUser: Bool = false

    private let apiBaseURL = "http://127.0.0.1:5000"

    var body: some View {
        NavigationView {
            VStack {
                Spacer()

                Text("CookCraft")
                    .font(.custom("Comfortaa", size: 48))
                    .fontWeight(.regular)
                    .kerning(-0.33)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.bottom, 80)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Enter Username")
                        .font(.headline)
                        .foregroundColor(.white)

                    TextField("Username", text: $username)
                        .padding()
                        .background(Color(UIColor(red: 0.58, green: 0.74, blue: 0.60, alpha: 1.0)))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white, lineWidth: 1)
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)

                Spacer()

                HStack {
                    Button(action: {
                        authenticateUser()
                    }) {
                        if isLoading {
                            ProgressView()
                                .frame(minWidth: 100, maxWidth: 200)
                                .padding()
                                .background(Color(UIColor(red: 0.58, green: 0.74, blue: 0.60, alpha: 1.0)))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        } else {
                            Text("Get Started")
                                .frame(minWidth: 100, maxWidth: 200)
                                .padding()
                                .foregroundColor(.white)
                                .background(Color(UIColor(red: 0.58, green: 0.74, blue: 0.60, alpha: 1.0)))
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.white, lineWidth: 2)
                                )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 80)

                if !apiMessage.isEmpty {
                    Text(apiMessage)
                        .foregroundColor(.white)
                        .offset(x: 0, y: -20)
                }

                NavigationLink(
                    destination: InventoryView(username: username),
                    isActive: $navigateToInventory, // Observe navigateToInventory state
                    label: { EmptyView() }
                )
            }
            .frame(maxWidth: .infinity)
            .background(Color(UIColor(red: 0.56, green: 0.74, blue: 0.56, alpha: 1.0)))
            .edgesIgnoringSafeArea(.all)
            .navigationBarHidden(true)
            .alert(isPresented: $showAlert) {
                if isNewUser {
                    return Alert(
                        title: Text("Welcome!"),
                        message: Text("New user created. Welcome, \(username)!"),
                        dismissButton: .default(Text("OK")) {
                            navigateToInventory = true // Trigger navigation
                        }
                    )
                } else {
                    return Alert(
                        title: Text("Welcome Back!"),
                        message: Text("User found. Welcome back, \(username)!"),
                        dismissButton: .default(Text("OK")) {
                            navigateToInventory = true // Trigger navigation
                        }
                    )
                }
            }
        }
    }

    func authenticateUser() {
        guard !username.isEmpty else {
            apiMessage = "Please enter a username"
            return
        }
        

        isLoading = true
        apiMessage = ""

        let url = URL(string: "\(apiBaseURL)/signin")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload = ["username": username]
        let jsonData = try? JSONSerialization.data(withJSONObject: payload, options: [])
        request.httpBody = jsonData

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
            }

            guard let data = data, error == nil else {
                DispatchQueue.main.async {
                    apiMessage = "Failed to connect to the server."
                }
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                DispatchQueue.main.async {
                    if !(200...299).contains(httpResponse.statusCode) {
                        apiMessage = "Error: \(httpResponse.statusCode)"
                        return
                    }
                }
            }

            do {
                let responseJSON = try JSONSerialization.jsonObject(with: data, options: [])
                if let responseDict = responseJSON as? [String: Any] {
                    DispatchQueue.main.async {
                        if let message = responseDict["message"] as? String {
                            isNewUser = (message == "New user created")
                            showAlert = true // Show the appropriate alert
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    apiMessage = "Invalid response from server."
                }
            }
        }.resume()
    }
}

#Preview {
    ContentView()
}
