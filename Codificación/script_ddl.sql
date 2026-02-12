-- ============================================
-- ESQUEMA FÍSICO PARA GESTIÓN DE MISIONES ESA
-- Sistema Gestor: MySQL
-- ============================================

-- SustituiR xxx por la iniciales del ALUMN@
DROP DATABASE IF  EXISTS agencia_esa_ejp;  
CREATE DATABASE if not exists agencia_esa_ejp;
USE agencia_esa_ejp;
fecha: 22/01/26
-- ============================================
-- TABLA: T_NAVE
-- ============================================
DROP TABLE IF EXISTS T_NAVE;
CREATE TABLE T_NAVE (
    codigo CHAR(12) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(20) CHECK (tipo IN ('Transporte', 'Reconocimiento', 'Científica', 'Mantenimiento')) NOT NULL,
    capacidad_tripulacion SMALLINT NOT NULL CHECK (capacidad_tripulacion > 0),
    autonomia_dias SMALLINT NOT NULL CHECK (autonomia_dias > 0)
)COMMENT = 'Naves espaciales disponibles para misiones';

-- ============================================
-- TABLA: T_CUERPO_CELESTE
-- ============================================
DROP TABLE IF EXISTS T_CUERPO_CELESTE;
CREATE TABLE T_CUERPO_CELESTE (
    identificador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    tipo VARCHAR(20) NOT NULL,
    gravedad_superficie_ms2 DECIMAL(8,4) NOT NULL,
    CONSTRAINT CHK_TIPO_CUERPO CHECK (tipo IN ('Planeta', 'Satélite', 'Asteroide', 'Planetoide')),
    CONSTRAINT CHK_GRAVEDAD_CUERPO CHECK (gravedad_superficie_ms2 >= 0)
)COMMENT = 'Cuerpos celestes destino de las misiones';

-- ============================================
-- TABLA: T_BASE
-- ============================================
DROP TABLE IF EXISTS T_BASE;
CREATE TABLE T_BASE (
    identificador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    funcion_principal VARCHAR(20) NOT NULL,
    fecha_establecimiento DATE NOT NULL,
    estado VARCHAR(20) NOT NULL,
	id_cuerpo INT NOT NULL,
    CONSTRAINT CHK_FUNCION_BASE CHECK (funcion_principal IN ('Investigación', 'Logística', 'Control')),		
    CONSTRAINT CHK_ESTADO_BASE CHECK (estado IN ('Operativa', 'Mantenimiento', 'Expandible')),
	CONSTRAINT FK_BASE_CUERPO
		FOREIGN KEY (id_cuerpo) REFERENCES T_CUERPO_CELESTE(identificador)
)COMMENT = 'Bases espaciales establecidas';

-- ============================================
-- TABLA: T_GENERADOR_PRINCIPAL
-- ============================================
DROP TABLE IF EXISTS T_GENERADOR_PRINCIPAL;
CREATE TABLE T_GENERADOR_PRINCIPAL (
    identificador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    potencia_mw DECIMAL(10,2) NOT NULL CHECK (potencia_mw > 0),
    id_base INT,
	CONSTRAINT UK_BASE_GENERADOR UNIQUE(id_base),	
    CONSTRAINT CHK_TIPO_GENERADOR CHECK (tipo IN ('Nuclear', 'Solar', 'Geotérmica')),		
	CONSTRAINT FK_GENERADOR_BASE 
		FOREIGN KEY (id_base) REFERENCES T_BASE(identificador)
)COMMENT = 'Generadores de energía principal';

-- ============================================
-- TABLA: T_TRIPULANTE
-- ============================================
DROP TABLE IF EXISTS T_TRIPULANTE;
CREATE TABLE T_TRIPULANTE (
    numero_tripulante INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    identificador_esa INT NOT NULL,
    nivel_experiencia INT NOT NULL,
    especialidad VARCHAR(20) NOT NULL,
    fecha_ingreso_esa DATE NOT NULL,
	CONSTRAINT UK_IDESA_TRIPULANTE UNIQUE(identificador_esa),	
    CONSTRAINT CHK_ESPECIALIDAD_TRIPULANTE CHECK (especialidad IN ('Pilotaje', 'Ingeniería', 'Medicina', 'Geología', 'Comunicaciones')),	
    CONSTRAINT CHK_NIVELEXP_TRIPULANTE CHECK (nivel_experiencia BETWEEN 1 AND 5)
)COMMENT = 'Personal de la ESA asignado a misiones';

