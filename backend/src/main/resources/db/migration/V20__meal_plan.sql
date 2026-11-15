CREATE TABLE meal_plan (
    id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    coach_id           uuid         NOT NULL REFERENCES app_user (id) ON DELETE CASCADE,
    name               varchar(120) NOT NULL,
    description        text,
    cycle_days         int          NOT NULL,
    client_id          uuid REFERENCES app_user (id) ON DELETE CASCADE,
    source_template_id uuid REFERENCES meal_plan (id) ON DELETE SET NULL,
    start_date         date,
    length_days        int,
    status             varchar(10),
    ended_at           timestamptz,
    created_at         timestamptz  NOT NULL DEFAULT now(),
    updated_at         timestamptz  NOT NULL DEFAULT now(),
    CONSTRAINT ck_meal_plan_cycle CHECK (cycle_days BETWEEN 1 AND 14),
    CONSTRAINT ck_meal_plan_length CHECK (length_days IS NULL OR length_days BETWEEN 1 AND 90),
    CONSTRAINT ck_meal_plan_status CHECK (status IS NULL OR status IN ('ACTIVE', 'ENDED')),
    CONSTRAINT ck_meal_plan_copy CHECK ((client_id IS NULL) = (start_date IS NULL)
        AND (client_id IS NULL) = (length_days IS NULL) AND (client_id IS NULL) = (status IS NULL)),
    -- ended_at is set exactly when the status is ENDED (a template has no status, so COALESCE avoids a NULL result that would pass)
    CONSTRAINT ck_meal_plan_ended CHECK (COALESCE(status = 'ENDED', false) = (ended_at IS NOT NULL))
);

CREATE INDEX ix_meal_plan_coach_templates ON meal_plan (coach_id, lower(name)) WHERE client_id IS NULL;
CREATE INDEX ix_meal_plan_client ON meal_plan (client_id, start_date) WHERE client_id IS NOT NULL;

CREATE TABLE meal_plan_day (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_id uuid NOT NULL REFERENCES meal_plan (id) ON DELETE CASCADE,
    day_index    int  NOT NULL,
    notes        text,
    CONSTRAINT ck_meal_plan_day_index CHECK (day_index BETWEEN 0 AND 89),
    -- Deleting a day shifts the later ones with one UPDATE; a deferrable key is checked at the end of the statement.
    CONSTRAINT uq_meal_plan_day UNIQUE (meal_plan_id, day_index) DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE meal (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_day_id uuid        NOT NULL REFERENCES meal_plan_day (id) ON DELETE CASCADE,
    meal_type        varchar(10) NOT NULL,
    name             varchar(60),
    time_of_day      time,
    position         int         NOT NULL,
    CONSTRAINT ck_meal_type CHECK (meal_type IN ('BREAKFAST', 'LUNCH', 'DINNER', 'SNACK')),
    CONSTRAINT ck_meal_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_day ON meal (meal_plan_day_id);

-- food / recipe FKs are deferred so deleting an account can remove its plans, foods and recipes in one cascade
-- (each cascade runs as its own inner statement). Hard deletes of foods are guarded in FoodService instead.
CREATE TABLE meal_item (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_id                uuid           NOT NULL REFERENCES meal (id) ON DELETE CASCADE,
    kind                   varchar(6)     NOT NULL,
    position               int            NOT NULL,
    food_id                uuid REFERENCES food (id) DEFERRABLE INITIALLY DEFERRED,
    quantity_g             numeric(6, 1),
    portion_count          numeric(4, 2),
    recipe_id              uuid REFERENCES recipe (id) DEFERRABLE INITIALLY DEFERRED,
    servings               numeric(4, 2),
    kcal                   numeric(10, 1) NOT NULL,
    protein_g              numeric(10, 1) NOT NULL,
    carbs_g                numeric(10, 1) NOT NULL,
    fat_g                  numeric(10, 1) NOT NULL,
    fibre_g                numeric(10, 1) NOT NULL,
    original_quantity_g    numeric(6, 1),
    original_portion_count numeric(4, 2),
    original_servings      numeric(4, 2),
    added_by_client        boolean        NOT NULL DEFAULT false,
    is_removed             boolean        NOT NULL DEFAULT false,
    modified_by            uuid REFERENCES app_user (id) ON DELETE SET NULL,
    modified_at            timestamptz,
    CONSTRAINT ck_meal_item_kind CHECK (
        (kind = 'FOOD' AND food_id IS NOT NULL AND quantity_g IS NOT NULL AND recipe_id IS NULL AND servings IS NULL)
        OR (kind = 'RECIPE' AND recipe_id IS NOT NULL AND servings IS NOT NULL AND food_id IS NULL
            AND quantity_g IS NULL AND portion_count IS NULL)),
    CONSTRAINT ck_meal_item_quantity CHECK (quantity_g IS NULL OR quantity_g BETWEEN 1 AND 5000),
    CONSTRAINT ck_meal_item_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_meal_item_servings CHECK (servings IS NULL OR servings BETWEEN 0.25 AND 20),
    CONSTRAINT ck_meal_item_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_item_meal ON meal_item (meal_id);
CREATE INDEX ix_meal_item_food ON meal_item (food_id) WHERE food_id IS NOT NULL;
CREATE INDEX ix_meal_item_recipe ON meal_item (recipe_id) WHERE recipe_id IS NOT NULL;

CREATE TABLE meal_item_ingredient (
    id                          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_item_id                uuid          NOT NULL REFERENCES meal_item (id) ON DELETE CASCADE,
    food_id                     uuid          NOT NULL REFERENCES food (id) DEFERRABLE INITIALLY DEFERRED,
    source_recipe_ingredient_id uuid REFERENCES recipe_ingredient (id) ON DELETE SET NULL,
    quantity_g                  numeric(8, 1) NOT NULL,
    portion_count               numeric(4, 2),
    original_quantity_g         numeric(8, 1),
    added_by_client             boolean       NOT NULL DEFAULT false,
    is_removed                  boolean       NOT NULL DEFAULT false,
    kcal                        numeric(8, 1) NOT NULL,
    protein_g                   numeric(8, 1) NOT NULL,
    carbs_g                     numeric(8, 1) NOT NULL,
    fat_g                       numeric(8, 1) NOT NULL,
    fibre_g                     numeric(8, 1) NOT NULL,
    modified_by                 uuid REFERENCES app_user (id) ON DELETE SET NULL,
    modified_at                 timestamptz,
    position                    int           NOT NULL,
    CONSTRAINT ck_meal_item_ingredient_quantity CHECK (quantity_g BETWEEN 0 AND 100000),
    CONSTRAINT ck_meal_item_ingredient_portions CHECK (portion_count IS NULL OR portion_count BETWEEN 0.25 AND 50),
    CONSTRAINT ck_meal_item_ingredient_position CHECK (position >= 1)
);

CREATE INDEX ix_meal_item_ingredient_item ON meal_item_ingredient (meal_item_id);
CREATE INDEX ix_meal_item_ingredient_food ON meal_item_ingredient (food_id);
