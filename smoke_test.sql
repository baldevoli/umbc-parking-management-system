CREATE TABLE smoke_test (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50)
);

INSERT INTO smoke_test (name)
VALUES ('UMBC Baldev User');

SELECT * FROM smoke_test;