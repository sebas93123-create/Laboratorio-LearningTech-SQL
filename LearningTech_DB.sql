CREATE DATABASE LearningTech; GO USE LearningTech; GO


CREATE TABLE Campus (
    id_campus INT IDENTITY(1,1) PRIMARY KEY,
    nombre_ciudad VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL
);

CREATE TABLE Facultad (
    id_facultad INT IDENTITY(1,1) PRIMARY KEY,
    nombre_facultad VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Libro (
    id_libro INT IDENTITY(1,1) PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    autor VARCHAR(100) NOT NULL,
    ejemplares_disponibles INT NOT NULL
);

CREATE TABLE Programa_Academico (
    id_programa INT IDENTITY(1,1) PRIMARY KEY,
    id_facultad INT NOT NULL,
    nombre_programa VARCHAR(100) NOT NULL,
    nivel VARCHAR(50) NOT NULL,
    FOREIGN KEY (id_facultad) REFERENCES Facultad(id_facultad)
);

CREATE TABLE Aula (
    id_aula INT IDENTITY(1,1) PRIMARY KEY,
    id_campus INT NOT NULL,
    numero_aula VARCHAR(20) NOT NULL,
    capacidad INT NOT NULL,
    tipo VARCHAR(50),
    FOREIGN KEY (id_campus) REFERENCES Campus(id_campus)
);

CREATE TABLE Profesor (
    id_profesor INT IDENTITY(1,1) PRIMARY KEY,
    id_facultad INT NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    tipo_contrato VARCHAR(50), 
    especialidad VARCHAR(150),
    FOREIGN KEY (id_facultad) REFERENCES Facultad(id_facultad)
);

CREATE TABLE Estudiante (
    id_estudiante INT IDENTITY(1,1) PRIMARY KEY,
    id_programa INT NOT NULL,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    estado VARCHAR(20) DEFAULT 'Activo',
    FOREIGN KEY (id_programa) REFERENCES Programa_Academico(id_programa)
);

CREATE TABLE Materia (
    id_materia INT IDENTITY(1,1) PRIMARY KEY,
    id_programa INT NOT NULL,
    nombre_materia VARCHAR(100) NOT NULL,
    creditos INT NOT NULL CHECK (creditos > 0),
    FOREIGN KEY (id_programa) REFERENCES Programa_Academico(id_programa)
);

CREATE TABLE Asignacion_Profesor (
    id_asignacion INT IDENTITY(1,1) PRIMARY KEY,
    id_profesor INT NOT NULL,
    id_materia INT NOT NULL,
    semestre VARCHAR(20) NOT NULL, 
    FOREIGN KEY (id_profesor) REFERENCES Profesor(id_profesor),
    FOREIGN KEY (id_materia) REFERENCES Materia(id_materia)
);

CREATE TABLE Inscripcion (
    id_inscripcion INT IDENTITY(1,1) PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_asignacion INT NOT NULL, 
    calificacion_final DECIMAL(3,2) DEFAULT NULL,
    estado VARCHAR(20) DEFAULT 'Cursando', 
    FOREIGN KEY (id_estudiante) REFERENCES Estudiante(id_estudiante),
    FOREIGN KEY (id_asignacion) REFERENCES Asignacion_Profesor(id_asignacion)
);

CREATE TABLE Prestamo_Biblioteca (
    id_prestamo INT IDENTITY(1,1) PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_libro INT NOT NULL,
    fecha_prestamo DATE NOT NULL,
    fecha_devolucion DATE,
    FOREIGN KEY (id_estudiante) REFERENCES Estudiante(id_estudiante),
    FOREIGN KEY (id_libro) REFERENCES Libro(id_libro)
);
GO


INSERT INTO Campus (nombre_ciudad, direccion) 
VALUES ('Bogotá', 'Calle 26 # 45-10');

INSERT INTO Facultad (nombre_facultad) 
VALUES ('Ingeniería'), ('Ciencias Económicas');

INSERT INTO Libro (titulo, autor, ejemplares_disponibles) 
VALUES ('Fundamentos de Bases de Datos', 'Silberschatz', 5),
       ('Clean Code', 'Robert C. Martin', 3);

INSERT INTO Programa_Academico (id_facultad, nombre_programa, nivel) 
VALUES (1, 'Ingeniería de Sistemas', 'Pregrado'),
       (1, 'Especialización en Redes', 'Posgrado');

INSERT INTO Aula (id_campus, numero_aula, capacidad, tipo) 
VALUES (1, 'Lab-301', 30, 'Laboratorio'),
       (1, 'Aula-102', 40, 'Aula Regular');

INSERT INTO Profesor (id_facultad, nombres, apellidos, email, tipo_contrato, especialidad)
VALUES (1, 'Carlos', 'Mendoza', 'carlos.mendoza@learningtech.edu.co', 'Tiempo Completo', 'Bases de Datos Avanzadas');

INSERT INTO Estudiante (id_programa, nombres, apellidos, email, fecha_inscripcion, estado)
VALUES (1, 'Sebastian', 'Gómez', 'sebastian.go@learningtech.edu.co', GETDATE(), 'Activo');

INSERT INTO Materia (id_programa, nombre_materia, creditos) 
VALUES (1, 'Modelado de Datos I', 4);

INSERT INTO Asignacion_Profesor (id_profesor, id_materia, semestre) 
VALUES (1, 1, '2026-I');

INSERT INTO Inscripcion (id_estudiante, id_asignacion, calificacion_final, estado) 
VALUES (1, 1, 4.5, 'Aprobado');

INSERT INTO Prestamo_Biblioteca (id_estudiante, id_libro, fecha_prestamo, fecha_devolucion)
VALUES (1, 1, GETDATE(), NULL);
GO

SELECT 
    e.nombres AS Estudiante, 
    e.apellidos, 
    m.nombre_materia AS Materia, 
    i.calificacion_final AS Nota, 
    i.estado AS EstadoMateria
FROM Inscripcion i
JOIN Estudiante e ON i.id_estudiante = e.id_estudiante
JOIN Asignacion_Profesor ap ON i.id_asignacion = ap.id_asignacion
JOIN Materia m ON ap.id_materia = m.id_materia;


SELECT 
    e.nombres AS Estudiante, 
    l.titulo AS LibroPrestado, 
    pb.fecha_prestamo AS [Fecha de Salida]
FROM Prestamo_Biblioteca pb
JOIN Estudiante e ON pb.id_estudiante = e.id_estudiante
JOIN Libro l ON pb.id_libro = l.id_libro
WHERE pb.fecha_devolucion IS NULL;
GO