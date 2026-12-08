-- Subsistema de seguridad (MySQL/MariaDB, base sigh_gr01 del prototipo Java): perfiles y administrador.
-- Mismos datos que App_Data\sigh_gr01_seguridad_sqlserver.sql del proyecto .NET. Idempotente.
--   C:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 sigh_gr01 < sigh_gr01_seguridad_mysql.sql
USE sigh_gr01;
SET NAMES utf8mb4;

START TRANSACTION;

INSERT INTO xeper_perfi (XEPER_CODIGO, XEPER_DESCRI, XEPER_OBSER) VALUES
('ADMIN001', 'Administrador', 'Acceso a los módulos de seguridad: usuarios y asignación de perfiles'),
('ROL_ADMI', 'Administrador del Sistema', 'Acceso total a configuración, seguridad, auditoría y catálogos'),
('ROL_ADMS', 'Personal de Admisión', 'Gestión de pacientes, agendas de turnos y citas médicas'),
('ROL_MEDI', 'Médico Asistencial', 'Registro de atenciones, diagnóstico CIE-10, prescripciones y órdenes'),
('ROL_ENFE', 'Personal de Enfermería', 'Registro de triaje, signos vitales y cuidados de hospitalización'),
('ROL_LABO', 'Técnico de Laboratorio', 'Recepción de muestras biológicas y validación de resultados'),
('ROL_FARM', 'Farmacéutico', 'Gestión de catálogo de medicamentos, lotes y dispensación'),
('ROL_FACT', 'Personal de Facturación y Caja', 'Gestión de cuentas hospitalarias, cargos, cobros y comprobantes'),
('ROL_DIRE', 'Director Médico / Hospitalario', 'Consulta de indicadores clínicos, reportes de gestión y auditoría')
ON DUPLICATE KEY UPDATE XEPER_DESCRI = VALUES(XEPER_DESCRI), XEPER_OBSER = VALUES(XEPER_OBSER);

-- sullivan es el administrador: perfil ADMIN001 vigente.
INSERT INTO xeuxp_usupe (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI, XEUXP_FECRET)
SELECT u.XEUSU_PASWD, 'ADMIN001', '2026-11-30', NULL
FROM xeusu_usuar u
WHERE u.XEUSU_LOGIN = 'sullivan'
  AND NOT EXISTS (SELECT 1 FROM xeuxp_usupe a WHERE a.XEUSU_PASWD = u.XEUSU_PASWD
                  AND a.XEPER_CODIGO = 'ADMIN001' AND a.XEUXP_FECRET IS NULL);

COMMIT;

SELECT (SELECT COUNT(*) FROM xeper_perfi) AS perfiles,
       (SELECT COUNT(*) FROM xeusu_usuar) AS usuarios,
       (SELECT COUNT(*) FROM xeuxp_usupe WHERE XEUXP_FECRET IS NULL) AS asignaciones_vigentes;
