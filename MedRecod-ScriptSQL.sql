DROP DATABASE IF EXISTS medrecord_db;

CREATE DATABASE IF NOT EXISTS medrecord_db;
USE medrecord_db;

CREATE TABLE IF NOT EXISTS USUARIO (
    id_usuario INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(100) NOT NULL,
    apellido_materno VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    sexo VARCHAR(10) NOT NULL,
    fecha_creacion TIMESTAMP  NOT NULL DEFAULT (NOW()),
    PRIMARY KEY (id_usuario)
);

CREATE TABLE IF NOT EXISTS MEDICAMENTO_CRONICO(
	id_medicamento_cronico INT NOT NULL AUTO_INCREMENT,
	id_usuario INT NOT NULL,
    nombre_medicamento VARCHAR(100) NOT NULL,
    PRIMARY KEY(id_medicamento_cronico),
	FOREIGN KEY(id_usuario) REFERENCES USUARIO(id_usuario)
);

CREATE TABLE IF NOT EXISTS ALERGIAS(
	id_alergia INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    nombre_alergia VARCHAR(100) NOT NULL,
    PRIMARY KEY(id_alergia),
    FOREIGN KEY(id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS CATALOGO_ENFERMEDAD_CRONICA(
	id_enfermedad_cronica INT NOT NULL AUTO_INCREMENT,
    nombre_enfermedad_cronica VARCHAR(100) NOT NULL,
    PRIMARY KEY(id_enfermedad_cronica)
);

CREATE TABLE IF NOT EXISTS ENFERMEDAD_CRONICA_PERSONALIZADA(
	id_enfermedad_personalizada INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    nombre_enfermedad VARCHAR (100 ) NOT NULL,
    PRIMARY KEY (id_enfermedad_personalizada),
    FOREIGN KEY(id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE,
    UNIQUE (id_usuario, nombre_enfermedad)
);

CREATE TABLE IF NOT EXISTS REGISTRO_ENFERMEDAD_CRONICA(
	id_registro_enfermedad INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    id_enfermedad_cronica INT,
    id_enfermedad_personalizada INT,
    fecha_diagnostico DATE NOT NULL,
    PRIMARY KEY (id_registro_enfermedad),
    FOREIGN KEY(id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY(id_enfermedad_cronica) REFERENCES CATALOGO_ENFERMEDAD_CRONICA(id_enfermedad_cronica),
    FOREIGN KEY(id_enfermedad_personalizada) REFERENCES ENFERMEDAD_CRONICA_PERSONALIZADA(id_enfermedad_personalizada),
	CHECK (
        (id_enfermedad_cronica IS NOT NULL AND id_enfermedad_personalizada IS NULL) OR  -- Enfermedad cronica del catalogo
        (id_enfermedad_cronica IS NULL AND id_enfermedad_personalizada IS NOT NULL)     -- Enfermedad cronica añadida del usuario
    )
);

CREATE TABLE IF NOT EXISTS CATALOGO_CIRUGIA(
	id_cirugia INT NOT NULL AUTO_INCREMENT,
    nombre_cirugia VARCHAR(100) NOT NULL,
	PRIMARY KEY (id_cirugia)
);

CREATE TABLE IF NOT EXISTS CIRUGIA_PERSONALIZADA(
	id_cirugia_personalizada INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    nombre_cirugia VARCHAR (150) NOT NULL,
    PRIMARY KEY (id_cirugia_personalizada),
	FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE,
    UNIQUE (id_usuario, nombre_cirugia)
);

CREATE TABLE IF NOT EXISTS REGISTRO_CIRUGIA(
	id_registro_cirugia INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    id_cirugia INT,
    id_cirugia_personalizada INT,
    fecha_cirugia DATE NOT NULL,
    PRIMARY KEY(id_registro_cirugia),
    FOREIGN KEY(id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY(id_cirugia) REFERENCES CATALOGO_CIRUGIA(id_cirugia),
    FOREIGN KEY(id_cirugia_personalizada) REFERENCES CIRUGIA_PERSONALIZADA(id_cirugia_personalizada),
	CHECK (
        (id_cirugia IS NOT NULL AND id_cirugia_personalizada IS NULL) OR -- Cirugia del catalogo 
        (id_cirugia IS NULL AND id_cirugia_personalizada IS NOT NULL)    -- Cirugia añadida del usuario
    )
);

CREATE TABLE IF NOT EXISTS CONSULTA_MEDICA (
    id_consulta INT NOT NULL AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    diagnostico TEXT NOT NULL,
    doctor VARCHAR(100) NOT NULL,
    clinica VARCHAR(100) NOT NULL,
    fecha_consulta DATE NOT NULL,
    PRIMARY KEY (id_consulta),
    FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS CATALOGO_MEDIDA_FISIOLOGICA (
    id_medida INT NOT NULL AUTO_INCREMENT,
    tipo_medida VARCHAR(100) NOT NULL,
    unidad_medida VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_medida)
);

CREATE TABLE IF NOT EXISTS REGISTRO_MEDIDA(
	id_registro_medida INT NOT NULL AUTO_INCREMENT,
    id_medida INT NOT NULL,
    id_usuario INT,
    id_consulta INT,
    fecha_registro DATE NOT NULL,
	valor_medida DECIMAL(6,2) NOT NULL,
	nota_adicional TEXT,
    PRIMARY KEY (id_registro_medida),
    FOREIGN KEY (id_medida) REFERENCES CATALOGO_MEDIDA_FISIOLOGICA(id_medida),
    FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY (id_consulta) REFERENCES CONSULTA_MEDICA(id_consulta) ON DELETE CASCADE,
	CHECK (
        (id_usuario IS NOT NULL AND id_consulta IS NULL) OR  -- Medida personal
        (id_usuario IS NULL AND id_consulta IS NOT NULL)     -- Medida de consulta
    )
);

CREATE TABLE IF NOT EXISTS CATALOGO_PROCEDIMIENTO_MEDICO (
    id_procedimiento INT NOT NULL AUTO_INCREMENT,
    tipo_procedimiento VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_procedimiento)
);

CREATE TABLE IF NOT EXISTS REGISTRO_PROCEDIMIENTO ( 
	id_registro_procedimiento INT NOT NULL AUTO_INCREMENT,
	id_procedimiento INT NOT NULL,
    id_consulta INT NOT NULL,
    nota_adicional TEXT,
    PRIMARY KEY (id_registro_procedimiento),
    FOREIGN KEY (id_procedimiento) REFERENCES CATALOGO_PROCEDIMIENTO_MEDICO(id_procedimiento),
	FOREIGN KEY (id_consulta) REFERENCES CONSULTA_MEDICA(id_consulta) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS PRESCRIPCION (
    id_prescripcion INT NOT NULL AUTO_INCREMENT,
    id_consulta INT NOT NULL,
    nombre_medicamento VARCHAR(100) NOT NULL,
    presentacion_medicamento VARCHAR(100) NOT NULL,
    dosis VARCHAR(100) NOT NULL, 
    frecuencia VARCHAR(100) NOT NULL,
    duracion VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_prescripcion),
    FOREIGN KEY(id_consulta) REFERENCES CONSULTA_MEDICA(id_consulta) ON DELETE CASCADE
);



INSERT INTO CATALOGO_MEDIDA_FISIOLOGICA (tipo_medida, unidad_medida) VALUES
('Peso', 'kg'),
('Altura', 'cm'),
('Presion arterial', 'mmHg'),
('Glucosa', 'mg/dL'),
('Frecuencia cardiaca', 'bpm'),
('Temperatura', '°C');

INSERT INTO CATALOGO_PROCEDIMIENTO_MEDICO (tipo_procedimiento) VALUES
('Aplicación de inyecciones'),
('Toma de signos vitales'),
('Curación y limpieza de heridas simples'),
('Sutura de heridas menores'),
('Retiro de puntos de sutura'),
('Lavado ótico'),
('Nebulización'),
('Colocación de férulas o vendajes'),
('Drenaje de abscesos pequeños'),
('Extracción de cuerpos extraños superficiales');

INSERT INTO CATALOGO_CIRUGIA (nombre_cirugia) VALUES
('Cirugía de bypass coronario'),
('Colocación de marcapasos'),
('Transplante de órgano'),
('Colecistectomía'),
('Apendicectomía'),
('Histerectomía'),
('Cirugía oncológica mayor'),
('Artroplastia de cadera'),
('Artroplastia de rodilla'),
('Cirugía de columna');


ALTER TABLE USUARIO 
ADD COLUMN email_verificado BOOLEAN DEFAULT FALSE,
ADD COLUMN token_verificacion VARCHAR(255) NULL,
ADD COLUMN token_expiracion TIMESTAMP NULL;

