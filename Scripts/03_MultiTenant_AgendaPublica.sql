USE DBClinica
GO

-- ===========================================================
-- 1. TABLA TENANT
-- ===========================================================
CREATE TABLE Tenant (
    IdTenant   INT PRIMARY KEY IDENTITY,
    Nombre     VARCHAR(100) NOT NULL,
    NIT        VARCHAR(50),
    Direccion  VARCHAR(200),
    Telefono   VARCHAR(20),
    Activo     BIT DEFAULT 1,
    FechaCreacion DATETIME DEFAULT GETDATE()
)
GO

INSERT INTO Tenant(Nombre, NIT, Activo) VALUES ('Clínica Principal', '000000000', 1)
GO

-- ===========================================================
-- 2. AGREGAR IdTenant A TABLAS EXISTENTES
-- ===========================================================
ALTER TABLE Usuario      ADD IdTenant INT REFERENCES Tenant(IdTenant)
GO
ALTER TABLE Especialidad ADD IdTenant INT REFERENCES Tenant(IdTenant)
GO
ALTER TABLE Doctor       ADD IdTenant INT REFERENCES Tenant(IdTenant)
GO
ALTER TABLE DoctorHorario ADD IdTenant INT REFERENCES Tenant(IdTenant)
GO
ALTER TABLE Cita         ADD IdTenant INT REFERENCES Tenant(IdTenant)
GO

-- Migrar datos existentes al tenant 1
UPDATE Usuario       SET IdTenant = 1
UPDATE Especialidad  SET IdTenant = 1
UPDATE Doctor        SET IdTenant = 1
UPDATE DoctorHorario SET IdTenant = 1
UPDATE Cita          SET IdTenant = 1
GO

ALTER TABLE Usuario       ALTER COLUMN IdTenant INT NOT NULL
ALTER TABLE Especialidad  ALTER COLUMN IdTenant INT NOT NULL
ALTER TABLE Doctor        ALTER COLUMN IdTenant INT NOT NULL
ALTER TABLE DoctorHorario ALTER COLUMN IdTenant INT NOT NULL
ALTER TABLE Cita          ALTER COLUMN IdTenant INT NOT NULL
GO

-- ===========================================================
-- 3. PROCEDIMIENTOS USUARIO
-- ===========================================================
DROP PROCEDURE IF EXISTS sp_loginUsuario
GO
CREATE PROCEDURE sp_loginUsuario
(
    @DocumentoIdentidad VARCHAR(50),
    @Clave              VARCHAR(50)
)
AS
BEGIN
    SELECT u.IdUsuario, u.NumeroDocumentoIdentidad, u.Nombre, u.Apellido,
           u.Correo, ru.Nombre[NombreRol], u.IdTenant
    FROM Usuario u
    INNER JOIN RolUsuario ru ON ru.IdRolUsuario = u.IdRolUsuario
    WHERE u.NumeroDocumentoIdentidad = @DocumentoIdentidad AND u.Clave = @Clave
END
GO

DROP PROCEDURE IF EXISTS sp_listaUsuario
GO
CREATE PROCEDURE sp_listaUsuario
(
    @IdRolUsuario INT,
    @IdTenant     INT
)
AS
BEGIN
    SELECT u.IdUsuario, u.NumeroDocumentoIdentidad, u.Nombre, u.Apellido, u.Correo, u.Clave,
           ru.IdRolUsuario, ru.Nombre[NombreRol],
           CONVERT(CHAR(10), u.FechaCreacion, 103)[FechaCreacion]
    FROM Usuario u
    INNER JOIN RolUsuario ru ON ru.IdRolUsuario = u.IdRolUsuario
    WHERE u.IdTenant = @IdTenant
      AND u.IdRolUsuario = IIF(@IdRolUsuario = 0, u.IdRolUsuario, @IdRolUsuario)
END
GO

