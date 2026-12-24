from flask import Flask, request, jsonify
from database import recommend_recipes, get_recipe_instructions
import db from './firebase';
import { getFirestore, collection, getDocs } from 'firebase/firestore';
import os

#Flask App
app = Flask(__name__)
db = getFirestore(db);




@app.route('/')
def home():
    return "Welcome to the Recipe Recommendation API!"

@app.route('/signin', methods=['POST'])
def signin():
    data = request.json
    username = data.get('username')

    if not username:
        return jsonify({"error": "Username is required"}), 400

    users_ref = db.collection('users')
    user_doc = users_ref.document(username).get()

    if user_doc.exists:
        user_data = user_doc.to_dict()
        return jsonify({"message": "User found", "user_data": user_data}), 200
    else:
        new_user = {
            "inventory": [],
            "preferences": []
        }
        users_ref.document(username).set(new_user) 
        return jsonify({"message": "New user created", "user_data": new_user}), 201


@app.route('/upload', methods=['POST'])
def upload_file():
    if 'the_file' not in request.files:
        return jsonify({"error": "No file part"}), 400

    f = request.files['the_file']
    if f.filename == '':
        return jsonify({"error": "No selected file"}), 400

    save_path = os.path.join('/var/www/uploads', f.filename)
    f.save(save_path)
    return jsonify({"message": f"File '{f.filename}' uploaded successfully!"})

@app.route('/recommend', methods=['POST'])
def recommend():
    data = request.json
    if not data or 'ingredients' not in data:
        return jsonify({"error": "Missing 'ingredients' in request body"}), 400

    available_ingredients = data['ingredients']
    recommended_recipes = recommend_recipes(available_ingredients)

    if not recommended_recipes:
        return jsonify({"message": "No recipes found with the given ingredients."})

    return jsonify({"recommended_recipes": recommended_recipes})

@app.route('/recipe/<string:recipe_name>', methods=['GET'])
def recipe_instructions(recipe_name):
    instructions = get_recipe_instructions(recipe_name)
    if "error" in instructions:
        return jsonify(instructions), 404

    return jsonify(instructions)

if __name__ == "__main__":
    app.run(port=5000)
