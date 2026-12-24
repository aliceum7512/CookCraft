from flask import Flask, request, jsonify
import json
import os
# import pyheif
import torch
import google.generativeai as genai
import requests


#Flask App
app = Flask(__name__)

with open('data.json', 'r') as f:
    users_data = json.load(f)

#YOLOV5
weights_path = './cv/runs/train/exp11/weights/best.pt'  # Path to your custom model weights
model = torch.hub.load('ultralytics/yolov5', 'custom', path=weights_path)
UPLOAD_FOLDER = 'uploads'
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

#GenAI Stuff
genai.configure(api_key="AIzaSyBSaU27slxxFDckocjBLh70O4nXfGEf1Zc")

app_id = '12787e08'
app_key = '4625e1860fc43c62e3ff34f11e64222f'
base_url = 'https://api.edamam.com/search'

@app.route('/signin', methods=['POST'])
def signin():
    data = request.json
    username = request.args.get('username') or request.json.get('username') if request.json else None

    if not username:
        return jsonify({"error": "Username is required"}), 400

    user = next((user for user in users_data if user['username'] == username), None)

    if user:
        return jsonify({"message": "User found", "user_data": user}), 200
    else:
        new_user = {
            "username": username,
            "ingredients": [],
            "recipies": [],
            "preferences": []
        }
        users_data.append(new_user)

        with open('data.json', 'w') as f:
            json.dump(users_data, f, indent=4)

        return jsonify({"message": "New user created", "user_data": new_user}), 201

@app.route('/get-ingredients', methods=['GET'])
def get_ingredients():
    username = request.args.get('username')

    if not username:
        return jsonify({"error": "Username is required"}), 401

    user = next((user for user in users_data if user['username'] == username), None)

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify({"ingredients": user.get('ingredients', [])}), 200

@app.route('/get-recipes', methods=['GET'])
def get_recipes():
    username = request.args.get('username')

    if not username:
        return jsonify({"error": "Username is required"}), 401

    user = next((user for user in users_data if user['username'] == username), None)

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify({"recipes": user.get('recipies', [])}), 200

@app.route('/upload', methods=['POST'])
def upload_file():
    username = request.args.get('username')
    if not username:
        return jsonify({"error": "Username is required"}), 400

    user = next((user for user in users_data if user['username'] == username), None)
    if not user:
        return jsonify({"error": "User not found"}), 404

    if 'file' not in request.files:
        return jsonify({"error": "No file part in the request"}), 400

    file = request.files['file']
    if file.filename == '':
        return jsonify({"error": "No file selected"}), 400

    file_path = os.path.join(UPLOAD_FOLDER, file.filename)
    file.save(file_path)

    results = model(file_path)
    detected_objects = results.pandas().xyxy[0]['name'].tolist() 

    for obj in detected_objects:
        existing_ingredient = next((ing for ing in user['ingredients'] if ing['ingredient'] == obj), None)
        if existing_ingredient:
            existing_ingredient['quantity'] += 1
        else:
            user['ingredients'].append({"ingredient": obj, "quantity": 1})

    with open('data.json', 'w') as f:
        json.dump(users_data, f, indent=4)

    os.remove(file_path)

    return jsonify({
        "message": "Image processed successfully",
        "detected_objects": detected_objects,
        "updated_ingredients": user['ingredients']
    }), 200

