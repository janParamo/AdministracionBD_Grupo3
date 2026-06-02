--Cambio a la base de datos
USE  msdb;
GO

--Creacion de un job
EXEC sp_add_job
    @job_name = N'MiPrimerJob',
    @enabled = 1,
    @description = N'Job de ejemplo para práctica';

--Agregacion de un paso al job
EXEC sp_add_jobstep
    @job_name = N'MiPrimerJob',
    @step_name = N'Paso1_InsertLog',
    @subsystem = N'TSQL',
    @command = N'INSERT INTO dbo.LogEjecuciones (Fecha)
                 VALUES (GETDATE())',
    @database_name = N'msdb',
    @on_success_action = 1,
    @on_fail_action = 2;

--Crear un horario
EXEC sp_add_schedule
    @schedule_name = N'CadaDia_8am',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 80000;

--Asociar horario al job
EXEC sp_attach_schedule
    @job_name = N'MiPrimerJob',
    @schedule_name = N'CadaDia_8am';

--Asignar el job al servidor
EXEC sp_add_jobserver
    @job_name = N'MiPrimerJob',
    @server_name = N'(LOCAL)';

--Ejercicio 1: Registro Diario
--Creacion del job llamado RegistroDiario
EXEC sp_add_job
    @job_name = N'RegistroDiario',
    @enabled = 1,
    @description = N'Insercion de fecha y hora actual en una tabla';

--Agregacion de un paso al job
EXEC sp_add_jobstep
    @job_name = N'RegistroDiario',
    @step_name = N'Paso1_InsertLog',
    @subsystem = N'TSQL',
    @command = N'INSERT INTO dbo.LogEjecuciones (Fecha)
                 VALUES (GETDATE())',
    @database_name = N'msdb',
    @on_success_action = 1,
    @on_fail_action = 2;

--Asociar un horario al job
EXEC sp_add_schedule
    @schedule_name = N'CadaDia_6am',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 60000;

--Asociar horario al job
EXEC sp_attach_schedule
    @job_name = N'RegistroDiario',
    @schedule_name = N'CadaDia_6am';

--Asignar el job al servidor
EXEC sp_add_jobserver
    @job_name = N'RegistroDiario',
    @server_name = N'(LOCAL)';

--Ejercicio 2: Pasos Multiples
--Creacion del job
EXEC sp_add_job
    @job_name= N'PasosMultiples',
    @enabled = 1,
    @description = N'Eliminar registros antiguos, actualizar estadisticas, registrar confirmacion'

--Creacion de los pasos
--Paso 1: Eliminar registros antiguos
EXEC sp_add_jobstep
    @job_name = N'PasosMultiples',
    @step_name = N'EliminarRegistrosAntiguos',
    @subsystem = N'TSQL',
    @command = N'DELETE FROM dbo.LogEjecuciones
                 WHERE Fecha < DATEADD(DAY, -30, GETDATE())',
    @database_name = N'msdb',
    @on_success_action = 3,  
    @on_fail_action = 4,      
    @on_fail_step_id = 3; 

--Paso 2: Actualizar estadisticas
EXEC sp_add_jobstep
    @job_name = N'PasosMultiples',
    @step_name = N'ActualizarEstadisticas',
    @subsystem = N'TSQL',
    @command = N'UPDATE STATISTICS dbo.LogEjecuciones',
    @database_name = N'msdb',
    @on_success_action = 3,  
    @on_fail_action = 2; 
    
-- Paso 3: Registrar confirmación
EXEC sp_add_jobstep
    @job_name = N'PasosMultiples',
    @step_name = N'RegistrarConfirmacion',
    @subsystem = N'TSQL',
    @command = N'INSERT INTO dbo.LogConfirmaciones (Fecha, Mensaje)
                 VALUES (GETDATE(), N''Job ejecutado'')',
    @database_name = N'msdb',
    @on_success_action = 1,  
    @on_fail_action = 2;
    
--Ejercicio 3: Control de errores
-- Crear el Job
EXEC sp_add_job
    @job_name = N'JobSemanalConteo',
    @enabled = 1,
    @description = N'Cuenta registros y lanza error si el conteo es 0';

-- Crear el paso
EXEC sp_add_jobstep
    @job_name = N'JobSemanalConteo',
    @step_name = N'ConteoRegistros',
    @subsystem = N'TSQL',
    @command = N'
        DECLARE @conteo INT;
        SELECT @conteo = COUNT(*) FROM dbo.LogEjecuciones;

        IF @conteo = 0
            RAISERROR(''No hay registros en la tabla'', 16, 1);
        ELSE
            PRINT ''Conteo correcto: '' + CAST(@conteo AS VARCHAR(10));
    ',
    @database_name = N'msdb',
    @on_success_action = 1,  -- Terminar el Job si tiene éxito
    @on_fail_action = 2;     -- Terminar el Job si falla

