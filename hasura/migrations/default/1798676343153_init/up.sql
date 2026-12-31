CREATE TABLE part_types (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name           text    NOT NULL UNIQUE,
  lead_time_days integer NOT NULL CHECK (lead_time_days >= 0)
);

CREATE TABLE parts (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  part_type_id  bigint NOT NULL REFERENCES part_types (id),
  serial_number text   NOT NULL UNIQUE,
  created_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE limit_types (
  id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL UNIQUE
);

CREATE TABLE part_life_limits (
  part_id        bigint  NOT NULL REFERENCES parts (id) ON DELETE CASCADE,
  limit_type_id  bigint  NOT NULL REFERENCES limit_types (id),
  max_value      numeric NOT NULL CHECK (max_value > 0),
  starting_value numeric NOT NULL DEFAULT 0 CHECK (starting_value >= 0),
  PRIMARY KEY (part_id, limit_type_id)
);

CREATE TABLE tests (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name           text NOT NULL,
  scheduled_date date NOT NULL,
  status         text NOT NULL DEFAULT 'planned'
                 CHECK (status IN ('planned', 'completed', 'cancelled'))
);

CREATE TABLE test_parts (
  test_id bigint NOT NULL REFERENCES tests (id) ON DELETE CASCADE,
  part_id bigint NOT NULL REFERENCES parts (id),
  PRIMARY KEY (test_id, part_id)
);

CREATE TABLE test_usage (
  test_id       bigint  NOT NULL,
  part_id       bigint  NOT NULL,
  limit_type_id bigint  NOT NULL,
  planned_value numeric NOT NULL CHECK (planned_value >= 0),
  actual_value  numeric CHECK (actual_value >= 0),
  PRIMARY KEY (test_id, part_id, limit_type_id),
  FOREIGN KEY (test_id, part_id)
    REFERENCES test_parts (test_id, part_id) ON DELETE CASCADE,
  FOREIGN KEY (part_id, limit_type_id)
    REFERENCES part_life_limits (part_id, limit_type_id)
);

INSERT INTO limit_types (name) VALUES ('hot_fire');