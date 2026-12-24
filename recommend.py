from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import json
import numpy as np
import nltk
from nltk.corpus import stopwords
from collections import Counter

def rank_recipes(user_input, recipes):
    """
    Ranks recipes based on similarity to user preferences.
    """
    texts = [user_input] + [recipe['description'] for recipe in recipes]

    vectorizer = TfidfVectorizer(stop_words="english")
    tfidf_matrix = vectorizer.fit_transform(texts)

    similarities = cosine_similarity(tfidf_matrix[0:1], tfidf_matrix[1:]).flatten()

    ranked_indices = np.argsort(similarities)[::-1]
    ranked_recipes = [{"recipe": recipes[i], "score": float(similarities[i])} for i in ranked_indices]

    return ranked_recipes


def load_recipes(file_path):
    """
    Loads recipes from a JSON file.
    Each recipe should have a 'description' field.
    """
    with open(file_path, "r") as file:
        recipes = json.load(file)
    return recipes

nltk.download('stopwords')
stop_words = set(stopwords.words('english'))

def extract_flavors(recipes):
    """
    Extract flavor-related keywords from recipe descriptions.
    """
    all_descriptions = [recipe['description'] for recipe in recipes]
    
    vectorizer = TfidfVectorizer(stop_words="english", max_features=100)
    tfidf_matrix = vectorizer.fit_transform(all_descriptions)
    terms = vectorizer.get_feature_names_out()

    return terms

def build_preference_profile(liked_recipes, flavor_terms):
    """
    Build a flavor preference profile based on user-liked recipes.
    """
    profile = Counter()
    for recipe in liked_recipes:
        description = recipe['description'].lower()
        for term in flavor_terms:
            if term in description:
                profile[term] += 1
    
    total = sum(profile.values())
    for term in profile:
        profile[term] /= total

    return profile

def rank_recipes_by_preferences(user_profile, new_recipes, flavor_terms):
    """
    Rank new recipes based on similarity to user preferences.
    """
    profile_vector = np.array([user_profile.get(term, 0) for term in flavor_terms])
    
    recipe_vectors = []
    for recipe in new_recipes:
        description = recipe['description'].lower()
        vector = [description.count(term) for term in flavor_terms]
        recipe_vectors.append(vector)

    recipe_vectors = np.array(recipe_vectors)
    
    similarities = cosine_similarity([profile_vector], recipe_vectors).flatten()
    ranked_recipes = sorted(
        zip(new_recipes, similarities), key=lambda x: x[1], reverse=True
    )

    return ranked_recipes

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import numpy as np
from collections import Counter

def rank_rerank_by_query(user_query, liked_recipes, available_recipes):
    """
    Ranks available recipes based on user preferences and then re-ranks them using a search query.

    Args:
        user_query (str): The user's search query for re-ranking.
        liked_recipes (list): List of recipes the user liked, each containing a 'description'.
        available_recipes (list): List of available recipes to rank, each containing a 'description'.

    Returns:
        list: Re-ranked list of recipes with their scores.
    """
    
    all_descriptions = [recipe['description'] for recipe in liked_recipes + available_recipes]
    vectorizer = TfidfVectorizer(stop_words="english", max_features=100)
    tfidf_matrix = vectorizer.fit_transform(all_descriptions)
    flavor_terms = vectorizer.get_feature_names_out()

    profile = Counter()
    for recipe in liked_recipes:
        description = recipe['description'].lower()
        for term in flavor_terms:
            if term in description:
                profile[term] += 1
    total = sum(profile.values())
    user_profile = {term: count / total for term, count in profile.items()} if total > 0 else {}

    profile_vector = np.array([user_profile.get(term, 0) for term in flavor_terms])
    recipe_vectors = []
    for recipe in available_recipes:
        description = recipe['description'].lower()
        vector = [description.count(term) for term in flavor_terms]
        recipe_vectors.append(vector)
    recipe_vectors = np.array(recipe_vectors)
    preference_scores = cosine_similarity([profile_vector], recipe_vectors).flatten()

    texts = [user_query] + [recipe['description'] for recipe in available_recipes]
    tfidf_user_input = TfidfVectorizer(stop_words="english")
    tfidf_user_matrix = tfidf_user_input.fit_transform(texts)
    query_scores = cosine_similarity(tfidf_user_matrix[0:1], tfidf_user_matrix[1:]).flatten()

    combined_scores = (preference_scores + query_scores) / 2
    ranked_recipes = sorted(
        zip(available_recipes, combined_scores),
        key=lambda x: x[1],
        reverse=True
    )

    return [{"recipe": recipe, "score": score} for recipe, score in ranked_recipes]