-- ============================================
-- TABLA: T_MISION
-- ============================================
DROP TABLE IF EXISTS T_MISION;
CREATE TABLE T_MISION (
   identificador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    cod_nave CHAR(12) NOT NULL,
    id_cuerpo_celeste INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin_estimado DATE NOT NULL,
    fecha_fin DATE NULL,
    estado VARCHAR(20) NOT NULL,
    objetivo_principal TEXT NOT NULL,
    presupuesto_asignado INT NOT NULL,
    CONSTRAINT CHK_ESTADO_MISION CHECK (estado IN ('Planificada', 'En curso', 'Completada', 'Cancelada')),
    CONSTRAINT CHK_PRESUPUESTO_MISION CHECK (presupuesto_asignado >= 0),
    CONSTRAINT CHK_FECHAS_MISION CHECK (fecha_fin_estimado >= fecha_inicio),
    CONSTRAINT CHK_FECHA_FIN_REAL CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT CHK_MISION_NAVE UNIQUE (cod_nave, id_cuerpo_celeste, fecha_inicio),   
    CONSTRAINT FK_MISION_NAVE 
		FOREIGN KEY (cod_nave) REFERENCES T_NAVE(codigo)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT FK_MISION_CUERPO 
		FOREIGN KEY (id_cuerpo_celeste) REFERENCES T_CUERPO_CELESTE(identificador)
        ON DELETE RESTRICT ON UPDATE CASCADE
)COMMENT = 'Misiones espaciales planificadas y ejecutadas';

-- ============================================
-- TABLA: T_TRIPULANTE_MISION
-- ============================================
DROP TABLE IF EXISTS T_TRIPULANTE_MISION;
CREATE TABLE T_TRIPULANTE_MISION (
    id_mision INT ,
    num_tripulante INT,
    rol VARCHAR(50) NOT NULL,
    PRIMARY KEY (id_mision, num_tripulante),
    CONSTRAINT FK_TRIP_MISION_MISION FOREIGN KEY (id_mision) 
        REFERENCES T_MISION(identificador)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_TRIP_MISION_TRIP FOREIGN KEY (num_tripulante) 
        REFERENCES T_TRIPULANTE(numero_tripulante)
        ON DELETE RESTRICT ON UPDATE CASCADE
)COMMENT = 'Asignación de tripulantes a misiones';



-- ============================================
-- INSERCIÓN DE NAVES
-- ============================================

INSERT INTO T_NAVE (codigo, nombre, tipo, capacidad_tripulacion, autonomia_dias) VALUES
-- Naves de Transporte (4)
('ESA-TRANS-01', 'Hércules', 'Transporte', 12, 180),
('ESA-TRANS-02', 'Atlas', 'Transporte', 8, 150),
('ESA-TRANS-03', 'Prometeo', 'Transporte', 15, 200),
('ESA-TRANS-04', 'Titán', 'Transporte', 10, 165),
-- Naves Científicas (3)
('ESA-SCIEN-01', 'Galileo', 'Científica', 6, 90),
('ESA-SCIEN-02', 'Curiosity', 'Científica', 5, 120),
('ESA-SCIEN-03', 'Hubble-ESA', 'Científica', 4, 75),
-- Naves de Reconocimiento (2)
('ESA-RECON-01', 'Explorador', 'Reconocimiento', 3, 60),
('ESA-RECON-02', 'Vigía', 'Reconocimiento', 2, 45),
-- Naves de Mantenimiento (1)
('ESA-MANT-01', 'Hephaestus', 'Mantenimiento', 4, 100);

-- ============================================
-- INSERCIÓN DE CUERPOS CELESTES
-- ============================================

