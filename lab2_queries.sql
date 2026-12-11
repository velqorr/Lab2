-- ============================================================
-- Лабораторная №2 «Создание запросов (PostgreSQL)» — вариант 5
-- БД: product | Таблицы: product_table, placement_table
-- Запросы пронумерованы строго по ТЗ (вариант 5)
-- ============================================================

-- -------------------------------------------------------------
-- ЗАПРОС 1. Выбрать даты, в которые за один раз было отгружено
-- более 100 упаковок весом менее 20 кг.
-- -------------------------------------------------------------
SELECT DISTINCT shipment_date AS ship_date
FROM placement_table
WHERE package_quantity > 100
  AND weight < 20;

-- -------------------------------------------------------------
-- ЗАПРОС 2. Выбрать товар, произведённый за рубежом, у которого
-- в названии производителя нет буквы «Р».
-- -------------------------------------------------------------
SELECT product_id, product_name, country_of_origin, manufacturer
FROM product_table
WHERE country_of_origin <> 'Россия'
  AND manufacturer NOT ILIKE '%р%';

-- -------------------------------------------------------------
-- ЗАПРОС 3. Создать таблицу, содержащую данные запроса 1
-- с указанием названия товара.
-- Колонка weight добавлена, т.к. она нужна для запросов 5–6
-- (изменение даты отгрузки и удаление по весу).
-- -------------------------------------------------------------
DROP TABLE IF EXISTS shipment_report;
CREATE TABLE shipment_report AS
SELECT p.shipment_date,
       pr.product_name,
       p.weight
FROM placement_table p
JOIN product_table pr ON p.product_id = pr.product_id
WHERE p.package_quantity > 100
  AND p.weight < 20;

-- -------------------------------------------------------------
-- ЗАПРОС 4. Добавить в созданную таблицу даты приема
-- зарубежного товара (INSERT ... SELECT).
-- -------------------------------------------------------------
INSERT INTO shipment_report (shipment_date, product_name, weight)
SELECT p.shipment_date, pr.product_name, p.weight
FROM placement_table p
JOIN product_table pr ON p.product_id = pr.product_id
WHERE pr.country_of_origin <> 'Россия';

-- -------------------------------------------------------------
-- ЗАПРОС 5. В созданной таблице для всех товаров, отгруженных
-- в 2007 году, изменить дату на месяц вперед (UPDATE).
-- -------------------------------------------------------------
UPDATE shipment_report
SET shipment_date = shipment_date + INTERVAL '1 month'
WHERE EXTRACT(YEAR FROM shipment_date) = 2007;

-- -------------------------------------------------------------
-- ЗАПРОС 6. Удалить из созданной таблицы весь товар весом
-- больше 10 кг (DELETE).
-- -------------------------------------------------------------
DELETE FROM shipment_report
WHERE weight > 10;

-- -------------------------------------------------------------
-- ЗАПРОС 7. Посчитать средний вес отгрузок на склад для каждого
-- наименования товара (агрегатная функция AVG + GROUP BY).
-- -------------------------------------------------------------
SELECT pr.product_name,
       ROUND(AVG(p.weight), 2) AS avg_weight,
       COUNT(*)                AS shipment_count
FROM placement_table p
JOIN product_table pr ON p.product_id = pr.product_id
GROUP BY pr.product_name
ORDER BY pr.product_name;

-- ============================================================
-- Использованные встроенные функции:
--   EXTRACT(YEAR FROM date) — извлечение года из даты
--   INTERVAL '1 month'      — интервал для сдвига даты на месяц
--   ILIKE                   — регистронезависимый шаблон поиска
--   ROUND(x, n)             — округление до n знаков
-- Агрегативные функции:
--   AVG()  — среднее значение (запрос 7)
--   COUNT()— количество строк в группе (запрос 7)
-- ============================================================