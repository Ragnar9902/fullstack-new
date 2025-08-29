-- Script de creación de la base de datos y tablas (DDL) para MySQL
DROP DATABASE asset_management;
CREATE DATABASE asset_management;
-- Crear la base de datos
CREATE DATABASE IF NOT EXISTS asset_management;
USE asset_management;

-- Tabla: companies

CREATE TABLE companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
-- Tabla: categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Tabla: areas
CREATE TABLE areas (
    area_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    company_id INT NOT NULL,
    CONSTRAINT fk_area_company FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE
);

-- Tabla: locations
CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    area_id INT NOT NULL,
    CONSTRAINT fk_location_area FOREIGN KEY (area_id) REFERENCES areas(area_id) ON DELETE CASCADE
);

-- Tabla: employees
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(100),
    company_id INT NOT NULL,
    CONSTRAINT fk_employee_company FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE
);

-- Tabla: assets
INSERT INTO user (username, password) 
VALUES ('testuser', '$2b$10$cSfgtoi04TPcY8/iHzK3J.fPdkZZeYQsB8SAsBcR4xjLSJ5igOt5e');
show tables;
drop table asset_history;
drop table asset_assignments;
drop table assets; 
CREATE TABLE assets (
    asset_id INT AUTO_INCREMENT PRIMARY KEY,
    description TEXT NOT NULL,
    acquisition_date DATE,
    update_date DATE default (current_date()), 
    cost DECIMAL(10,2),
    current_value DECIMAL(10,2),
    status ENUM('active', 'disposed', 'transferred') DEFAULT 'active',
    company_id INT NOT NULL,
    category_id INT NOT NULL,
    CONSTRAINT fk_asset_company FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE,
    CONSTRAINT fk_asset_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);

-- Tabla: asset_assignments (historial de asignaciones)
CREATE TABLE asset_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    asset_id INT NOT NULL,
    employee_id INT NOT NULL,
    area_id INT NOT NULL,
    location_id INT NOT NULL,
    start_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    end_date DATE,
    CONSTRAINT fk_assignment_asset FOREIGN KEY (asset_id) REFERENCES assets(asset_id) ON DELETE CASCADE,
    CONSTRAINT fk_assignment_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id) ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_area FOREIGN KEY (area_id) REFERENCES areas(area_id) ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_location FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE RESTRICT,
    CONSTRAINT chk_dates CHECK (end_date IS NULL OR end_date > start_date)
);

-- Tabla: asset_history (auditoría)
CREATE TABLE asset_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    asset_id INT NOT NULL,
    event_type ENUM('create', 'update', 'transfer', 'disposal') NOT NULL,
    event_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details TEXT,
    user_id INT,  -- Podría referenciar a una tabla de usuarios si se expande
    CONSTRAINT fk_history_asset FOREIGN KEY (asset_id) REFERENCES assets(asset_id) ON DELETE CASCADE
);

-- Índices para optimización
CREATE INDEX idx_asset_company ON assets(company_id);
CREATE INDEX idx_assignment_asset ON asset_assignments(asset_id);
CREATE INDEX idx_history_asset ON asset_history(asset_id);

-- Trigger: Registrar creación de activo en historial
DELIMITER //
CREATE TRIGGER trg_asset_create
AFTER INSERT ON assets
FOR EACH ROW
BEGIN
    INSERT INTO asset_history (asset_id, event_type, details, user_id)
    VALUES (NEW.asset_id, 'create', CONCAT('Activo creado: ', NEW.description), NULL);
END //
DELIMITER ;

-- Trigger: Registrar traslado (al actualizar end_date en assignment)
DELIMITER //
CREATE TRIGGER trg_assignment_transfer
AFTER UPDATE ON asset_assignments
FOR EACH ROW
BEGIN
    IF OLD.end_date IS NULL AND NEW.end_date IS NOT NULL THEN
        INSERT INTO asset_history (asset_id, event_type, details, user_id)
        VALUES (OLD.asset_id, 'transfer', CONCAT('Traslado desde asignación ', OLD.assignment_id), NULL);
    END IF;
END //
DELIMITER ;

-- Crear el trigger para registrar actualizaciones en assets y actualizar update_date
DELIMITER //
CREATE TRIGGER trg_asset_update
AFTER UPDATE ON assets
FOR EACH ROW
BEGIN
    -- Construir detalles de los cambios
    DECLARE change_details TEXT;
    SET change_details = '';

    -- Comparar campos para detectar cambios
    IF OLD.description != NEW.description THEN
        SET change_details = CONCAT(change_details, 'Descripción cambió de "', OLD.description, '" a "', NEW.description, '"; ');
    END IF;
    IF OLD.acquisition_date != NEW.acquisition_date THEN
        SET change_details = CONCAT(change_details, 'Fecha de adquisición cambió de ', OLD.acquisition_date, ' a ', NEW.acquisition_date, '; ');
    END IF;
    IF OLD.cost != NEW.cost THEN
        SET change_details = CONCAT(change_details, 'Costo cambió de ', OLD.cost, ' a ', NEW.cost, '; ');
    END IF;
    IF OLD.current_value != NEW.current_value THEN
        SET change_details = CONCAT(change_details, 'Valor actual cambió de ', OLD.current_value, ' a ', NEW.current_value, '; ');
    END IF;
    IF OLD.status != NEW.status THEN
        SET change_details = CONCAT(change_details, 'Estado cambió de ', OLD.status, ' a ', NEW.status, '; ');
    END IF;
    IF OLD.company_id != NEW.company_id THEN
        SET change_details = CONCAT(change_details, 'Compañía cambió de ID ', OLD.company_id, ' a ID ', NEW.company_id, '; ');
    END IF;

    -- Insertar en asset_history si hubo cambios
    IF change_details != '' THEN
        INSERT INTO asset_history (asset_id, event_type, event_date, details, user_id)
        VALUES (NEW.asset_id, 'update', CURRENT_TIMESTAMP, change_details, NULL);
    END IF;

    -- Actualizar update_date en assets
    UPDATE assets
    SET update_date = CURRENT_TIMESTAMP
    WHERE asset_id = NEW.asset_id;
END //
DELIMITER ;

show tables;
select * from assets;