INSERT INTO T_CUERPO_CELESTE (nombre, tipo, gravedad_superficie_ms2) VALUES
('Marte', 'Planeta', 3.7200),
('Luna', 'Satélite', 1.6200),
('Europa', 'Satélite', 1.3150),
('Ceres', 'Planetoide', 0.2800),
('Psyche', 'Asteroide', 0.1500);


-- ============================================
-- INSERCIÓN DE BASES
-- ============================================

INSERT INTO T_BASE (nombre, funcion_principal, fecha_establecimiento, estado, id_cuerpo) VALUES
-- 4 BASES EN LA LUNA (id_cuerpo = 2)
('Base Lunar Alpha', 'Investigación', '2030-07-15', 'Operativa', 2),
('Puerto Lunar Armstrong', 'Logística', '2032-03-22', 'Operativa', 2),
('Estación Selene', 'Control', '2033-11-08', 'Operativa', 2),
('Outpost Copernicus', 'Investigación', '2035-05-30', 'Expandible', 2),
-- 3 BASES EN MARTE (id_cuerpo = 1)
('Base Marciana Ares', 'Investigación', '2034-09-12', 'Operativa', 1),
('Puerto Marciano Schiaparelli', 'Logística', '2036-02-28', 'Operativa', 1),
('Estación Olympus', 'Control', '2037-08-15', 'Mantenimiento', 1),
-- 2 BASES EN EUROPA (id_cuerpo = 3)
('Base Europa Explorer', 'Investigación', '2038-04-10', 'Operativa', 3),
('Estación Galilea', 'Control', '2039-12-01', 'Expandible', 3),
-- 1 BASE EN CERES (id_cuerpo = 4)
('Base Ceres Minerva', 'Investigación', '2040-06-18', 'Operativa', 4),
-- 1 BASE EN PSYCHE (id_cuerpo = 5)
('Estación Psyche Metallum', 'Investigación', '2041-01-25', 'Operativa', 5);

-- ============================================
-- INSERCIÓN DE GENERADORES PRINCIPALES
-- ============================================

INSERT INTO T_GENERADOR_PRINCIPAL (nombre, tipo, potencia_mw, id_base) VALUES
-- GENERADORES PARA BASES LUNARES (4)
('Generador Alpha-Lunar', 'Nuclear', 50.00, 1),
('Generador Armstrong-Log', 'Solar', 35.50, 2),
('Generador Selene-Control', 'Nuclear', 45.75, 3),
('Generador Copernicus-Out', 'Solar', 28.25, 4),
-- GENERADORES PARA BASES MARCIANAS (3)
('Generador Ares-Mars', 'Nuclear', 75.00, 5),
('Generador Schiaparelli-Port', 'Nuclear', 60.50, 6),
('Generador Olympus-Station', 'Geotérmica', 40.25, 7),
-- GENERADORES PARA BASES EN EUROPA (2)
('Generador Europa-Explorer', 'Nuclear', 55.75, 8),
('Generador Galilea-Station', 'Nuclear', 42.00, 9),
-- GENERADOR PARA CERES (1)
('Generador Ceres-Minerva', 'Solar', 22.50, 10),
-- GENERADOR PARA PSYCHE (1)
('Generador Psyche-Metallum', 'Nuclear', 38.00, 11);


