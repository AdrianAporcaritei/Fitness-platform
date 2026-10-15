CREATE TABLE exercise (
    id                      uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name                    varchar(120) NOT NULL,
    primary_muscle_group    varchar(30)  NOT NULL,
    secondary_muscle_groups varchar(30)[] NOT NULL DEFAULT '{}',
    equipment               varchar(30),
    instructions            text         NOT NULL DEFAULT '',
    video_url               varchar(500),
    owner_id                uuid REFERENCES app_user (id) ON DELETE CASCADE,
    created_at              timestamptz  NOT NULL DEFAULT now(),
    updated_at              timestamptz  NOT NULL DEFAULT now(),
    deleted_at              timestamptz,
    CONSTRAINT ck_exercise_primary_muscle_group CHECK (primary_muscle_group IN (
        'CHEST', 'BACK', 'SHOULDERS', 'BICEPS', 'TRICEPS', 'FOREARMS', 'ABS', 'OBLIQUES',
        'GLUTES', 'QUADRICEPS', 'HAMSTRINGS', 'CALVES', 'ADDUCTORS', 'ABDUCTORS', 'FULL_BODY')),
    CONSTRAINT ck_exercise_secondary_muscle_groups CHECK (secondary_muscle_groups <@ ARRAY[
        'CHEST', 'BACK', 'SHOULDERS', 'BICEPS', 'TRICEPS', 'FOREARMS', 'ABS', 'OBLIQUES',
        'GLUTES', 'QUADRICEPS', 'HAMSTRINGS', 'CALVES', 'ADDUCTORS', 'ABDUCTORS', 'FULL_BODY']::varchar[]),
    CONSTRAINT ck_exercise_secondary_not_primary CHECK (NOT (primary_muscle_group = ANY (secondary_muscle_groups))),
    CONSTRAINT ck_exercise_equipment CHECK (equipment IS NULL OR equipment IN (
        'BARBELL', 'DUMBBELL', 'KETTLEBELL', 'MACHINE', 'CABLE', 'BODYWEIGHT', 'BAND',
        'SMITH_MACHINE', 'EZ_BAR', 'OTHER'))
);

CREATE INDEX ix_exercise_owner_active ON exercise (owner_id) WHERE deleted_at IS NULL;
CREATE INDEX ix_exercise_name_lower ON exercise (lower(name));
