-- Script de inserciones de datos de prueba (DML) para MySQL

USE asset_management;

-- Inserciones en companies
INSERT INTO company (name) VALUES ('Empresa Olimpia');
INSERT INTO company (name) VALUES ('Empresa isimo');

-- Inserciones en categorias
INSERT INTO category (name) VALUES ('Productos');
INSERT INTO category (name) VALUES ('Servicios');

-- Inserciones en areas (para Empresa A y B)
INSERT INTO area (name, companyId) VALUES ('Departamento IT', 1);
INSERT INTO area (name, companyId) VALUES ('Departamento Finanzas', 1);
INSERT INTO area (name, companyId) VALUES ('Departamento HR', 2);

-- Inserciones en locations (para áreas)
select * from location;
INSERT INTO location (name, areaId) VALUES ('Oficina Central', 1);
INSERT INTO location (name, areaId) VALUES ('Sala de Servidores', 1);
INSERT INTO location (name, areaId) VALUES ('Oficina Remota', 3);

-- Inserciones en employees (custodios)
select * from location;
INSERT INTO employee (firstName, lastName, position, companyId) VALUES ('Juan', 'Pérez', 'IT Manager', 1);
INSERT INTO employee (firstName, lastName, position, companyId) VALUES ('María', 'Gómez', 'Financiera', 1);
INSERT INTO employee (firstName, lastName, position, companyId) VALUES ('Carlos', 'López', 'HR Specialist', 2);

-- Inserciones en assets
INSERT INTO assets (description, acquisition_date, cost, current_value, status, company_id, category_id)
VALUES ('Laptop Dell XPS', '2024-01-15', 1500.00, 1200.00, 'active', 1, 1);
INSERT INTO assets (description, acquisition_date, cost, current_value, status, company_id, category_id)
VALUES ('Servidor HP', '2023-06-20', 5000.00, 4000.00, 'active', 1, 1);
INSERT INTO assets (description, acquisition_date, cost, current_value, status, company_id, category_id)
VALUES ('Escritorio Oficina', '2024-03-10', 300.00, 250.00, 'active', 2, 1);

-- Inserciones en asset_assignments (asignaciones iniciales, actuales con end_date NULL)
INSERT INTO asset_assignments (asset_id, employee_id, area_id, location_id, start_date)
VALUES (1, 1, 1, 1, '2024-01-15');  -- Laptop a Juan en IT, Oficina Central
INSERT INTO asset_assignments (asset_id, employee_id, area_id, location_id, start_date)
VALUES (2, 1, 1, 2, '2023-06-20');  -- Servidor a Juan en IT, Sala de Servidores
INSERT INTO asset_assignments (asset_id, employee_id, area_id, location_id, start_date)
VALUES (3, 3, 3, 3, '2024-03-10');  -- Escritorio a Carlos en HR, Oficina Remota

-- Inserciones en asset_history (ejemplos de eventos)
INSERT INTO asset_history (asset_id, event_type, event_date, details, user_id)
VALUES (1, 'create', '2024-01-15 10:00:00', 'Activo creado e asignado inicialmente', NULL);
INSERT INTO asset_history (asset_id, event_type, event_date, details, user_id)
VALUES (2, 'update', '2024-08-01 14:30:00', 'Actualización de valor actual por depreciación', NULL);
INSERT INTO asset_history (asset_id, event_type, event_date, details, user_id)
VALUES (3, 'transfer', '2024-05-20 09:00:00', 'Traslado a nueva ubicación', NULL);

select * from assets ;