-- 20 tripulantes reales-ish (nombres de astronautas europeos / españoles incluidos)
INSERT INTO T_TRIPULANTE (nombre, apellidos, identificador_esa, nivel_experiencia, especialidad, fecha_ingreso_esa) VALUES
('Samantha', 'Cristoforetti',              2001, 5, 'Pilotaje',     '2009-05-01'),
('Thomas',   'Pesquet',                    2002, 5, 'Pilotaje',     '2009-05-01'),
('Alexander','Gerst',                      2003, 5, 'Ingeniería',   '2009-05-01'),
('Luca',     'Parmitano',                  2004, 5, 'Ingeniería',   '2009-05-01'),
('Andreas',  'Mogensen',                   2005, 4, 'Pilotaje',     '2009-05-01'),
('Matthias', 'Maurer',                     2006, 4, 'Ingeniería',   '2015-05-01'),
('Raphaël',  'Liégeois',                   2007, 1, 'Ingeniería',   '2022-11-23'),
('Sophie',   'Adenot',                     2008, 1, 'Pilotaje',     '2022-11-23'),
('Rosemary', 'Coogan',                     2009, 1, 'Ingeniería',   '2022-11-23'),
('Marcus',   'Wandt',                      2010, 1, 'Pilotaje',     '2022-11-23'),
('Sławosz',  'Uznański',                   2011, 1, 'Ingeniería',   '2022-11-23'),
('Marco',    'Sieber',                     2012, 1, 'Ingeniería',   '2022-11-23'),
('Meganne',  'Christian',                  2013, 1, 'Comunicaciones','2022-11-23'),
('Anthea',   'Comellini',                  2014, 1, 'Medicina',     '2022-11-23'),
('Carmen',   'Possnig',                    2015, 1, 'Geología',     '2022-11-23'),
('Pablo',    'Álvarez Fernández',          2016, 1, 'Ingeniería',   '2022-11-23'),
('Sara',     'García Alonso',              2017, 1, 'Medicina',     '2022-11-23'),
('Nicola',   'Winter',                     2018, 1, 'Ingeniería',   '2022-11-23'),
('John',     'McFall',                     2019, 1, 'Comunicaciones','2022-11-23'),
('Paolo',    'Nespoli',                    2020, 5, 'Ingeniería',   '1998-05-01');

