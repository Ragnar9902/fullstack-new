-- Listado de activos con filtros y ordenamiento dinámico
SELECT 
    a.asset_id,
    a.description,
    a.acquisition_date,
    a.cost,
    a.current_value,
    a.status,
    c.name AS company_name,
    ar.name AS area_name,
    l.name AS location_name,
    CONCAT(e.first_name, ' ', e.last_name) AS custodian_name
FROM 
    assets a
    INNER JOIN companies c ON a.company_id = c.company_id
    LEFT JOIN asset_assignments aa ON a.asset_id = aa.asset_id 
        AND aa.end_date IS NULL  -- Solo la asignación actual
    LEFT JOIN areas ar ON aa.area_id = ar.area_id
    LEFT JOIN locations l ON aa.location_id = l.location_id
    LEFT JOIN employees e ON aa.employee_id = e.employee_id
WHERE 
    -- Filtros dinámicos (parámetros opcionales)
    (NULLIF(?, 0) IS NULL OR a.company_id = ?)  -- Filtro por compañía
    AND (NULLIF(?, 0) IS NULL OR aa.area_id = ?)  -- Filtro por área
    AND (NULLIF(?, 0) IS NULL OR aa.location_id = ?)  -- Filtro por ubicación
    AND (NULLIF(?, 0) IS NULL OR aa.employee_id = ?)  -- Filtro por custodio
    AND (NULLIF(?, '') IS NULL OR a.status = ?)  -- Filtro por estado
    AND (NULLIF(?, '0000-00-00') IS NULL OR a.acquisition_date >= ?)  -- Fecha inicio
    AND (NULLIF(?, '0000-00-00') IS NULL OR a.acquisition_date <= ?)  -- Fecha fin
ORDER BY 
    -- Ordenamiento dinámico (por ejemplo, por description, cost, etc.)
    CASE 
        WHEN ? = 'description_asc' THEN a.description
        WHEN ? = 'cost_asc' THEN a.cost
        WHEN ? = 'current_value_asc' THEN a.current_value
        WHEN ? = 'acquisition_date_asc' THEN a.acquisition_date
    END ASC,
    CASE 
        WHEN ? = 'description_desc' THEN a.description
        WHEN ? = 'cost_desc' THEN a.cost
        WHEN ? = 'current_value_desc' THEN a.current_value
        WHEN ? = 'acquisition_date_desc' THEN a.acquisition_date
    END DESC
LIMIT ? OFFSET ?;

-- Activos creados en el último mes, agrupados por categoría

SELECT 
    c.name AS category,
    COUNT(*) AS asset_count,
    SUM(a.cost) AS total_cost
FROM 
    assets a
    INNER JOIN categories c ON a.category_id = c.category_id
WHERE 
    a.acquisition_date >= DATE_SUB(CURRENT_DATE, INTERVAL 1 MONTH)
    AND a.acquisition_date <= CURRENT_DATE
GROUP BY 
    c.category_id, c.name
ORDER BY 
    total_cost DESC;
    
-- custodio por area

SELECT 
    ar.name AS area_name,
    c.name AS company_name,
    CONCAT(e.first_name, ' ', e.last_name) AS custodian_name,
    COUNT(DISTINCT aa.asset_id) AS assigned_assets
FROM 
    areas ar
    INNER JOIN companies c ON ar.company_id = c.company_id
    LEFT JOIN asset_assignments aa ON ar.area_id = aa.area_id 
        AND aa.end_date IS NULL  -- Solo asignaciones actuales
    LEFT JOIN employees e ON aa.employee_id = e.employee_id
GROUP BY 
    ar.area_id, ar.name, c.name, e.employee_id, e.first_name, e.last_name
ORDER BY 
    ar.name, custodian_name;

-- valor total de activos por area

SELECT 
    ar.name AS area_name,
    c.name AS company_name,
    sum(a.cost) AS VALOR_ACTIVOS
FROM 
    areas ar
    INNER JOIN companies c ON ar.company_id = c.company_id
    LEFT JOIN asset_assignments aa ON ar.area_id = aa.area_id 
       -- AND aa.end_date IS NULL  -- Solo asignaciones actuales
    LEFT JOIN assets a ON a.asset_id = aa.asset_id
GROUP BY 
    ar.area_id, ar.name, c.name
ORDER BY 
    ar.name ;
    
-- ultima fecha de creacion de activos

SELECT 
    MAX(a.acquisition_date) AS last_creation_date
FROM 
    assets a;
    
-- inventario disponible por tipo de archivo

SELECT 
    c.name AS asset_type,
    COUNT(*) AS available_count
FROM 
    assets a
    INNER JOIN categories c ON a.category_id = c.category_id
WHERE 
    a.status = 'active'
GROUP BY 
    c.category_id, c.name
ORDER BY 
    available_count DESC;

 