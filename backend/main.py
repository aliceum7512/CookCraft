import textwrap
from recipes import recipes

# Function to recommend recipes based on available ingredients
def recommend_recipes(available_ingredients):
    recommended = []
    for recipe, data in recipes.items():
        if all(item in available_ingredients for item in data["general_ingredients"]):
            recommended.append(recipe)
    return recommended

# Function to display recipe instructions for a selected recipe
def print_recipe_instructions(recipe):
    print(f"\nRecipe: {recipe}")
    print("\nIngredients:")
    for ingredient in recipes[recipe]["ingredient_amounts"]:
        print(textwrap.fill(ingredient, width=50)) 

    print("\nInstructions:")
    for line in recipes[recipe]["instructions"].strip().split("\n"):
        wrapped_text = textwrap.fill(line.strip(), width=70, subsequent_indent='   ')
        print(wrapped_text)

    print() 

    print("=" * 50)

# Ask the user to input ingredients
def get_user_ingredients():
    print("Please enter your available ingredients (separated by commas): ")
    ingredients_input = input()
    available_ingredients = [ingredient.strip() for ingredient in ingredients_input.split(",")]
    return available_ingredients

# Main function to recommend recipes and display instructions
def main():
    # Get ingredients from the user
    available_ingredients = get_user_ingredients()

    # Get recipe recommendations
    recommended_recipes = recommend_recipes(available_ingredients)

    # If recipes are available, display them and ask for user input
    if recommended_recipes:
        print("\nYou can make the following recipes:\n")
        for index, recipe in enumerate(recommended_recipes, 1):
            print(f"{index}. {recipe}")

        # Ask the user to select a recipe by number
        selected_index = int(input("\nPlease enter the number of the recipe you'd like to see instructions for: ")) - 1

        # Ensure the selected index is within bounds
        if 0 <= selected_index < len(recommended_recipes):
            selected_recipe = recommended_recipes[selected_index]

            print("\n" + "=" * 50) 

            print_recipe_instructions(selected_recipe)
        else:
            print("Invalid selection. Please try again.")
    else:
        print("You don't have enough ingredients to make any of the recipes.")

# Run the main function
if __name__ == "__main__":
    main()