DROP PROCEDURE IF EXISTS sp_guardarUsuario
GO
CREATE PROCEDURE sp_guardarUsuario
(
    @NumeroDocumentoIdentidad VARCHAR(50),
    @Nombre       VARCHAR(50),
    @Apellido     VARCHAR(50),
    @Correo       VARCHAR(50),
    @Clave        VARCHAR(50),
    @IdRolUsuario INT,
    @IdTenant     INT,
    @MsgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @MsgError = ''
    IF (NOT EXISTS(SELECT IdUsuario FROM Usuario
                   WHERE NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad AND IdTenant = @IdTenant))
        INSERT INTO Usuario(NumeroDocumentoIdentidad, Nombre, Apellido, Correo, Clave, IdRolUsuario, IdTenant)
        VALUES (@NumeroDocumentoIdentidad, @Nombre, @Apellido, @Correo, @Clave, @IdRolUsuario, @IdTenant)
    ELSE
        SET @MsgError = 'El usuario ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_editarUsuario
GO
CREATE PROCEDURE sp_editarUsuario
(
    @IdUsuario    INT,
    @NumeroDocumentoIdentidad VARCHAR(50),
    @Nombre       VARCHAR(50),
    @Apellido     VARCHAR(50),
    @Correo       VARCHAR(50),
    @Clave        VARCHAR(50),
    @IdRolUsuario INT,
    @IdTenant     INT,
    @MsgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @MsgError = ''
    IF (NOT EXISTS(SELECT IdUsuario FROM Usuario
                   WHERE NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad
                     AND IdUsuario != @IdUsuario AND IdTenant = @IdTenant))
        UPDATE Usuario SET
            NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad,
            Nombre      = @Nombre,
            Apellido    = @Apellido,
            Correo      = @Correo,
            Clave       = @Clave,
            IdRolUsuario = @IdRolUsuario
        WHERE IdUsuario = @IdUsuario AND IdTenant = @IdTenant
    ELSE
        SET @MsgError = 'El usuario ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_eliminarUsuario
GO
CREATE PROCEDURE sp_eliminarUsuario
(
    @IdUsuario INT,
    @IdTenant  INT
)
AS
BEGIN
    DELETE TOP (1) FROM Usuario WHERE IdUsuario = @IdUsuario AND IdTenant = @IdTenant
END
GO

-- ===========================================================
-- 4. PROCEDIMIENTOS ESPECIALIDAD
-- ===========================================================
DROP PROCEDURE IF EXISTS sp_listaEspecialidad
GO
CREATE PROCEDURE sp_listaEspecialidad
(
    @IdTenant INT
)
AS
BEGIN
    SELECT IdEspecialidad, Nombre, CONVERT(CHAR(10), FechaCreacion, 103)[FechaCreacion]
    FROM Especialidad
    WHERE IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_guardarEspecialidad
GO
CREATE PROCEDURE sp_guardarEspecialidad
(
    @Nombre    VARCHAR(100),
    @IdTenant  INT,
    @msgError  VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    IF (NOT EXISTS(SELECT IdEspecialidad FROM Especialidad WHERE Nombre = @Nombre AND IdTenant = @IdTenant))
        INSERT INTO Especialidad(Nombre, IdTenant) VALUES (@Nombre, @IdTenant)
    ELSE
        SET @msgError = 'La especialidad ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_editarEspecialidad
GO
CREATE PROCEDURE sp_editarEspecialidad
(
    @IdEspecialidad INT,
    @Nombre         VARCHAR(100),
    @IdTenant       INT,
    @msgError       VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    IF (NOT EXISTS(SELECT IdEspecialidad FROM Especialidad
                   WHERE Nombre = @Nombre AND IdEspecialidad != @IdEspecialidad AND IdTenant = @IdTenant))
        UPDATE Especialidad SET Nombre = @Nombre
        WHERE IdEspecialidad = @IdEspecialidad AND IdTenant = @IdTenant
    ELSE
        SET @msgError = 'La especialidad ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_eliminarEspecialidad
GO
CREATE PROCEDURE sp_eliminarEspecialidad
(
    @IdEspecialidad INT,
    @IdTenant       INT
)
AS
BEGIN
    DELETE TOP (1) FROM Especialidad WHERE IdEspecialidad = @IdEspecialidad AND IdTenant = @IdTenant
END
GO

-- ===========================================================
-- 5. PROCEDIMIENTOS DOCTOR
-- ===========================================================
DROP PROCEDURE IF EXISTS sp_listaDoctor
GO
CREATE PROCEDURE sp_listaDoctor
(
    @IdTenant INT
)
AS
BEGIN
    SELECT d.IdDoctor, d.NumeroDocumentoIdentidad, d.Nombres, d.Apellidos, d.Genero,
           e.IdEspecialidad, e.Nombre[NombreEspecialidad],
           CONVERT(CHAR(10), d.FechaCreacion, 103)[FechaCreacion]
    FROM Doctor d
    INNER JOIN Especialidad e ON e.IdEspecialidad = d.IdEspecialidad
    WHERE d.IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_guardarDoctor
GO
CREATE PROCEDURE sp_guardarDoctor
(
    @NumeroDocumentoIdentidad VARCHAR(50),
    @Nombres      VARCHAR(50),
    @Apellidos    VARCHAR(50),
    @Genero       VARCHAR(50),
    @IdEspecialidad INT,
    @IdTenant     INT,
    @msgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    IF (NOT EXISTS(SELECT IdDoctor FROM Doctor
                   WHERE NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad AND IdTenant = @IdTenant))
    BEGIN
        INSERT INTO Doctor(NumeroDocumentoIdentidad, Nombres, Apellidos, Genero, IdEspecialidad, IdTenant)
        VALUES (@NumeroDocumentoIdentidad, @Nombres, @Apellidos, @Genero, @IdEspecialidad, @IdTenant)

        IF (NOT EXISTS(SELECT IdUsuario FROM Usuario
                       WHERE NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad AND IdTenant = @IdTenant))
            INSERT INTO Usuario(NumeroDocumentoIdentidad, Nombre, Apellido, Correo, Clave, IdRolUsuario, IdTenant)
            VALUES (@NumeroDocumentoIdentidad, @Nombres, @Apellidos, '', @NumeroDocumentoIdentidad, 3, @IdTenant)
    END
    ELSE
        SET @msgError = 'El doctor ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_editarDoctor
GO
CREATE PROCEDURE sp_editarDoctor
(
    @IdDoctor     INT,
    @NumeroDocumentoIdentidad VARCHAR(50),
    @Nombres      VARCHAR(50),
    @Apellidos    VARCHAR(50),
    @Genero       VARCHAR(50),
    @IdEspecialidad INT,
    @IdTenant     INT,
    @msgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    IF (NOT EXISTS(SELECT IdDoctor FROM Doctor
                   WHERE NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad
                     AND IdDoctor != @IdDoctor AND IdTenant = @IdTenant))
        UPDATE Doctor SET
            NumeroDocumentoIdentidad = @NumeroDocumentoIdentidad,
            Nombres        = @Nombres,
            Apellidos      = @Apellidos,
            Genero         = @Genero,
            IdEspecialidad = @IdEspecialidad
        WHERE IdDoctor = @IdDoctor AND IdTenant = @IdTenant
    ELSE
        SET @msgError = 'El doctor ya existe'
END
GO

DROP PROCEDURE IF EXISTS sp_eliminarDoctor
GO
CREATE PROCEDURE sp_eliminarDoctor
(
    @IdDoctor INT,
    @IdTenant INT
)
AS
BEGIN
    DELETE TOP (1) FROM Doctor WHERE IdDoctor = @IdDoctor AND IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_listaDoctorHorario
GO
CREATE PROCEDURE sp_listaDoctorHorario
(
    @IdTenant INT
)
AS
BEGIN
    SELECT dh.IdDoctorHorario, d.NumeroDocumentoIdentidad, d.Nombres, d.Apellidos, dh.NumeroMes,
           CONVERT(CHAR(5), dh.HoraInicioAM, 108)HoraInicioAM,
           CONVERT(CHAR(5), dh.HoraFinAM,    108)HoraFinAM,
           CONVERT(CHAR(5), dh.HoraInicioPM, 108)HoraInicioPM,
           CONVERT(CHAR(5), dh.HoraFinPM,    108)HoraFinPM,
           CONVERT(CHAR(10), dh.FechaCreacion, 103)[FechaCreacion]
    FROM DoctorHorario dh
    INNER JOIN Doctor d ON d.IdDoctor = dh.IdDoctor
    WHERE dh.IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_registrarDoctorHorario
GO
CREATE PROCEDURE sp_registrarDoctorHorario
(
    @IdDoctor    INT,
    @NumeroMes   INT,
    @HoraInicioAM VARCHAR(5),
    @HoraFinAM    VARCHAR(5),
    @HoraInicioPM VARCHAR(5),
    @HoraFinPM    VARCHAR(5),
    @Fechas       VARCHAR(MAX),
    @IdTenant     INT,
    @msgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET DATEFORMAT DMY
    SET @msgError = ''
    DECLARE @IdDoctorHorario INT
    DECLARE @HI_AM TIME = CONVERT(TIME, @HoraInicioAM)
    DECLARE @HF_AM TIME = CONVERT(TIME, @HoraFinAM)
    DECLARE @HI_PM TIME = CONVERT(TIME, @HoraInicioPM)
    DECLARE @HF_PM TIME = CONVERT(TIME, @HoraFinPM)

    BEGIN TRY
        BEGIN TRAN

        IF (EXISTS(
            SELECT CONVERT(DATE, a.valor)[fecha], MONTH(CONVERT(DATE, a.valor))[mes], b.valor
            FROM dbo.SplitString(@Fechas, ',') a
            LEFT JOIN dbo.SplitString(@NumeroMes, ',') b
              ON CONVERT(INT, MONTH(CONVERT(DATE, a.valor))) = b.valor
            WHERE b.valor IS NULL))
        BEGIN
            SET @msgError = 'Todas las fechas deben estar dentro del mismo mes'
        END

        IF (EXISTS(SELECT IdDoctor FROM DoctorHorario
                   WHERE IdDoctor = @IdDoctor AND NumeroMes = @NumeroMes AND IdTenant = @IdTenant))
        BEGIN
            SET @msgError = 'El doctor ya tiene registrado su horario para el mes seleccionado'
        END

        IF (@msgError = '')
        BEGIN
            INSERT INTO DoctorHorario(IdDoctor, NumeroMes, HoraInicioAM, HoraFinAM, HoraInicioPM, HoraFinPM, IdTenant)
            VALUES (@IdDoctor, @NumeroMes, @HoraInicioAM, @HoraFinAM, @HoraInicioPM, @HoraFinPM, @IdTenant)

            SET @IdDoctorHorario = SCOPE_IDENTITY()

            ;WITH HORAS_AM AS (
                SELECT @HI_AM AS HoraTurno
                UNION ALL
                SELECT DATEADD(MINUTE, 30, HoraTurno) FROM HORAS_AM
                WHERE DATEADD(MINUTE, 30, HoraTurno) <= @HF_AM
            )
            SELECT HoraTurno INTO #HorarioAM FROM HORAS_AM

            ;WITH HORAS_PM AS (
                SELECT @HI_PM AS HoraTurno
                UNION ALL
                SELECT DATEADD(MINUTE, 30, HoraTurno) FROM HORAS_PM
                WHERE DATEADD(MINUTE, 30, HoraTurno) <= @HF_PM
            )
            SELECT HoraTurno INTO #HorarioPM FROM HORAS_PM

            SELECT @IdDoctorHorario[IdDoctorHorario], 'AM'[Turno], HoraTurno[TurnoHora], 0[Reservado]
            INTO #Horario FROM #HorarioAM
            UNION ALL
            SELECT @IdDoctorHorario, 'PM', HoraTurno, 0 FROM #HorarioPM

            INSERT INTO DoctorHorarioDetalle(IdDoctorHorario, Fecha, Turno, TurnoHora, Reservado)
            SELECT @IdDoctorHorario, CONVERT(DATE, f.valor), h.Turno, h.TurnoHora, h.Reservado
            FROM dbo.SplitString(@Fechas, ',') f
            CROSS JOIN #Horario h
            ORDER BY CONVERT(DATE, f.valor), TurnoHora ASC
        END

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @msgError = ERROR_MESSAGE()
    END CATCH
END
GO

DROP PROCEDURE IF EXISTS sp_eliminarDoctorHorario
GO
CREATE PROCEDURE sp_eliminarDoctorHorario
(
    @IdDoctorHorario INT,
    @IdTenant        INT,
    @msgError        VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    IF ((SELECT COUNT(*) FROM DoctorHorarioDetalle
         WHERE IdDoctorHorario = @IdDoctorHorario AND Reservado = 1) > 0)
    BEGIN
        SET @msgError = 'No se puede eliminar porque un turno ya fue reservado'
    END
    ELSE
    BEGIN
        DELETE FROM DoctorHorarioDetalle WHERE IdDoctorHorario = @IdDoctorHorario
        DELETE FROM DoctorHorario WHERE IdDoctorHorario = @IdDoctorHorario AND IdTenant = @IdTenant
    END
END
GO

-- ===========================================================
-- 6. PROCEDIMIENTOS CITA
-- ===========================================================
DROP PROCEDURE IF EXISTS sp_guardarCita
GO
CREATE PROCEDURE sp_guardarCita
(
    @IdUsuario              INT,
    @IdDoctorHorarioDetalle INT,
    @IdEstadoCita           INT,
    @FechaCita              VARCHAR(10),
    @IdTenant               INT,
    @msgError               VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    SET DATEFORMAT DMY

    BEGIN TRY
        BEGIN TRAN

        IF (NOT EXISTS(SELECT IdDoctorHorarioDetalle FROM DoctorHorarioDetalle
                       WHERE IdDoctorHorarioDetalle = @IdDoctorHorarioDetalle AND Reservado = 1))
        BEGIN
            UPDATE DoctorHorarioDetalle SET Reservado = 1
            WHERE IdDoctorHorarioDetalle = @IdDoctorHorarioDetalle

            INSERT INTO Cita(IdUsuario, IdDoctorHorarioDetalle, IdEstadoCita, FechaCita, IdTenant)
            VALUES (@IdUsuario, @IdDoctorHorarioDetalle, @IdEstadoCita, CONVERT(DATE, @FechaCita), @IdTenant)
        END
        ELSE
            SET @msgError = 'El horario no esta disponible'

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @msgError = 'Error al registrar el horario'
    END CATCH
END
GO

DROP PROCEDURE IF EXISTS sp_ListaCitasPendiente
GO
CREATE PROCEDURE sp_ListaCitasPendiente
(
    @IdUsuario INT,
    @IdTenant  INT
)
AS
BEGIN
    SELECT c.IdCita, CONVERT(CHAR(10), FechaCita, 103)[FechaCita],
           e.Nombre[NombreEspecialidad], d.Nombres, d.Apellidos,
           CONVERT(CHAR(5), dhd.TurnoHora, 108)[HoraCita]
    FROM Cita c
    INNER JOIN DoctorHorarioDetalle dhd ON dhd.IdDoctorHorarioDetalle = c.IdDoctorHorarioDetalle
    INNER JOIN DoctorHorario dh ON dh.IdDoctorHorario = dhd.IdDoctorHorario
    INNER JOIN Doctor d ON d.IdDoctor = dh.IdDoctor
    INNER JOIN Especialidad e ON e.IdEspecialidad = d.IdEspecialidad
    WHERE c.FechaCita >= GETDATE() AND c.IdEstadoCita = 1
      AND c.IdUsuario = @IdUsuario AND c.IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_CancelarCita
GO
CREATE PROCEDURE sp_CancelarCita
(
    @IdCita   INT,
    @IdTenant INT,
    @msgError VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    SET DATEFORMAT DMY

    BEGIN TRY
        BEGIN TRAN

        UPDATE Cita SET IdEstadoCita = 3
        WHERE IdCita = @IdCita AND IdTenant = @IdTenant

        DECLARE @IdDoctorHorarioDetalle INT = (
            SELECT IdDoctorHorarioDetalle FROM Cita
            WHERE IdCita = @IdCita AND IdTenant = @IdTenant
        )
        UPDATE DoctorHorarioDetalle SET Reservado = 0
        WHERE IdDoctorHorarioDetalle = @IdDoctorHorarioDetalle

        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @msgError = 'Error al cancelar la cita'
    END CATCH
END
GO

DROP PROCEDURE IF EXISTS sp_ListaHistorialCitas
GO
CREATE PROCEDURE sp_ListaHistorialCitas
(
    @IdUsuario INT,
    @IdTenant  INT
)
AS
BEGIN
    SELECT c.IdCita, CONVERT(CHAR(10), FechaCita, 103)[FechaCita],
           e.Nombre[NombreEspecialidad], d.Nombres, d.Apellidos,
           CONVERT(CHAR(5), dhd.TurnoHora, 108)[HoraCita],
           ISNULL(c.Indicaciones, '')[Indicaciones]
    FROM Cita c
    INNER JOIN DoctorHorarioDetalle dhd ON dhd.IdDoctorHorarioDetalle = c.IdDoctorHorarioDetalle
    INNER JOIN DoctorHorario dh ON dh.IdDoctorHorario = dhd.IdDoctorHorario
    INNER JOIN Doctor d ON d.IdDoctor = dh.IdDoctor
    INNER JOIN Especialidad e ON e.IdEspecialidad = d.IdEspecialidad
    WHERE c.FechaCita < GETDATE() AND c.IdEstadoCita = 2
      AND c.IdUsuario = @IdUsuario AND c.IdTenant = @IdTenant
END
GO

DROP PROCEDURE IF EXISTS sp_ListaCitasAsignadas
GO
CREATE PROCEDURE sp_ListaCitasAsignadas
(
    @IdDoctor     INT,
    @IdEstadoCita INT,
    @IdTenant     INT
)
AS
BEGIN
    SELECT c.IdCita, CONVERT(CHAR(10), c.FechaCita, 103)[FechaCita],
           CONVERT(CHAR(5), dhd.TurnoHora, 108)[HoraCita],
           u.Nombre, u.Apellido, ec.Nombre[EstadoCita], c.Indicaciones
    FROM Cita c
    INNER JOIN Usuario u   ON u.IdUsuario = c.IdUsuario
    INNER JOIN EstadoCita ec ON ec.IdEstadoCita = c.IdEstadoCita
    INNER JOIN DoctorHorarioDetalle dhd ON dhd.IdDoctorHorarioDetalle = c.IdDoctorHorarioDetalle
    INNER JOIN DoctorHorario dh ON dh.IdDoctorHorario = dhd.IdDoctorHorario
    INNER JOIN Doctor d    ON d.IdDoctor = dh.IdDoctor
    INNER JOIN Usuario u2  ON u2.NumeroDocumentoIdentidad = d.NumeroDocumentoIdentidad
    WHERE c.IdEstadoCita = @IdEstadoCita AND u2.IdUsuario = @IdDoctor AND c.IdTenant = @IdTenant
    ORDER BY c.FechaCita DESC
END
GO

DROP PROCEDURE IF EXISTS sp_CambiarEstadoCita
GO
CREATE PROCEDURE sp_CambiarEstadoCita
(
    @IdCita       INT,
    @IdEstadoCita INT,
    @Indicaciones VARCHAR(100) = '',
    @IdTenant     INT,
    @msgError     VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @msgError = ''
    SET DATEFORMAT DMY

    BEGIN TRY
        BEGIN TRAN
        UPDATE Cita SET
            IdEstadoCita = @IdEstadoCita,
            Indicaciones = IIF(@Indicaciones = '', Indicaciones, @Indicaciones)
        WHERE IdCita = @IdCita AND IdTenant = @IdTenant
        COMMIT TRAN
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN
        SET @msgError = 'No se pudo cambiar estado'
    END CATCH
END
GO

-- ===========================================================
-- 7. PROCEDIMIENTOS AGENDA PÚBLICA
-- ===========================================================
CREATE PROCEDURE sp_agendaPublica_ListaEspecialidad
(
    @IdTenant INT
)
AS
BEGIN
    SELECT IdEspecialidad, Nombre
    FROM Especialidad
    WHERE IdTenant = @IdTenant
    ORDER BY Nombre
END
GO

CREATE PROCEDURE sp_agendaPublica_ListaDoctor
(
    @IdEspecialidad INT,
    @IdTenant       INT
)
AS
BEGIN
    SELECT d.IdDoctor, d.Nombres, d.Apellidos, e.Nombre[NombreEspecialidad]
    FROM Doctor d
    INNER JOIN Especialidad e ON e.IdEspecialidad = d.IdEspecialidad
    WHERE d.IdEspecialidad = @IdEspecialidad AND d.IdTenant = @IdTenant
    ORDER BY d.Apellidos
END
GO

CREATE PROCEDURE sp_agendaPublica_BuscarPaciente
(
    @Cedula   VARCHAR(50),
    @IdTenant INT
)
AS
BEGIN
    SELECT IdUsuario, NumeroDocumentoIdentidad, Nombre, Apellido, Correo
    FROM Usuario
    WHERE NumeroDocumentoIdentidad = @Cedula AND IdTenant = @IdTenant AND IdRolUsuario = 2
END
GO

CREATE PROCEDURE sp_agendaPublica_CrearPaciente
(
    @Cedula    VARCHAR(50),
    @Nombre    VARCHAR(50),
    @Apellido  VARCHAR(50),
    @Correo    VARCHAR(50),
    @IdTenant  INT,
    @IdUsuario INT OUTPUT,
    @MsgError  VARCHAR(100) OUTPUT
)
AS
BEGIN
    SET @MsgError  = ''
    SET @IdUsuario = 0

    IF (NOT EXISTS(SELECT IdUsuario FROM Usuario
                   WHERE NumeroDocumentoIdentidad = @Cedula AND IdTenant = @IdTenant))
    BEGIN
        INSERT INTO Usuario(NumeroDocumentoIdentidad, Nombre, Apellido, Correo, Clave, IdRolUsuario, IdTenant)
        VALUES (@Cedula, @Nombre, @Apellido, @Correo, @Cedula, 2, @IdTenant)
        SET @IdUsuario = SCOPE_IDENTITY()
    END
    ELSE
    BEGIN
        SELECT @IdUsuario = IdUsuario FROM Usuario
        WHERE NumeroDocumentoIdentidad = @Cedula AND IdTenant = @IdTenant
        SET @MsgError = 'Paciente ya registrado'
    END
END
GO
