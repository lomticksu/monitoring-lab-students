-- База службы доставки: выполняется при первом старте контейнера MySQL.
-- В compose подключается в /docker-entrypoint-initdb.d, база delivery
-- создаётся переменной MYSQL_DATABASE.

SET NAMES utf8mb4;
ALTER DATABASE delivery
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE delivery;
CREATE TABLE deliveries (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    courier       VARCHAR(100) NOT NULL,
    district      VARCHAR(100) NOT NULL,
    orders_count  INT NOT NULL,
    rating        DECIMAL(3, 2) NOT NULL,
    delivery_date DATE NOT NULL
) ENGINE=InnoDB
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- ~500 доставок за полгода (рекурсивный CTE — аналог generate_series)
INSERT INTO deliveries (
    courier,
    district,
    orders_count,
    rating,
    delivery_date
)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 500
)
SELECT
    ELT(
        1 + FLOOR(RAND() * 8),
        _utf8mb4'Анна', _utf8mb4'Борис',
        _utf8mb4'Вера', _utf8mb4'Григорий',
        _utf8mb4'Дарья', _utf8mb4'Егор',
        _utf8mb4'Жанна', _utf8mb4'Иван'
    ),
    ELT(
        1 + FLOOR(RAND() * 5),
        _utf8mb4'Центр', _utf8mb4'Север',
        _utf8mb4'Юг', _utf8mb4'Запад',
        _utf8mb4'Восток'
    ),
    1 + FLOOR(RAND() * 12),
    ROUND(3.5 + RAND() * 1.5, 2),
    DATE_SUB('2026-11-30', INTERVAL FLOOR(RAND() * 180)
    DAY)
FROM seq;