-- ===========================
-- MISIONES 
-- ===========================
INSERT INTO T_MISION 
(nombre, cod_nave, id_cuerpo_celeste, fecha_inicio, fecha_fin_estimado, fecha_fin, estado, objetivo_principal, presupuesto_asignado)
VALUES
-- LUNA (12 misiones)
('Reabastecimiento Armstrong I', 'ESA-TRANS-01', 2, '2031-02-14','2031-03-10',NULL,'En curso','Transporte de suministros a Base Lunar Alpha',12500000),
('Calibración Selene I', 'ESA-SCIEN-01', 2, '2031-05-01','2031-06-20','2031-06-18','Completada','Calibración de sensores espectrales',8400000),
('Cartografiado Armstrong I', 'ESA-RECON-01', 2, '2032-01-10','2032-02-05',NULL,'Planificada','Cartografiado de zonas de expansión en Armstrong',5200000),
('Mantenimiento Selene I', 'ESA-MANT-01', 2, '2032-04-02','2032-04-30',NULL,'En curso','Mantenimiento estructural de Estación Selene',3300000),
('Despliegue Comunicaciones Luna', 'ESA-TRANS-02', 2, '2033-02-12','2033-03-01','2033-02-28','Completada','Despliegue de antena de comunicaciones lunar',9800000),
('Estudio Térmico Copernicus', 'ESA-SCIEN-02', 2, '2033-09-12','2033-11-25',NULL,'Planificada','Análisis térmico del cráter Copernicus',9100000),
('Reconocimiento Subsuelo Luna', 'ESA-RECON-02', 2, '2034-03-18','2034-04-10',NULL,'En curso','Reconocimiento de túneles subterráneos',6100000),
('Estudio Polvo Lunar', 'ESA-SCIEN-03', 2, '2034-09-01','2034-10-20',NULL,'Planificada','Estudio de polvo lunar y su carga electrostática',7400000),
('Transporte Módulos Luna I', 'ESA-TRANS-03', 2, '2035-01-15','2035-02-10','2035-02-09','Completada','Traslado de estructuras para nuevo módulo',15000000),
('Refuerzo Logístico Selene II', 'ESA-TRANS-04', 2, '2035-04-10','2035-04-30',NULL,'En curso','Resfuerzo logístico para equipos de perforación',12900000),
('Mantenimiento Armstrong II', 'ESA-MANT-01', 2, '2036-02-01','2036-02-20',NULL,'Planificada','Revisión del generador Armstrong-Log',4500000),
('Mediciones Polares Luna', 'ESA-SCIEN-01', 2, '2036-06-12','2036-07-30',NULL,'Planificada','Mediciones de radiación en zonas polares',10500000),
-- MARTE (8 misiones)
('Reabastecimiento Ares I', 'ESA-TRANS-02', 1, '2034-03-15','2034-04-20','2034-04-18','Completada','Entrega de repuestos en Base Ares',18750000),
('Atmósfera Olympus I', 'ESA-SCIEN-03', 1, '2034-10-01','2034-12-15',NULL,'Planificada','Estudio atmosférico marciano en Olympus',14200000),
('Reconocimiento Schiaparelli', 'ESA-RECON-02', 1, '2035-02-05','2035-02-28',NULL,'En curso','Inspección de zonas sísmicas en Schiaparelli',6000000),
('Perforación Profunda Ares II', 'ESA-TRANS-04', 1, '2036-06-18','2036-07-10','2036-07-08','Completada','Refuerzo de equipos de perforación profunda',15900000),
('Mantenimiento Olympus I', 'ESA-MANT-01', 1, '2037-03-20','2037-04-25',NULL,'Planificada','Mantenimiento del generador geotérmico',7200000),
('Evacuación Marciana Preventiva', 'ESA-TRANS-01', 1, '2038-01-14','2038-02-09',NULL,'Cancelada','Evacuación por tormenta marciana severa',9500000),
('Análisis Muestras Ares II', 'ESA-SCIEN-02', 1, '2038-09-10','2038-11-20',NULL,'En curso','Análisis químico de muestras recogidas',11000000),
('Cartografiado Térmico Cañones', 'ESA-SCIEN-01', 1, '2039-02-04','2039-03-18',NULL,'Planificada','Cartografiado térmico de cañones marcianos',9800000),
-- EUROPA (2 misiones)
('Criogenia Europa I', 'ESA-SCIEN-01', 3, '2039-07-05','2039-09-01','2039-08-29','Completada','Estudio criogénico del hielo superficial',23100000),
('Transporte Equipo Criogénico', 'ESA-TRANS-03', 3, '2040-01-12','2040-02-10',NULL,'En curso','Transporte de equipamiento criogénico',17800000),
-- CERES (2 misiones)
('Cavidades Ceres I', 'ESA-RECON-02', 4, '2041-03-18','2041-04-04','2041-04-03','Completada','Exploración de cavidades subsuperficiales',7700000),
('Mineralogía Ceres II', 'ESA-SCIEN-03', 4, '2041-11-01','2042-01-10',NULL,'Planificada','Caracterización mineralógica del regolito',18900000),
-- PSYCHE (1 misión)
('Metalurgia Psyche I', 'ESA-SCIEN-02', 5, '2043-02-10','2043-04-05',NULL,'Planificada','Mediciones térmicas en zonas metálicas ricas en hierro-níquel',18400000);

-- ============================================
-- TRIPULACIÓN POR MISIÓN
-- ============================================
-- Misión 1 (Luna)
INSERT INTO T_TRIPULANTE_MISION VALUES
(1, 1, 'Piloto'),
(1, 4, 'Ingeniero'),
(1, 17, 'Comunicaciones');

-- Misión 2
INSERT INTO T_TRIPULANTE_MISION VALUES
(2, 2, 'Piloto'),
(2, 6, 'Ingeniero'),
(2, 7, 'Especialista Científico');

-- Misión 3
INSERT INTO T_TRIPULANTE_MISION VALUES
(3, 5, 'Piloto'),
(3, 12, 'Ingeniero'),
(3, 13, 'Comunicaciones');

-- Misión 4
INSERT INTO T_TRIPULANTE_MISION VALUES
(4, 1, 'Piloto'),
(4, 4, 'Ingeniero'),
(4, 16, 'Médico');

-- Misión 5
INSERT INTO T_TRIPULANTE_MISION VALUES
(5, 2, 'Piloto'),
(5, 8, 'Ingeniero'),
(5, 15, 'Especialista Científico');

