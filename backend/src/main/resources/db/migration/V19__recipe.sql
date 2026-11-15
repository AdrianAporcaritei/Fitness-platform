CREATE TABLE recipe (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id      uuid          NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    title         varchar(120)  NOT NULL,
    language      varchar(2)    NOT NULL,
    description   text,
    instructions  text,
    servings      int           NOT NULL,
    prep_minutes  int,
    cook_minutes  int,
    visibility    varchar(20)   NOT NULL,
    kcal          numeric(9, 1) NOT NULL,
    protein_g     numeric(9, 1) NOT NULL,
    carbs_g       numeric(9, 1) NOT NULL,
    fat_g         numeric(9, 1) NOT NULL,
    fibre_g       numeric(9, 1) NOT NULL,
    deleted_at    timestamptz,
    created_at    timestamptz   NOT NULL DEFAULT now(),
    updated_at    timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_recipe_language CHECK (language IN ('ro', 'en')),
    CONSTRAINT ck_recipe_servings CHECK (servings BETWEEN 1 AND 50),
    CONSTRAINT ck_recipe_minutes CHECK ((prep_minutes IS NULL OR prep_minutes BETWEEN 0 AND 1440)
        AND (cook_minutes IS NULL OR cook_minutes BETWEEN 0 AND 1440)),
    CONSTRAINT ck_recipe_visibility CHECK (visibility IN ('PRIVATE', 'SHARED_WITH_CLIENTS'))
);

CREATE INDEX ix_recipe_owner_title ON recipe (owner_id, lower(title)) WHERE deleted_at IS NULL;

CREATE TABLE recipe_ingredient (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    recipe_id     uuid          NOT NULL REFERENCES recipe (id) ON DELETE CASCADE,
    -- Deferred: cascades from app_user to food and to recipe run as separate inner statements; a deferred check lets account deletion remove both.
    food_id       uuid          NOT NULL REFERENCES food (id) DEFERRABLE INITIALLY DEFERRED,
    quantity_g    numeric(6, 1) NOT NULL,
    portion_count numeric(4, 2),
    position      int           NOT NULL,
    kcal          numeric(6, 1) NOT NULL,
    protein_g     numeric(6, 1) NOT NULL,
    carbs_g       numeric(6, 1) NOT NULL,
    fat_g         numeric(6, 1) NOT NULL,
    fibre_g       numeric(6, 1) NOT NULL,
    CONSTRAINT ck_recipe_ingredient_quantity CHECK (quantity_g BETWEEN 1 AND 5000),
    CONSTRAINT ck_recipe_ingredient_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_recipe_ingredient_position CHECK (position >= 1)
);

CREATE INDEX ix_recipe_ingredient_recipe ON recipe_ingredient (recipe_id);
CREATE INDEX ix_recipe_ingredient_food ON recipe_ingredient (food_id);
