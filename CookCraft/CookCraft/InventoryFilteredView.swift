//
//  InventoryViewWithFiltering.swift
//  CookCraft
//
//  Created by Lily Pham on 11/24/24.
//



import SwiftUI

struct InventoryFilteredView: View {
    let username: String
    @State private var expandedSections: Set<String> = []

    var body: some View {
        NavigationView {
            VStack {
                // Header for All Inventory
                Text("All Inventory")
                    .font(.custom("Comfortaa", size: 30))
                    .foregroundColor(.black)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .cornerRadius(20)
                    .padding(.horizontal)
                
                // Icons for inventory items
                HStack(spacing: 10) {
                    InventoryIcon(systemName: "carrot.fill")
                    InventoryIcon(systemName: "leaf.fill")
                    InventoryIcon(systemName: "birthday.cake.fill")
                    InventoryIcon(systemName: "fish.fill")
                    InventoryIcon(systemName: "refrigerator.fill")
                }
                .padding(.vertical, 30)
                
                // ScrollView for expandable sections
                ScrollView {
                    VStack(spacing: 10) {
                        ExpandableSectionView(sectionTitle: "Meats", isExpanded: expandedSections.contains("Meats"), toggleExpanded: toggleSection)
                        ExpandableSectionView(sectionTitle: "Vegetables", isExpanded: expandedSections.contains("Vegetables"), toggleExpanded: toggleSection)
                        ExpandableSectionView(sectionTitle: "Dairy", isExpanded: expandedSections.contains("Dairy"), toggleExpanded: toggleSection)
                        ExpandableSectionView(sectionTitle: "Pantry Items", isExpanded: expandedSections.contains("Pantry Items"), toggleExpanded: toggleSection)
                        ExpandableSectionView(sectionTitle: "Carbs", isExpanded: expandedSections.contains("Carbs"), toggleExpanded: toggleSection)
                    }
                }
                
                Spacer()
                
                // Bottom navigation and add button
                HStack {
                    Button(action: {
                        // Analytics functionality
                    }) {
                        Text("Recipies")
                            .font(.custom("Comfortaa", size: 14))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color(UIColor(red: 0.58, green: 0.74, blue: 0.60, alpha: 1.0)))
                            .cornerRadius(20)
                    }
                    .padding(.leading, 20)
                    
                    Spacer()
                    
                    NavigationLink(destination: UploadView(username: username)) {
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
                    
                }
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white)
        }
    }

    // Function to toggle the expanded state of a section
    private func toggleSection(_ section: String) {
        if expandedSections.contains(section) {
            expandedSections.remove(section)
        } else {
            expandedSections.insert(section)
        }
    }
}

// Custom Inventory Icon View
struct InventoryIcon: View {
    var systemName: String

    var body: some View {
        Image(systemName: systemName)
            .resizable()
            .frame(width: 35, height: 35)
            .foregroundColor(.white)
            .padding(15)
            .background(Color(UIColor(red: 0.66, green: 0.74, blue: 0.83, alpha: 1.0))) // gray color
            .cornerRadius(15)
            .clipShape(Rectangle())
    }
}

// Expandable section view
struct ExpandableSectionView: View {
    let sectionTitle: String
    let isExpanded: Bool
    let toggleExpanded: (String) -> Void

    var body: some View {
        VStack {
            Button(action: {
                toggleExpanded(sectionTitle)
            }) {
                Text(sectionTitle)
                    .font(.custom("Comfortaa", size: 18))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(UIColor(red: 0.56, green: 0.74, blue: 0.56, alpha: 1.0))) // light green
                    .cornerRadius(20)
            }
            if isExpanded {
                VStack {
                    Text("\(sectionTitle) expanded content goes here.")
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                }
                .transition(.slide)
            }
        }
        .padding(.horizontal, 10)
    }
}

#Preview {
    InventoryFilteredView(username: "TestUser")
}
