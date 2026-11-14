CREATE TABLE food (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name         varchar(120)  NOT NULL,
    kcal_100g    numeric(5, 1) NOT NULL,
    protein_100g numeric(4, 1) NOT NULL,
    carbs_100g   numeric(4, 1) NOT NULL,
    fat_100g     numeric(4, 1) NOT NULL,
    fibre_100g   numeric(4, 1),
    portion_name varchar(30),
    portion_g    numeric(5, 1),
    source       varchar(10)   NOT NULL,
    owner_id     uuid REFERENCES app_user (id) ON DELETE CASCADE,
    deleted_at   timestamptz,
    created_at   timestamptz   NOT NULL DEFAULT now(),
    updated_at   timestamptz   NOT NULL DEFAULT now(),
    CONSTRAINT ck_food_kcal CHECK (kcal_100g BETWEEN 0 AND 900),
    CONSTRAINT ck_food_macros CHECK (protein_100g BETWEEN 0 AND 100 AND carbs_100g BETWEEN 0 AND 100
        AND fat_100g BETWEEN 0 AND 100 AND protein_100g + carbs_100g + fat_100g <= 100),
    CONSTRAINT ck_food_fibre CHECK (fibre_100g IS NULL OR fibre_100g BETWEEN 0 AND 100),
    CONSTRAINT ck_food_portion CHECK ((portion_name IS NULL) = (portion_g IS NULL)),
    CONSTRAINT ck_food_portion_g CHECK (portion_g IS NULL OR portion_g BETWEEN 1 AND 2000),
    CONSTRAINT ck_food_source CHECK (source IN ('SYSTEM', 'COACH', 'IMPORT', 'CLIENT')),
    CONSTRAINT ck_food_owner CHECK ((source IN ('SYSTEM', 'IMPORT')) = (owner_id IS NULL)),
    CONSTRAINT ck_food_client_hard_delete CHECK (source <> 'CLIENT' OR deleted_at IS NULL)
);

CREATE INDEX ix_food_owner_name ON food (owner_id, lower(name)) WHERE deleted_at IS NULL;
