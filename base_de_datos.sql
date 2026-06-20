-- ====================================================================
-- EVALUACIÓN SUMATIVA N°2 - ARQUITECTURA MULTI CLOUD (INACAP)
-- CASO 4: "TUCRÉDITO" (FINTECH)
-- INTEGRANTES: JOSE LUIS VENEGAS - JUAN CONTRERAS
-- ====================================================================

-- 1. CREACIÓN Y SELECCIÓN DE LA BASE DE DADOS
CREATE DATABASE IF NOT EXISTS tu_credito_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE tu_credito_db;

-- 2. TABLA DE USUARIOS / CLIENTES
CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    rut VARCHAR(12) NOT NULL UNIQUE, -- Formato: 12.345.678-9
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(100) NOT NULL UNIQUE,
    telefono VARCHAR(15),
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3. TABLA MAESTRA: TIPOS DE CRÉDITO (HIPOTECARIO, CONSUMO)
CREATE TABLE IF NOT EXISTS tipos_credito (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE, -- Coincide con el 'value' del HTML: 'hipotecario' o 'consumo'
    nombre_visible VARCHAR(50) NOT NULL -- Nombre amigable para el usuario
) ENGINE=InnoDB;

-- 4. TABLA DE INSTITUCIONES FINANCIERAS (BANCOS ALIADOS DE CHILE)
CREATE TABLE IF NOT EXISTS instituciones_financieras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    codigo_bancario VARCHAR(10), -- Código oficial SBIF
    activo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

-- 5. TABLA DE OFERTAS Y TASAS DE INTERÉS (LÓGICA DE NEGOCIO Y COMPARATIVA)
CREATE TABLE IF NOT EXISTS ofertas_tasas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    institucion_id INT NOT NULL,
    tipo_credito_id INT NOT NULL,
    plazo_meses INT NOT NULL, -- Estandarizado en meses (ej. 20 años = 240 meses, 25 años = 300 meses)
    tasa_interes_anual DECIMAL(5,2) NOT NULL, -- Ej: 4.50 %
    cae DECIMAL(5,2) NOT NULL, -- Carga Anual Equivalente (Métrica clave de comparación)
    actualizado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (institucion_id) REFERENCES instituciones_financieras(id) ON DELETE CASCADE,
    FOREIGN KEY (tipo_credito_id) REFERENCES tipos_credito(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. TABLA DE HISTORIAL DE SIMULACIONES (AUDITORÍA Y PERSISTENCIA)
CREATE TABLE IF NOT EXISTS simulaciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT DEFAULT NULL, -- NULL permite simulaciones rápidas sin registro obligatorio
    tipo_credito_id INT NOT NULL,
    monto_solicitado DECIMAL(15,2) NOT NULL, -- Monto neto ingresado
    unidad_moneda VARCHAR(5) NOT NULL DEFAULT 'CLP', -- 'CLP' o 'UF' según la selección
    plazo_seleccionado INT NOT NULL, -- Guardado en la unidad respectiva o meses
    fecha_simulacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL,
    FOREIGN KEY (tipo_credito_id) REFERENCES tipos_credito(id)
) ENGINE=InnoDB;


-- ====================================================================
-- SEEDERS (DATOS DE PRUEBA INICIALES BASADOS EN INDEX.HTML)
-- ====================================================================

-- Insertar Tipos de Crédito mapeados directamente desde las opciones del formulario
INSERT INTO tipos_credito (codigo, nombre_visible) VALUES 
('hipotecario', 'Crédito Hipotecario'),
('consumo', 'Crédito de Consumo');

-- Insertar principales entidades financieras operando en el mercado chileno
INSERT INTO instituciones_financieras (nombre, codigo_bancario) VALUES 
('Banco de Chile', '001'),
('Santander Chile', '037'),
('Banco Estado', '012'),
('BCI', '016');

-- Insertar matriz de Tasas y CAE referenciales para las simulaciones de la Landing
-- Hipotecarios mapeados a 20 años (240 meses) y 25 años (300 meses)
-- Consumos mapeados a 36 meses y 48 meses
INSERT INTO ofertas_tasas (institucion_id, tipo_credito_id, plazo_meses, tasa_interes_anual, cae) VALUES 
-- Hipotecarios 20 años (240 meses)
(1, 1, 240, 4.20, 4.80),
(2, 1, 240, 3.95, 4.50), -- Mejor tasa Hipotecaria 20a
(3, 1, 240, 4.50, 5.10),
-- Hipotecarios 25 años (300 meses)
(1, 1, 300, 4.40, 5.00),
(2, 1, 300, 4.15, 4.70),
(4, 1, 300, 4.30, 4.90),
-- Consumo 36 meses
(1, 2, 36, 12.50, 14.20),
(4, 2, 36, 11.80, 13.10), -- Mejor tasa Consumo 36m
-- Consumo 48 meses
(2, 2, 48, 13.10, 15.00),
(3, 2, 48, 12.90, 14.60);