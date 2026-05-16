-- Создание базы данных (раскомментировать если нужно создать новую БД)
-- CREATE DATABASE remontdb;
-- \c remontdb

-- Создание таблиц

-- Таблица "Компания"
CREATE TABLE IF NOT EXISTS company (
    company_id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    company_address TEXT
);

-- Таблица "Поставщики"
CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL,
    website VARCHAR(255)
);

-- Таблица "Клиенты"
CREATE TABLE IF NOT EXISTS clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(255)
);

-- Таблица "Сотрудники"
CREATE TABLE IF NOT EXISTS employees (
    employee_id SERIAL PRIMARY KEY,
    company_id INTEGER REFERENCES company(company_id),
    full_name VARCHAR(255) NOT NULL,
    birth_date DATE,
    gender VARCHAR(10) CHECK (gender IN ('мужской', 'женский')),
    phone VARCHAR(20),
    hire_date DATE NOT NULL,
    position VARCHAR(50) NOT NULL CHECK (position IN ('директор', 'мастер', 'администратор'))
);

-- Таблица "Устройства"
CREATE TABLE IF NOT EXISTS devices (
    device_id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE,
    device_type VARCHAR(50) NOT NULL CHECK (device_type IN ('смартфон', 'ноутбук', 'планшет', 'бытовая техника', 'другое')),
    brand_model VARCHAR(255) NOT NULL,
    serial_number VARCHAR(100),
    defect_description TEXT
);

-- Таблица "Заявка на ремонт"
CREATE TABLE IF NOT EXISTS repair_requests (
    request_id SERIAL PRIMARY KEY,
    device_id INTEGER REFERENCES devices(device_id) ON DELETE CASCADE,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE,
    request_date DATE NOT NULL DEFAULT CURRENT_DATE,
    client_defect_description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'принято' 
        CHECK (status IN ('принято', 'в работе', 'завершен', 'выдан'))
);

-- Таблица "Запчасти"
CREATE TABLE IF NOT EXISTS parts (
    part_id SERIAL PRIMARY KEY,
    supplier_id INTEGER REFERENCES suppliers(supplier_id),
    part_name VARCHAR(255) NOT NULL,
    serial_number VARCHAR(100),
    manufacturer VARCHAR(255),
    part_price DECIMAL(10, 2) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0)
);