@app.route('/recommend', methods=['GET'])
def recommend():
    username = request.args.get('username')
    if not username:
        return jsonify({"error": "Username is required"}), 400

    with open('data.json', 'r') as f:
        users_data = json.load(f)

    user = next((u for u in users_data if u['username'] == username), None)
    if not user:
        return jsonify({"error": "User not found"}), 404

    ingredients = [ingredient["ingredient"] for ingredient in user.get('ingredients', [])]
    if not ingredients:
        # print("[Debug] No ingredients found for the user.")
        return jsonify({"error": "User has no ingredients available"}), 400

    # print("[Debug] Ingredients for user:", ingredients)

    query = " ".join(ingredients)
    # print("[Debug] Query being sent to Edamam API:", query)

    params = {
        'q': query,
        'app_id': app_id,
        'app_key': app_key,
        'from': 0,
        'to': 5
    }
    # print("[Debug] Full Query Sent to API:", params)


    response = requests.get(base_url, params=params)
    # print("[Debug] Edamam API Response Status Code:", response.status_code)

    if response.status_code != 200:
        print("[Debug] Edamam API Response:", response.text)
        return jsonify({"error": "Failed to fetch recipes from Edamam API"}), 500

    data = response.json()
    # print("[Debug] Edamam API Response JSON:", json.dumps(data, indent=4))

    raw_recipes = []
    seen_names = set()

    for recipe_data in data.get('hits', []):
        recipe = recipe_data.get('recipe', {})
        recipe_name = recipe.get('label', '')
        calories = recipe.get('calories', 0)

        if not recipe_name or recipe_name in seen_names:
            continue

        seen_names.add(recipe_name)
        raw_recipes.append({
            "name": recipe_name,
            "ingredients": recipe.get('ingredientLines', []),
            "calories": round(calories, 2),
            "url": recipe.get('url', ''),
            "image": recipe.get('image', '')
        })

    # print("[Debug] Raw Recipes:", raw_recipes)

    if not raw_recipes:
        return jsonify({"error": "No recipes found for the given ingredients"}), 200

    formatted_recipes = []
    for recipe in raw_recipes:
        try:
            model_gen = genai.GenerativeModel(
                model_name="gemini-1.0-pro",
                generation_config={
                    "temperature": 0.9,
                    "top_p": 1,
                    "top_k": 1,
                    "max_output_tokens": 2048,
                }
            )
            convo = model_gen.start_chat(history=[])
            convo.send_message(f"3 sentence description as to what {recipe['name']} is?")
            description = convo.last.text.strip()
        except Exception as e:
            print("[Debug] Error generating description for recipe:", recipe['name'], "Error:", e)
            description = "Description not available."

        formatted_recipes.append({
            "name": recipe["name"],
            "description": description,
            "ingredients": recipe["ingredients"],
            "url": recipe["url"],
            "image": recipe["image"]
        })

    # print("[Debug] Formatted Recipes:", formatted_recipes)

    user_recipes = user.get('recipies', [])
    for r in formatted_recipes:
        ingredients_str = ", ".join(r["ingredients"]) if r["ingredients"] else ""
        user_recipes.append({
            "name": r["name"],
            "ingredients": ingredients_str,
            "description": r["description"],
            "link": r["url"],
            "imageLink": r["image"],
            "liked": False
        })

    user['recipies'] = user_recipes

    with open('data.json', 'w') as f:
        json.dump(users_data, f, indent=4)

    return jsonify({"recommended_recipes": formatted_recipes}), 200

@app.route('/like-recipe', methods=['POST'])
def like_recipe():
    username = request.json.get('username')
    recipe_name = request.json.get('recipe_name')

    if not username or not recipe_name:
        return jsonify({"error": "Username and recipe name are required"}), 400

    with open('data.json', 'r') as f:
        users_data = json.load(f)

    user = next((u for u in users_data if u['username'] == username), None)
    if not user:
        return jsonify({"error": "User not found"}), 404

    recipe = next((r for r in user.get('recipies', []) if r['name'] == recipe_name), None)
    if not recipe:
        return jsonify({"error": "Recipe not found for this user"}), 404

    # Set the 'liked' field to True
    recipe['liked'] = True

    with open('data.json', 'w') as f:
        json.dump(users_data, f, indent=4)

    return jsonify({"message": f"Recipe '{recipe_name}' marked as liked", "recipe": recipe}), 200

@app.route('/add-preference', methods=['POST'])
def add_preference():
    # Get request data
    data = request.json
    username = data.get('username')
    preference = data.get('preference')

    # Validate inputs
    if not username or not preference:
        return jsonify({"error": "Both 'username' and 'preference' are required."}), 400

    # Load users data
    with open('data.json', 'r') as f:
        users_data = json.load(f)

    # Find user
    user = next((u for u in users_data if u['username'] == username), None)
    if not user:
        return jsonify({"error": "User not found."}), 404

    # Add preference if not already present
    preferences = user.get('preferences', [])
    if preference in preferences:
        return jsonify({"message": "Preference already exists."}), 200

    preferences.append(preference)
    user['preferences'] = preferences

    # Save updated data
    with open('data.json', 'w') as f:
        json.dump(users_data, f, indent=4)

    return jsonify({"message": "Preference added successfully.", "preferences": preferences}), 201

if __name__ == "__main__":
    app.run(port=5000, debug=True)
