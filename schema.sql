-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================

DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================

CREATE TABLE chefs (
  chef_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  hometown TEXT NOT NULL,
  specialty_cuisine TEXT NOT NULL
);

CREATE TABLE ingredients (
  ingredient_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  unit TEXT NOT NULL
);

CREATE TABLE recipes (
  recipe_id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  cook_time_minutes INTEGER,
  chef_id INTEGER REFERENCES chefs(chef_id)
);

CREATE TABLE recipe_ingredients (
  recipe_ingredient_id SERIAL PRIMARY KEY,
  recipe_id INTEGER REFERENCES recipes(recipe_id),
  ingredient_id INTEGER REFERENCES ingredients(ingredient_id),
  quantity NUMERIC NOT NULL,
  UNIQUE (recipe_id, ingredient_id)
);

-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================

INSERT INTO chefs (name, hometown, specialty_cuisine)
VALUES
('Sofia Reyes', 'Mexico City, Mexico', 'Mexican'),
('James Park', 'Seoul, South Korea', 'Korean'),
('Lena Bauer', 'Munich, Germany', 'German');

INSERT INTO ingredients (name, unit)
VALUES
('pasta', 'ounces'),
('garlic', 'cloves'),
('olive oil', 'tablespoons'),
('rice', 'cups'),
('eggs', 'whole'),
('soy sauce', 'tablespoons'),
('tomatoes', 'whole'),
('onion', 'whole'),
('chicken broth', 'cups');

INSERT INTO recipes (title, description, cook_time_minutes, chef_id)
VALUES
('Garlic Pasta', 'Simple garlic pasta', 20, 1),
('Fried Rice', 'Classic fried rice', 25, 2),
('Tomato Soup', 'Homemade soup', 30, 3);

INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity)
VALUES
(1, 1, 8),
(1, 2, 4),
(1, 3, 3),

(2, 4, 2),
(2, 5, 2),
(2, 6, 2),

(3, 7, 4),
(3, 8, 1),
(3, 9, 2);

-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.

SELECT recipes.title, recipes.cook_time_minutes
FROM recipes
JOIN chefs ON recipes.chef_id = chefs.chef_id
WHERE chefs.name = 'Sofia Reyes';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.

SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity
FROM ingredients
JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
JOIN recipes ON recipes.recipe_id = recipe_ingredients.recipe_id
WHERE recipes.title = 'Fried Rice';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.

SELECT chefs.name, COUNT(recipes.recipe_id)
FROM chefs
LEFT JOIN recipes ON chefs.chef_id = recipes.chef_id
GROUP BY chefs.name
ORDER BY COUNT(recipes.recipe_id) DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.

SELECT ingredients.name, COUNT(recipe_ingredients.recipe_id)
FROM ingredients
JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
GROUP BY ingredients.name
HAVING COUNT(recipe_ingredients.recipe_id) > 3;

ç