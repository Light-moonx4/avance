CREATE TABLE Usuarios (
    id_usuario SERIAL PRIMARY KEY,
    correo VARCHAR(150) UNIQUE NOT NULL,
    fecha_registro TIMESTAMP DEFAULT NOW(),
    estado BOOLEAN DEFAULT TRUE,
    contrasena_hash VARCHAR(255) NOT NULL,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE Perfil_fisico (
    id_perfil SERIAL PRIMARY KEY,
    id_usuario INT UNIQUE NOT NULL REFERENCES Usuarios(id_usuario) ON DELETE CASCADE,
    edad INT,
    altura NUMERIC(5,2),
    sexo VARCHAR(10) CHECK (sexo IN ('M', 'F', 'Otro'))
);

CREATE TABLE Registro_peso (
    id_registro SERIAL PRIMARY KEY,
    id_perfil INT NOT NULL REFERENCES Perfil_fisico(id_perfil) ON DELETE CASCADE,
    peso NUMERIC(5,2) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT NOW()
);

-- NUEVO: núcleo genérico de hábitos, pensado para escalar
CREATE TABLE Habitos (
    id_habito SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES Usuarios(id_usuario) ON DELETE CASCADE,
    tipo VARCHAR(30) NOT NULL CHECK (tipo IN ('ejercicio', 'lectura', 'sueno', 'alimentacion', 'otro')),
    nombre VARCHAR(100) NOT NULL,
    frecuencia_objetivo INT, -- ej: veces por semana
    fecha_creacion TIMESTAMP DEFAULT NOW(),
    activo BOOLEAN DEFAULT TRUE
);

-- NUEVO: cumplimiento diario, sirve para CUALQUIER hábito (no solo ejercicio)
CREATE TABLE Registro_habito (
    id_registro SERIAL PRIMARY KEY,
    id_habito INT NOT NULL REFERENCES Habitos(id_habito) ON DELETE CASCADE,
    fecha DATE NOT NULL,
    completado BOOLEAN DEFAULT FALSE,
    valor NUMERIC(6,2), -- opcional: minutos, páginas, repeticiones, etc.
    notas TEXT
);

CREATE TABLE Objetivos (
    id_objetivos SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

-- CAMBIA: ahora cuelga de Habitos, no directo de Usuarios
CREATE TABLE Plan_entrenamiento (
    id_plan SERIAL PRIMARY KEY,
    id_habito INT NOT NULL REFERENCES Habitos(id_habito) ON DELETE CASCADE,
    id_objetivos INT REFERENCES Objetivos(id_objetivos),
    duracion_semanas INT,
    activo BOOLEAN DEFAULT TRUE
);

CREATE TABLE Rutina (
    id_rutina SERIAL PRIMARY KEY,
    id_plan INT NOT NULL REFERENCES Plan_entrenamiento(id_plan) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT
);

CREATE TABLE Ejercicios (
    id_ejercicio SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    grupo_muscular VARCHAR(50),
    descripcion TEXT
);

CREATE TABLE Rutina_ejercicio (
    id_rutina INT NOT NULL REFERENCES Rutina(id_rutina) ON DELETE CASCADE,
    id_ejercicio INT NOT NULL REFERENCES Ejercicios(id_ejercicio) ON DELETE CASCADE,
    dia VARCHAR(20),
    series INT,
    repeticiones INT,
    descanso INT,
    PRIMARY KEY (id_rutina, id_ejercicio)
);