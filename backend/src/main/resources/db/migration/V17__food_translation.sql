CREATE TABLE food_translation (
    food_id      uuid        NOT NULL REFERENCES food (id) ON DELETE CASCADE,
    locale       varchar(2)  NOT NULL,
    name         varchar(120) NOT NULL,
    portion_name varchar(30),
    CONSTRAINT pk_food_translation PRIMARY KEY (food_id, locale),
    CONSTRAINT ck_food_translation_locale CHECK (locale IN ('ro', 'en'))
);