-- Misión 6
INSERT INTO T_TRIPULANTE_MISION VALUES
(6, 5, 'Piloto'),
(6, 6, 'Ingeniero'),
(6, 10, 'Piloto'),
(6, 11, 'Ingeniero');

-- Misión 7
INSERT INTO T_TRIPULANTE_MISION VALUES
(7, 1, 'Piloto'),
(7, 9, 'Ingeniero'),
(7, 14, 'Médico');

-- Misión 8
INSERT INTO T_TRIPULANTE_MISION VALUES
(8, 2, 'Piloto'),
(8, 6, 'Ingeniero'),
(8, 7, 'Especialista Científico'),
(8, 17, 'Comunicaciones');

-- Misión 9
INSERT INTO T_TRIPULANTE_MISION VALUES
(9, 3, 'Piloto'),
(9, 4, 'Ingeniero');

-- Misión 10
INSERT INTO T_TRIPULANTE_MISION VALUES
(10, 5, 'Piloto'),
(10, 12, 'Ingeniero'),
(10, 13, 'Comunicaciones');

-- Misión 11
INSERT INTO T_TRIPULANTE_MISION VALUES
(11, 10, 'Piloto'),
(11, 6, 'Ingeniero');

-- Misión 12 (Marte)
INSERT INTO T_TRIPULANTE_MISION VALUES
(12, 1, 'Piloto'),
(12, 4, 'Ingeniero'),
(12, 16, 'Médico');

-- Misión 13
INSERT INTO T_TRIPULANTE_MISION VALUES
(13, 2, 'Piloto'),
(13, 3, 'Ingeniero'),
(13, 9, 'Ingeniero'),
(13, 17, 'Comunicaciones');

-- Misión 14
INSERT INTO T_TRIPULANTE_MISION VALUES
(14, 5, 'Piloto'),
(14, 12, 'Ingeniero'),
(14, 7, 'Especialista Científico');

-- Misión 15
INSERT INTO T_TRIPULANTE_MISION VALUES
(15, 1, 'Piloto'),
(15, 6, 'Comunicaciones'),
(15, 14, 'Médico');

-- Misión 16
INSERT INTO T_TRIPULANTE_MISION VALUES
(16, 3, 'Piloto'),
(16, 11, 'Ingeniero');

-- Misión 17
INSERT INTO T_TRIPULANTE_MISION VALUES
(17, 2, 'Piloto'),
(17, 4, 'Ingeniero'),
(17, 7, 'Especialista Científico');

-- Misión 18 (Europa)
INSERT INTO T_TRIPULANTE_MISION VALUES
(18, 5, 'Piloto'),
(18, 6, 'Ingeniero'),
(18, 15, 'Especialista Científico');

-- Misión 19
INSERT INTO T_TRIPULANTE_MISION VALUES
(19, 1, 'Piloto'),
(19, 9, 'Ingeniero'),
(19, 16, 'Médico');

-- Misión 20 (Ceres)
INSERT INTO T_TRIPULANTE_MISION VALUES
(20, 10, 'Piloto'),
(20, 12, 'Ingeniero'),
(20, 7, 'Especialista Científico');

-- Misión 21
INSERT INTO T_TRIPULANTE_MISION VALUES
(21, 2, 'Piloto'),
(21, 6, 'Ingeniero'),
(21, 17, 'Comunicaciones');

-- Misión 22 (Ceres)
INSERT INTO T_TRIPULANTE_MISION VALUES
(22, 5, 'Piloto'),
(22, 3, 'Ingeniero'),
(22, 14, 'Médico');

-- Misión 23 (Psyche)
INSERT INTO T_TRIPULANTE_MISION VALUES
(23, 1, 'Piloto'),
(23, 4, 'Ingeniero'),
(23, 7, 'Especialista Científico');

-- Misión 24
INSERT INTO T_TRIPULANTE_MISION VALUES
(24, 2, 'Piloto'),
(24, 12, 'Ingeniero');

-- Misión 25
INSERT INTO T_TRIPULANTE_MISION VALUES
(25, 5, 'Piloto'),
(25, 6, 'Ingeniero'),
(25, 13, 'Comunicaciones');