-- Таблица "Заказ на покупку запчастей"
CREATE TABLE IF NOT EXISTS parts_orders (
    order_id SERIAL PRIMARY KEY,
    supplier_id INTEGER REFERENCES suppliers(supplier_id),
    part_id INTEGER REFERENCES parts(part_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total_price DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'в ожидании' 
        CHECK (status IN ('в ожидании', 'принято'))
);

-- Таблица "Наряд на ремонт"
CREATE TABLE IF NOT EXISTS work_orders (
    work_order_id SERIAL PRIMARY KEY,
    request_id INTEGER REFERENCES repair_requests(request_id) ON DELETE CASCADE,
    master_id INTEGER REFERENCES employees(employee_id),
    device_id INTEGER REFERENCES devices(device_id),
    acceptance_date DATE NOT NULL DEFAULT CURRENT_DATE,
    completion_date DATE,
    defect_description TEXT,
    work_description TEXT
);

-- Таблица "Комплектующие наряда" (связующая)
CREATE TABLE IF NOT EXISTS work_order_parts (
    work_order_id INTEGER REFERENCES work_orders(work_order_id) ON DELETE CASCADE,
    part_id INTEGER REFERENCES parts(part_id) ON DELETE CASCADE,
    quantity_used INTEGER NOT NULL DEFAULT 1 CHECK (quantity_used > 0),
    PRIMARY KEY (work_order_id, part_id)
);

-- Таблица "Квитанция"
CREATE TABLE IF NOT EXISTS receipts (
    receipt_id SERIAL PRIMARY KEY,
    request_id INTEGER REFERENCES repair_requests(request_id) ON DELETE CASCADE,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE,
    part_id INTEGER REFERENCES parts(part_id),
    unit_price DECIMAL(10, 2) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    payment_date DATE
);

-- Заполнение данными

-- Компания
INSERT INTO company (company_name, company_address) VALUES
('ООО "РемонтТехСервис"', 'г. Пермь, ул. Ленина, 25, оф. 312');

-- Поставщики
INSERT INTO suppliers (supplier_name, website) VALUES
('ООО "КомплектДеталь"', 'https://komplektdetail.ru'),
('ИП Запчастин А.В.', 'https://zapchastin.ru'),
('ООО "ЭлектроникаПлюс"', 'https://electronplus.ru'),
('ЗАО "Пермский радиорынок"', 'https://permradio.ru'),
('ООО "СервисКомплект"', 'https://servicekomplekt.ru'),
('ИП Смирнов К.П.', 'https://smirnov-zapchasti.ru'),
('ООО "ТехноДеталь"', 'https://tehnodetal.ru');

-- Клиенты
INSERT INTO clients (full_name, phone, email) VALUES
('Иванов Петр Сергеевич', '+7-912-345-67-89', 'ivanov@mail.ru'),
('Сидорова Анна Владимировна', '+7-922-123-45-67', 'sidorova@yandex.ru'),
('Козлов Дмитрий Игоревич', '+7-902-987-65-43', 'kozlov@gmail.com'),
('Попова Екатерина Алексеевна', '+7-908-555-33-11', 'popova@bk.ru'),
('Морозов Андрей Николаевич', '+7-950-777-44-22', 'morozov@mail.ru'),
('Волкова Ольга Сергеевна', '+7-963-111-22-33', 'volkova@yandex.ru'),
('Новиков Илья Денисович', '+7-919-888-99-00', 'novikov@list.ru');

-- Сотрудники
INSERT INTO employees (company_id, full_name, birth_date, gender, phone, hire_date, position) VALUES
(1, 'Воронин Станислав Михайлович', '1980-05-15', 'мужской', '+7-342-200-11-11', '2010-09-01', 'директор'),
(1, 'Кузнецов Алексей Викторович', '1985-08-22', 'мужской', '+7-342-200-11-12', '2015-03-10', 'мастер'),
(1, 'Смирнова Елена Дмитриевна', '1990-12-05', 'женский', '+7-342-200-11-13', '2018-07-20', 'мастер'),
(1, 'Петров Иван Васильевич', '1988-03-17', 'мужской', '+7-342-200-11-14', '2019-11-01', 'мастер'),
(1, 'Михайлова Татьяна Олеговна', '1992-07-30', 'женский', '+7-342-200-11-15', '2020-04-15', 'администратор'),
(1, 'Федоров Артем Андреевич', '1995-01-25', 'мужской', '+7-342-200-11-16', '2021-06-01', 'мастер'),
(1, 'Васильева Наталья Сергеевна', '1993-09-12', 'женский', '+7-342-200-11-17', '2022-02-10', 'администратор');

-- Устройства
INSERT INTO devices (client_id, device_type, brand_model, serial_number, defect_description) VALUES
(1, 'смартфон', 'Xiaomi Redmi Note 10', 'SN123456789', 'Не включается, не заряжается'),
(2, 'ноутбук', 'ASUS ROG Zephyrus G15', 'SN987654321', 'Полоски на экране'),
(3, 'планшет', 'Samsung Galaxy Tab S7', 'SN555444333', 'Треснут дисплей'),
(4, 'смартфон', 'iPhone 13 Pro', 'SN111222333', 'Не работает кнопка громкости'),
(5, 'бытовая техника', 'Philips Air Fryer HD9216', 'SN777888999', 'Нагревается, но не включается вентилятор'),
(6, 'ноутбук', 'Lenovo ThinkPad T480', 'SN444555666', 'Клавиатура не реагирует'),
(7, 'другое', 'Dyson V15 Vacuum Cleaner', 'SN123789456', 'Не держит заряд аккумулятора');

-- Заявки на ремонт
INSERT INTO repair_requests (device_id, client_id, request_date, client_defect_description, status) VALUES
(1, 1, '2025-01-10', 'Телефон упал, перестал включаться', 'завершен'),
(2, 2, '2025-01-15', 'При запуске игр появляются полосы', 'в работе'),
(3, 3, '2025-01-20', 'Разбит экран, нужна замена', 'принято'),
(4, 4, '2025-01-25', 'Кнопка вверх не нажимается, залипает', 'завершен'),
(5, 5, '2025-02-01', 'Перестал крутить вентилятор', 'в работе'),
(6, 6, '2025-02-05', 'После пролива чая не работают некоторые клавиши', 'принято'),
(7, 7, '2025-02-10', 'Батарея держит 5 минут вместо 40', 'завершен');

-- Запчасти
INSERT INTO parts (supplier_id, part_name, serial_number, manufacturer, part_price, quantity) VALUES
(1, 'Аккумулятор для Xiaomi Redmi Note 10', 'BAT-XM-RN10', 'Xiaomi', 1500.00, 25),
(2, 'Экран для iPhone 13 Pro', 'SCR-IP13P-OLED', 'LG Display', 8500.00, 8),
(3, 'Клавиатура для Lenovo ThinkPad T480', 'KB-LEN-T480', 'Lenovo', 3200.00, 5),
(4, 'Вентилятор для Philips HD9216', 'FAN-PH-HD9216', 'Philips', 1200.00, 10),
(5, 'Матрица для ASUS ROG G15', 'MTX-ASUS-G15', 'AU Optronics', 12500.00, 3),
(6, 'Аккумулятор для Dyson V15', 'BAT-DY-V15', 'Sony', 6800.00, 7),
(7, 'Дисплей для Samsung Tab S7', 'DISP-SAM-TABS7', 'Samsung', 7200.00, 4);

-- Заказы запчастей
INSERT INTO parts_orders (supplier_id, part_id, quantity, total_price, status) VALUES
(1, 1, 15, 22500.00, 'принято'),
(2, 2, 5, 42500.00, 'в ожидании'),
(3, 3, 10, 32000.00, 'принято'),
(4, 4, 8, 9600.00, 'принято'),
(5, 5, 4, 50000.00, 'в ожидании'),
(6, 6, 6, 40800.00, 'принято'),
(7, 7, 3, 21600.00, 'принято');

-- Наряды на ремонт
INSERT INTO work_orders (request_id, master_id, device_id, acceptance_date, completion_date, defect_description, work_description) VALUES
(1, 2, 1, '2025-01-11', '2025-01-15', 'Не включается после падения', 'Замена аккумулятора, восстановление прошивки'),
(2, 3, 2, '2025-01-16', NULL, 'Полоски на экране', 'Диагностика, возможно замена матрицы'),
(3, 4, 3, '2025-01-21', NULL, 'Разбит дисплей', 'Ожидание запчасти'),
(4, 2, 4, '2025-01-26', '2025-01-28', 'Кнопка залипает', 'Чистка контактов, замена тактовой кнопки'),
(5, 5, 5, '2025-02-02', NULL, 'Вентилятор не работает', 'Замена вентилятора'),
(6, 3, 6, '2025-02-06', NULL, 'Пролив чая', 'Сушка, замена клавиатуры'),
(7, 2, 7, '2025-02-11', '2025-02-14', 'Батарея быстро садится', 'Замена аккумулятора');

-- Комплектующие наряда
INSERT INTO work_order_parts (work_order_id, part_id, quantity_used) VALUES
(1, 1, 1),
(2, 5, 1),
(3, 7, 1),
(5, 4, 1),
(6, 3, 1),
(7, 6, 1);

-- Квитанции
INSERT INTO receipts (request_id, client_id, part_id, unit_price, quantity, payment_date) VALUES
(1, 1, 1, 1500.00, 1, '2025-01-15'),
(2, 2, 5, 12500.00, 1, '2025-01-20'),
(3, 3, 7, 7200.00, 1, NULL),
(4, 4, NULL, 800.00, 1, '2025-01-28'),
(5, 5, 4, 1200.00, 1, NULL),
(6, 6, 3, 3200.00, 1, NULL),
(7, 7, 6, 6800.00, 1, '2025-02-14');