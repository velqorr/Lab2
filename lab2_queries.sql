-- ============================================================
-- Лабораторная №2 «Создание запросов (PostgreSQL)» — вариант 5
-- БД: product | Таблицы: product_table, placement_table
-- Запросы пронумерованы строго по ТЗ (вариант 5)
-- Структура по образцу корректно выполненной работы:
-- отчётная таблица защищена первичным ключом от дублей,
-- добавление через INSERT ... ON CONFLICT DO NOTHING.
-- ============================================================

-- -------------------------------------------------------------
-- ЗАПРОС 1. Выбрать даты, в которые за один раз было отгружено
-- более 100 упаковок весом менее 20 кг (без дублирования дат).
-- -------------------------------------------------------------
SELECT DISTINCT shipment_date AS ship_date
FROM placement_table
WHERE package_quantity > 100
  AND weight < 20;

-- -------------------------------------------------------------
-- ЗАПРОС 2. Выбрать товар, произведённый за рубежом, у которого
-- в названии производителя нет буквы «Р».
-- -------------------------------------------------------------
SELECT DISTINCT product_id, product_name, country_of_origin, manufacturer
FROM product_table
WHERE country_of_origin <> 'Россия'
  AND manufacturer NOT ILIKE '%р%';

-- -------------------------------------------------------------
-- ЗАПРОС 3. Создать таблицу, содержащую данные запроса 1
-- с указанием названия товара (с уникальным ключом для защиты
-- от повторных записей). Колонки product_id и warehouse_number
-- добавлены как идентификаторы отгрузки; weight нужен для
-- запроса 6 (удаление товара весом больше 10 кг).
-- -------------------------------------------------------------
DROP TABLE IF EXISTS shipment_report;

SELECT DISTINCT
    p.product_id,
    p.warehouse_number,
    p.shipment_date,
    pr.product_name,
    p.weight
INTO shipment_report
FROM placement_table p
JOIN product_table pr ON p.product_id = pr.product_id
WHERE p.package_quantity > 100
  AND p.weight < 20;

-- Запрещаем дублирование записей по идентификатору отгрузки
ALTER TABLE shipment_report
    ADD PRIMARY KEY (product_id, warehouse_number, shipment_date);

-- -------------------------------------------------------------
-- ЗАПРОС 4. Добавить в созданную таблицу даты приёма зарубежного
-- товара (игнорируя уже добавленные записи).
-- -------------------------------------------------------------
INSERT INTO shipment_report (product_id, warehouse_number, shipment_date, product_name, weight)
SELECT DISTINCT
       p.product_id,
       p.warehouse_number,
       p.shipment_date,
       pr.product_name,
       p.weight
FROM placement_table p
JOIN product_table pr ON p.product_id = pr.product_id
WHERE pr.country_of_origin <> 'Россия'
ON CONFLICT (product_id, warehouse_number, shipment_date) DO NOTHING;

-- -------------------------------------------------------------
-- ЗАПРОС 5. В созданной таблице для всех товаров, отгруженных
-- в 2007 году, изменить дату на месяц вперед.
-- -------------------------------------------------------------
UPDATE shipment_report
SET shipment_date = shipment_date + INTERVAL '1 month'
WHERE EXTRACT(YEAR FROM shipment_date) = 2007;

-- -------------------------------------------------------------
-- ЗАПРОС 6. Удалить из созданной таблицы весь товар весом
-- больше 10 кг.
-- -------------------------------------------------------------
DELETE FROM shipment_report
WHERE weight > 10;

-- -------------------------------------------------------------
-- ЗАПРОС 7. Посчитать средний вес отгрузок на склад для каждого
-- наименования товара (агрегатная функция AVG + GROUP BY).
-- -------------------------------------------------------------
SELECT pr.product_name,
       ROUND(AVG(p.weight), 2) AS avg_weight,
       MAX(p.weight)           AS max_weight,
       COUNT(*)                AS shipment_count
FROM product_table pr
LEFT JOIN placement_table p ON p.product_id = pr.product_id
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
--   MAX()  — максимальное значение (запрос 7)
--   COUNT()— количество строк в группе (запрос 7)
-- ============================================================