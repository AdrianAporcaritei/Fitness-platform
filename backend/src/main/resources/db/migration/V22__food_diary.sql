-- Set only on meals of client plan copies; null = not ticked.
ALTER TABLE meal ADD COLUMN eaten_at timestamptz;

CREATE TABLE food_diary (
    id        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    date      date         NOT NULL,
    notes     varchar(1000),
    CONSTRAINT uq_food_diary_day UNIQUE (client_id, date)
);

-- food / recipe links are informative: they become null when the source is deleted, the snapshot stays.
CREATE TABLE food_diary_entry (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    diary_id      uuid          NOT NULL REFERENCES food_diary (id) ON DELETE CASCADE,
    meal_type     varchar(10)   NOT NULL,
    position      smallint      NOT NULL,
    kind          varchar(10)   NOT NULL,
    food_id       uuid REFERENCES food (id) ON DELETE SET NULL,
    recipe_id     uuid REFERENCES recipe (id) ON DELETE SET NULL,
    name          varchar(120)  NOT NULL,
    quantity_g    numeric(6, 1),
    portion_count numeric(4, 2),
    servings      numeric(4, 2),
    kcal          numeric(6, 1) NOT NULL,
    protein_g     numeric(6, 1) NOT NULL,
    carbs_g       numeric(6, 1) NOT NULL,
    fat_g         numeric(6, 1) NOT NULL,
    fibre_g       numeric(6, 1) NOT NULL,
    logged_at     timestamptz   NOT NULL,
    CONSTRAINT ck_diary_entry_meal_type CHECK (meal_type IN ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')),
    CONSTRAINT ck_diary_entry_kind CHECK (kind IN ('FOOD', 'RECIPE')),
    CONSTRAINT ck_diary_entry_shape CHECK (
        (kind = 'FOOD' AND quantity_g IS NOT NULL AND servings IS NULL)
        OR (kind = 'RECIPE' AND servings IS NOT NULL AND quantity_g IS NULL AND portion_count IS NULL)),
    CONSTRAINT ck_diary_entry_quantity CHECK (quantity_g IS NULL OR quantity_g BETWEEN 1 AND 5000),
    CONSTRAINT ck_diary_entry_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_diary_entry_servings CHECK (servings IS NULL OR servings BETWEEN 0.25 AND 20),
    CONSTRAINT ck_diary_entry_nutrients CHECK (kcal >= 0 AND protein_g >= 0 AND carbs_g >= 0 AND fat_g >= 0
        AND fibre_g >= 0)
);

CREATE INDEX ix_diary_entry_order ON food_diary_entry (diary_id, meal_type, position);