-- Crear la programación semanal (lunes a las 7:00 AM)
DECLARE @FechaInicio INT;
SET @FechaInicio = CONVERT(INT, CONVERT(CHAR(8), GETDATE(), 112));

EXEC sp_add_schedule
    @schedule_name = N'Semanal_Lunes_7AM',
    @freq_type = 8,                  -- Semanal
    @freq_interval = 2,              -- 2 = Lunes
    @freq_recurrence_factor = 1,     -- Cada 1 semana
    @active_start_time = 70000,      -- 07:00:00 AM
    @active_start_date = @FechaInicio; -- Fecha de inicio hoy

-- Asociar la programación al Job
EXEC sp_attach_schedule
    @job_name = N'JobSemanalConteo',
    @schedule_name = N'Semanal_Lunes_7AM';

-- Asociar el Job al servidor
EXEC sp_add_jobserver
    @job_name = N'JobSemanalConteo',
    @server_name = N'(local)';
GO

--Ejercicio 4: Administracion de jobs
USE msdb;
GO

SELECT 
    j.name AS NombreJob,
    CASE j.enabled 
        WHEN 1 THEN 'Habilitado'
        ELSE 'Deshabilitado'
    END AS Estado,
    h.run_date AS UltimaEjecucionFecha,
    STUFF(STUFF(RIGHT('000000' + CAST(h.run_time AS VARCHAR(6)),6),5,0,':'),3,0,':') AS UltimaEjecucionHora,
    CASE h.run_status
        WHEN 0 THEN 'Fallido'
        WHEN 1 THEN 'Exitoso'
        WHEN 2 THEN 'Reintentar'
        WHEN 3 THEN 'Cancelado'
        WHEN 4 THEN 'En curso'
    END AS Resultado
FROM msdb.dbo.sysjobs j
LEFT JOIN msdb.dbo.sysjobhistory h
    ON j.job_id = h.job_id
    AND h.instance_id = (
        SELECT MAX(h2.instance_id)
        FROM msdb.dbo.sysjobhistory h2
        WHERE h2.job_id = j.job_id
          AND h2.step_id = 0  -- Solo el resultado del Job completo
    )
ORDER BY j.name;

--Ejercicio 5: Horarios multiples
-- Crear el Job
EXEC sp_add_job
    @job_name = N'JobHorariosMultiples',
    @enabled = 1,
    @description = N'Registra mañana o tarde según la hora';

-- Crear el paso
EXEC sp_add_jobstep
    @job_name = N'JobHorariosMultiples',
    @step_name = N'RegistrarMomento',
    @subsystem = N'TSQL',
    @command = N'
        DECLARE @hora INT = DATEPART(HOUR, GETDATE());

        IF @hora < 12
            INSERT INTO dbo.LogHorarios (Fecha, Momento)
            VALUES (GETDATE(), N''mañana'');
        ELSE
            INSERT INTO dbo.LogHorarios (Fecha, Momento)
            VALUES (GETDATE(), N''tarde'');
    ',
    @database_name = N'msdb',
    @on_success_action = 1,  -- Terminar el Job
    @on_fail_action = 2;     -- Terminar si falla

-- Crear la programación para las 8:00 AM (lunes a viernes)
DECLARE @FechaInicio INT;
SET @FechaInicio = CONVERT(INT, CONVERT(CHAR(8), GETDATE(), 112));

EXEC sp_add_schedule
    @schedule_name = N'Horario_8AM_LunesAViernes',
    @freq_type = 8,                  -- Semanal
    @freq_interval = 62,             -- Lunes a Viernes (2+4+8+16+32 = 62)
    @freq_recurrence_factor = 1,     -- Cada semana
    @active_start_time = 80000,      -- 08:00:00 AM
    @active_start_date = @FechaInicio;

-- Crear la programación para las 6:00 PM (lunes a viernes)
EXEC sp_add_schedule
    @schedule_name = N'Horario_6PM_LunesAViernes',
    @freq_type = 8,                  -- Semanal
    @freq_interval = 62,             -- Lunes a Viernes
    @freq_recurrence_factor = 1,     -- Cada semana
    @active_start_time = 180000,     -- 06:00:00 PM
    @active_start_date = @FechaInicio;

-- Asociar las programaciones al Job
EXEC sp_attach_schedule
    @job_name = N'JobHorariosMultiples',
    @schedule_name = N'Horario_8AM_LunesAViernes';

EXEC sp_attach_schedule
    @job_name = N'JobHorariosMultiples',
    @schedule_name = N'Horario_6PM_LunesAViernes';

-- Asociar el Job al servidor
EXEC sp_add_jobserver
    @job_name = N'JobHorariosMultiples',
    @server_name = N'(local)';
GO

