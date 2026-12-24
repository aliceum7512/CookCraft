import requests
import google.generativeai as genai
import json
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import mean_squared_error
from recommend import extract_flavors, build_preference_profile, rank_recipes_by_preferences, rank_rerank_by_query, rank_recipes

genai.configure(api_key="AIzaSyBSaU27slxxFDckocjBLh70O4nXfGEf1Zc")

app_id = '12787e08'
app_key = '4625e1860fc43c62e3ff34f11e64222f'
base_url = 'https://api.edamam.com/search'

print("Enter the ingredients you have, separated by commas (e.g., chicken, pasta, butter):")
user_input = input("Ingredients: ")
ingredients = [ingredient.strip() for ingredient in user_input.split(",")]
query = " ".join(ingredients)

params = {
    'q': query,
    'app_id': app_id,
    'app_key': app_key,
    'from': 0,
    'to': 5
}

response = requests.get(base_url, params=params)

if response.status_code == 200:
    data = response.json()
    recipes = []
    formatted_recipes = []
    seen_names = set()

    print("\nAvailable Recipes:")
    recipe_counter = 1
    for recipe_data in data['hits']:
        recipe = recipe_data['recipe']
        recipe_name = recipe['label']
        calories = recipe['calories']

        if "recipe" in recipe_name.lower() or recipe_name in seen_names:
            continue

        seen_names.add(recipe_name)

        recipes.append({
            "name": recipe_name,
            "ingredients": recipe['ingredientLines'],
            "calories": round(calories, 2),
            "url": recipe['url'],
            "image": recipe['image']
        })

        print(f"{recipe_counter}. {recipe_name}")
        recipe_counter += 1

    for recipe in recipes:
        # Fetch recipe description from generative AI model
        model = genai.GenerativeModel(
            model_name="gemini-1.0-pro",
            generation_config={
                "temperature": 0.9,
                "top_p": 1,
                "top_k": 1,
                "max_output_tokens": 2048,
            }
        )

        convo = model.start_chat(history=[])
        convo.send_message(f"3 sentence description as to what {recipe['name']} is?")
        description = convo.last.text.strip()

        formatted_recipes.append({
            "name": recipe["name"],
            "description": description
        })

        print("\nRecipe Name:")
        print(recipe["name"])

        print("\nIngredients:")
        for ingredient in recipe["ingredients"]:
            print(" -", ingredient)

        print("\nRecipe Description:")
        print(description)

        print("\nRecipe Link:")
        print(recipe["url"])

        print("\nRecipe Image:")
        print(recipe["image"])

        print("=" * 40)

    with open("recipes.json", "w") as file:
        json.dump(formatted_recipes, file, indent=4)

    print("\nHere are the recipes from today:")
    for idx, recipe in enumerate(formatted_recipes, start=1):
        print(f"{idx}. {recipe['name']}")

    print("\nWhich of these recipes did you like? Enter numbers separated by commas (e.g., 1, 3):")
    liked_indices = list(map(int, input("Liked recipe numbers: ").split(",")))

    try:
        with open("liked_recipes.json", "r") as file:
            liked_recipes = json.load(file)
    except FileNotFoundError:
        liked_recipes = []

    for idx in liked_indices:
        print(f"Rate the recipe '{formatted_recipes[idx - 1]['name']}' from 1 to 5:")
        rating = int(input("Rating: "))

        liked_recipes.append({
            "name": formatted_recipes[idx - 1]["name"],
            "description": formatted_recipes[idx - 1]["description"],
            "rating": rating
        })

    with open("liked_recipes.json", "w") as file:
        json.dump(liked_recipes, file, indent=4)

    print("\nYour liked recipes have been updated.")

    print("\nEnter a search query for the type of recipes you'd like to see next (e.g., vegan, spicy, dessert):")
    search_query = input("Search Query: ")

    flavor_terms = extract_flavors(liked_recipes + formatted_recipes)
    user_profile = build_preference_profile(liked_recipes, flavor_terms)
    search_rank = rank_recipes(search_query, formatted_recipes)
    preference_recipes = rank_recipes_by_preferences(user_profile, formatted_recipes, flavor_terms)
    ranked_recipes_combined = rank_rerank_by_query(search_query, liked_recipes, formatted_recipes)

    # Predictive Ranking Model
    data = pd.DataFrame(liked_recipes)
    data['rating'] = data['rating'].astype(float)

    label_encoder = LabelEncoder()
    data['recipe_id'] = label_encoder.fit_transform(data['name'])

    X = data[['recipe_id']]
    y = data['rating']

    model = LinearRegression()
    model.fit(X, y)

    data['predicted_rating'] = model.predict(X)
    ranked_by_prediction = data.sort_values(by='predicted_rating', ascending=False)

    print("\nRanked Recipes Based on Predicted Ratings:")
    for idx, row in ranked_by_prediction.iterrows():
        print(f"{idx + 1}. {row['name']} - Predicted Rating: {row['predicted_rating']:.2f}")

    ranked_by_prediction = ranked_by_prediction[['name', 'description', 'predicted_rating']]
    ranked_by_prediction.to_json("ranked_recipes.json", orient="records", indent=4)

    print("\nRanked Recipes Based on Preference Function:")
    preference_recipes_sorted = sorted(preference_recipes, key=lambda x: x[1], reverse=True)
    for i, item in enumerate(preference_recipes_sorted, start=1):
        print(f"{i}. {item[0]['name']} - Score: {item[1]:.2f}")

    print("\nRanked Recipes Based on Search Query + Preference Function:")
    query_rerank_sorted = sorted(ranked_recipes_combined, key=lambda x: x['score'], reverse=True)
    for i, item in enumerate(query_rerank_sorted, start=1):
        print(f"{i}. {item['recipe']['name']} - Score: {item['score']:.2f}")

    print("\nRanked Recipes Based on Search Query Function:")
    search_rank_sorted = sorted(search_rank, key=lambda x: x['score'], reverse=True)
    for i, item in enumerate(search_rank_sorted, start=1):
        print(f"{i}. {item['recipe']['name']} - Score: {item['score']:.2f}")

else:
    print(f"Failed to fetch recipes. HTTP Status Code: {response.status_code}")
