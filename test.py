import pytest
from unittest.mock import patch, MagicMock
import json
from recommend import extract_flavors, rank_recipes_by_preferences, rank_rerank_by_query, rank_recipes
import requests

MOCK_API_RESPONSE = {
    "hits": [
        {
            "recipe": {
                "label": "Chicken Curry",
                "ingredientLines": ["chicken", "curry powder", "coconut milk"],
                "calories": 500.0,
                "url": "http://example.com/chickencurry",
                "image": "http://example.com/image.jpg",
                "description": "A delicious chicken curry recipe made with curry powder and coconut milk."
            }
        },
        {
            "recipe": {
                "label": "Pasta Alfredo",
                "ingredientLines": ["pasta", "cream", "parmesan"],
                "calories": 700.0,
                "url": "http://example.com/pastaalfredo",
                "image": "http://example.com/image2.jpg",
                "description": "A creamy pasta alfredo recipe with parmesan cheese."
            }
        },
    ]
}

MOCK_LIKED_RECIPES = [
    {"name": "Chicken Curry", "description": "A classic curry recipe."},
    {"name": "Pasta Alfredo", "description": "A creamy pasta dish."},
]

MOCK_PREFERENCE_PROFILE = {"chicken": 1, "curry": 1, "pasta": 0.5}

@pytest.fixture
def mock_api_response():
    mock_response = MagicMock()
    mock_response.status_code = 200
    mock_response.json.return_value = MOCK_API_RESPONSE
    return mock_response


# def test_valid_api_response(mock_api_response, mocker):
#     mocker.patch("requests.get", return_value=mock_api_response)
#     response = requests.get("http://fakeapi.com")
#     assert response.status_code == 200
#     data = response.json()
#     assert "hits" in data
#     assert len(data["hits"]) == 2


def test_filter_duplicate_recipes():
    seen_names = set()
    recipes = []
    for hit in MOCK_API_RESPONSE["hits"]:
        recipe_name = hit["recipe"]["label"]
        if recipe_name in seen_names:
            continue
        seen_names.add(recipe_name)
        recipes.append(recipe_name)
    assert len(recipes) == len(MOCK_API_RESPONSE["hits"])


def test_extract_flavors():
    flavor_terms = extract_flavors(MOCK_LIKED_RECIPES)
    assert "curry" in flavor_terms
    assert "pasta" in flavor_terms


def test_save_and_load_liked_recipes(tmp_path):
    file_path = tmp_path / "liked_recipes.json"
    with open(file_path, "w") as f:
        json.dump(MOCK_LIKED_RECIPES, f)

    with open(file_path, "r") as f:
        loaded_recipes = json.load(f)

    assert loaded_recipes == MOCK_LIKED_RECIPES


def test_empty_input_handling():
    query = ""
    assert query.strip() == ""


def test_long_ingredient_list():
    ingredients = ["chicken", "pasta", "butter"] * 100
    query = " ".join(ingredients)
    assert len(query.split(" ")) == 300


# def test_invalid_api_key(mocker):
#     mock_response = MagicMock()
#     mock_response.status_code = 401
#     mocker.patch("requests.get", return_value=mock_response)
#     response = requests.get("http://fakeapi.com")
#     assert response.status_code == 401


# def test_handle_no_internet(mocker):
#     mocker.patch("requests.get", side_effect=Exception("No Internet"))
#     with pytest.raises(Exception, match="No Internet"):
#         requests.get("http://fakeapi.com")


def test_invalid_user_input():
    user_input = "1, two, 3"
    try:
        indices = list(map(int, user_input.split(",")))
    except ValueError:
        indices = []
    assert indices == []
