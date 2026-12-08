-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 02-12-2026 a las 14:42:19
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `sigh_gr01`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `agenda`
--

CREATE TABLE `agenda` (
  `AGEN_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la agenda médica',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Profesional de salud asignado',
  `PEESP_CODIGO` int(11) NOT NULL COMMENT 'Especialidad programada',
  `CONS_CODIGO` int(11) NOT NULL COMMENT 'Consultorio asignado para la agenda',
  `AGEN_DIASEM` tinyint(4) NOT NULL COMMENT 'Día de la semana (1=Lunes a 7=Domingo)',
  `AGEN_HORINI` time NOT NULL COMMENT 'Hora de inicio de la jornada',
  `AGEN_HORFIN` time NOT NULL COMMENT 'Hora de finalización de la jornada',
  `AGEN_DURACION` smallint(6) NOT NULL DEFAULT 20 COMMENT 'Duración de cada turno en minutos',
  `AGEN_DESDE` date NOT NULL COMMENT 'Fecha de inicio de vigencia de la agenda',
  `AGEN_HASTA` date DEFAULT NULL COMMENT 'Fecha de fin de vigencia',
  `AGEN_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado de la agenda: A activa, I inactiva, S suspendida'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Disponibilidad por profesional, especialidad, consultorio y periodo, requerida por la gestión de citas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asignacion_cama`
--

CREATE TABLE `asignacion_cama` (
  `ASCA_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la asignación de cama',
  `HOHOS_CODIGO` int(11) NOT NULL COMMENT 'Hospitalización asociada',
  `HOCAM_CODIGO` int(11) NOT NULL COMMENT 'Cama asignada',
  `PEPER_CODIGO` char(10) DEFAULT NULL COMMENT 'Personal que realizó la asignación',
  `ASCA_INICIO` datetime NOT NULL COMMENT 'Fecha y hora de inicio de ocupación',
  `ASCA_FIN` datetime DEFAULT NULL COMMENT 'Fecha y hora de liberación de la cama',
  `ASCA_MOTIVO` varchar(200) DEFAULT NULL COMMENT 'Motivo o detalle de la asignación'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Historial de ocupación de camas por hospitalización, con periodo y responsable';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cama`
--

CREATE TABLE `cama` (
  `HOCAM_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la cama',
  `HABI_CODIGO` int(11) NOT NULL COMMENT 'Habitación donde está ubicada la cama',
  `HOCAM_NUMERO` varchar(20) NOT NULL COMMENT 'Número de la cama (ej: CAMA-101-A)',
  `HOCAM_ESTADO` varchar(20) NOT NULL DEFAULT 'DISPONIBLE' COMMENT 'DISPONIBLE, OCUPADA, LIMPIEZA, MANTENIMIENTO, RESERVADA',
  `HOCAM_UNIDAD` varchar(60) DEFAULT NULL COMMENT 'Descripción o etiqueta de la unidad funcional'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Camas hospitalarias';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cargo_facturable`
--

CREATE TABLE `cargo_facturable` (
  `FCCAR_CODIGO` int(11) NOT NULL COMMENT 'Identificador del cargo facturable',
  `FCCUE_CODIGO` int(11) NOT NULL COMMENT 'Cuenta hospitalaria asociada',
  `TASE_CODIGO` int(11) DEFAULT NULL COMMENT 'Tarifa de referencia aplicada',
  `FCCAR_CONCEP` varchar(100) NOT NULL COMMENT 'Descripción del concepto facturado',
  `FCCAR_CANTID` int(11) NOT NULL DEFAULT 1 COMMENT 'Cantidad del servicio o insumo brindado',
  `FCCAR_PREUNI` decimal(10,2) NOT NULL COMMENT 'Precio unitario aplicado',
  `FCCAR_DESCUE` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Descuento monetario aplicado',
  `FCCAR_SUBTOT` decimal(12,2) NOT NULL COMMENT 'Subtotal neto del cargo (cantidad * precio - descuento)',
  `FCCAR_FECHA` datetime NOT NULL COMMENT 'Fecha y hora del cargo',
  `FCCAR_ESTADO` varchar(10) NOT NULL DEFAULT 'ACTIVO' COMMENT 'Estado: ACTIVO o ANULADO',
  `FCCAR_MOTANU` varchar(200) DEFAULT NULL COMMENT 'Motivo de anulación si aplica'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Cargos facturables imputados a una cuenta';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cita`
--

CREATE TABLE `cita` (
  `PACIT_CODIGO` int(11) NOT NULL COMMENT 'Identificador único de la cita médica',
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Paciente asociado a la cita',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Profesional de salud asignado',
  `AGEN_CODIGO` int(11) DEFAULT NULL COMMENT 'Agenda programada origen de la cita',
  `PACIT_FECHA` date NOT NULL COMMENT 'Fecha agendada para la cita',
  `PACIT_HORA` time NOT NULL COMMENT 'Hora agendada para la cita',
  `PACIT_MOTIVO` varchar(200) NOT NULL COMMENT 'Motivo de consulta indicado al agendar',
  `PACIT_ESTADO` varchar(15) NOT NULL DEFAULT 'PROGRAMADA' COMMENT 'PROGRAMADA, CONFIRMADA, ATENDIDA, CANCELADA, NO_ASISTIO',
  `PACIT_HORLLE` datetime DEFAULT NULL COMMENT 'Hora real de llegada del paciente (triaje/sala)',
  `PACIT_MOTCAM` varchar(200) DEFAULT NULL COMMENT 'Motivo de cambio o cancelación de la cita',
  `PACIT_FECREG` datetime NOT NULL COMMENT 'Fecha y hora de registro de la cita',
  `PACIT_CONSUL` varchar(80) DEFAULT NULL COMMENT 'Consultorio o sala asignada'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Citas médicas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clalr_alerg`
--

CREATE TABLE `clalr_alerg` (
  `CLALR_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la alerta de alergia',
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Paciente afectado',
  `CLALR_ALERGE` varchar(12) NOT NULL COMMENT 'Código o tipo del alérgeno (MEDICAMENTO, ALIMENTO, AMBIENTAL)',
  `CLALR_REACCI` varchar(300) NOT NULL COMMENT 'Descripción de la reacción alérgica adversa',
  `CLALR_VERIFI` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Estado de verificación médica (1=Verificada, 0=Sospecha)',
  `CLALR_FECREG` datetime NOT NULL COMMENT 'Fecha y hora de registro de la alergia',
  `CLALR_FUENTE` varchar(120) DEFAULT NULL COMMENT 'Fuente de la información (Paciente, Familiar, Prueba)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Alergia o reacción adversa conocida del paciente, con fuente y estado de verificación';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clate_atenc`
--

CREATE TABLE `clate_atenc` (
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Identificador único de la atención clínica',
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Paciente atendido',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Profesional médico responsable',
  `PACIT_CODIGO` int(11) DEFAULT NULL COMMENT 'Cita médica asociada si proviene de consulta agendada',
  `CLATE_TIPO` varchar(12) NOT NULL COMMENT 'Tipo de atención: CONSULTA o EMERGENCIA',
  `CLATE_FECHA` datetime NOT NULL COMMENT 'Fecha y hora de inicio de la atención',
  `CLATE_MOTIVO` varchar(300) NOT NULL COMMENT 'Motivo de consulta y enfermedad actual',
  `CLATE_SINTOM` text DEFAULT NULL COMMENT 'Síntomas referidos y anamnesis',
  `CLATE_EXPLOR` text DEFAULT NULL COMMENT 'Hallazgos de la exploración física',
  `CLATE_INDICA` text DEFAULT NULL COMMENT 'Indicaciones generales y plan terapéutico',
  `CLATE_TRIAJE` tinyint(4) DEFAULT NULL COMMENT 'Nivel de triaje Manchester (1 Rojo, 2 Naranja, 3 Amarillo, 4 Verde, 5 Azul)',
  `CLATE_DISPOS` varchar(20) DEFAULT NULL COMMENT 'Destino del paciente: ALTA, HOSPITALIZACION, OBSERVACION, REFERENCIA',
  `CLATE_PROREV` date DEFAULT NULL COMMENT 'Fecha sugerida para próxima revisión o control',
  `CLATE_ESTADO` varchar(15) NOT NULL DEFAULT 'EN_ELABORACION' COMMENT 'EN_ELABORACION, FINALIZADA, ANULADA',
  `CLATE_FECFIN` datetime DEFAULT NULL COMMENT 'Fecha y hora de cierre de la atención médica',
  `CLATE_PRESIS` int(11) DEFAULT NULL COMMENT 'Signos vitales: Presión arterial sistólica (mmHg)',
  `CLATE_PREDIA` int(11) DEFAULT NULL COMMENT 'Signos vitales: Presión arterial diastólica (mmHg)',
  `CLATE_FCARD` int(11) DEFAULT NULL COMMENT 'Signos vitales: Frecuencia cardíaca (lpm)',
  `CLATE_FRESP` int(11) DEFAULT NULL COMMENT 'Signos vitales: Frecuencia respiratoria (rpm)',
  `CLATE_TEMP` decimal(5,2) DEFAULT NULL COMMENT 'Signos vitales: Temperatura corporal (°C)',
  `CLATE_SATUR` decimal(5,2) DEFAULT NULL COMMENT 'Signos vitales: Saturación de oxígeno SpO2 (%)',
  `CLATE_PESO` decimal(6,2) DEFAULT NULL COMMENT 'Signos vitales: Peso corporal (kg)',
  `CLATE_TALLA` decimal(5,2) DEFAULT NULL COMMENT 'Signos vitales: Talla o estatura (cm)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Atenciones de consulta externa y emergencia';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cldia_diagn`
--

CREATE TABLE `cldia_diagn` (
  `CLDIA_CODIGO` int(11) NOT NULL COMMENT 'Identificador del diagnóstico',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica asociada',
  `CLDIA_CIE10` varchar(8) NOT NULL COMMENT 'Código internacional CIE-10 (ej: J00, I10, E11)',
  `CLDIA_DESCRI` varchar(200) NOT NULL COMMENT 'Descripción del diagnóstico clínico',
  `CLDIA_TIPO` varchar(12) NOT NULL DEFAULT 'PRESUNTIVO' COMMENT 'Tipo: PRESUNTIVO o DEFINITIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Diagnósticos CIE-10 de una atención';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cldoc_docli`
--

CREATE TABLE `cldoc_docli` (
  `CLDOC_CODIGO` int(11) NOT NULL COMMENT 'Identificador del documento clínico adjunto',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica a la que pertenece',
  `PEPER_CODIGO` char(10) DEFAULT NULL COMMENT 'Persona o profesional autor del documento',
  `CLDOC_PREDEC` int(11) DEFAULT NULL COMMENT 'Documento predecesor en caso de versión o adenda',
  `CLDOC_TIPO` varchar(30) NOT NULL COMMENT 'Tipo de documento (INFORME, CONSENTIMIENTO, EPICRISIS, ADENDA)',
  `CLDOC_TITULO` varchar(150) NOT NULL COMMENT 'Título o resumen descriptivo del documento',
  `CLDOC_URI` varchar(500) NOT NULL COMMENT 'Ruta física o URI de almacenamiento seguro',
  `CLDOC_HASH` char(64) NOT NULL COMMENT 'Hash SHA-256 para verificación de integridad',
  `CLDOC_FECHA` datetime NOT NULL COMMENT 'Fecha y hora de registro del documento',
  `CLDOC_CONTEN` text DEFAULT NULL COMMENT 'Contenido textual estructurado o resumen clínico'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Documento adjunto a una atención clínica, con metadatos, integridad y trazabilidad';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clpre_presc`
--

CREATE TABLE `clpre_presc` (
  `CLPRE_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la prescripción',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica asociada',
  `FAMED_CODIGO` int(11) NOT NULL COMMENT 'Medicamento prescrito',
  `CLPRE_DOSIS` varchar(40) NOT NULL COMMENT 'Dosis indicada (ej: 1 comprimido, 10 ml)',
  `CLPRE_VIA` varchar(20) NOT NULL COMMENT 'Vía de administración (ORAL, INTRAVENOSA, INTRAMUSCULAR)',
  `CLPRE_FRECUE` varchar(40) NOT NULL COMMENT 'Frecuencia de administración (ej: cada 8 horas)',
  `CLPRE_DURACI` varchar(40) NOT NULL COMMENT 'Duración del tratamiento (ej: por 5 días)',
  `CLPRE_CANTID` int(11) NOT NULL COMMENT 'Cantidad total de unidades prescritas',
  `CLPRE_CANDIS` int(11) NOT NULL DEFAULT 0 COMMENT 'Cantidad de unidades efectivamente dispensadas',
  `CLPRE_INSTRU` varchar(300) DEFAULT NULL COMMENT 'Instrucciones adicionales para el paciente',
  `CLPRE_JUSTIF` varchar(300) DEFAULT NULL COMMENT 'Justificación ante alertas de interacción o alergia',
  `CLPRE_ESTADO` varchar(15) NOT NULL DEFAULT 'VIGENTE' COMMENT 'VIGENTE, DISPENSADA, PARCIAL, ANULADA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Prescripciones médicas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `consultorio`
--

CREATE TABLE `consultorio` (
  `CONS_CODIGO` int(11) NOT NULL COMMENT 'Identificador del consultorio',
  `CONS_NOMBRE` varchar(80) NOT NULL COMMENT 'Nombre o código visible del consultorio',
  `CONS_UBICACION` varchar(120) DEFAULT NULL COMMENT 'Ubicación física (piso, ala, bloque)',
  `CONS_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado del consultorio: A activo, I inactivo, M mantenimiento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Consultorios habilitados para la programación de agendas médicas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fadis_dispe`
--

CREATE TABLE `fadis_dispe` (
  `FADIS_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la dispensación',
  `CLPRE_CODIGO` int(11) NOT NULL COMMENT 'Prescripción médica atendida',
  `FALOT_CODIGO` int(11) NOT NULL COMMENT 'Lote de donde se extrajo el medicamento',
  `FADIS_CANTID` int(11) NOT NULL COMMENT 'Cantidad de unidades entregadas',
  `AUD_AUTOR` char(10) NOT NULL COMMENT 'Farmacéutico que realizó la entrega',
  `FADIS_FECHA` datetime NOT NULL COMMENT 'Fecha y hora de la entrega del medicamento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Dispensación de medicamentos';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `falot_lote`
--

CREATE TABLE `falot_lote` (
  `FALOT_CODIGO` int(11) NOT NULL COMMENT 'Identificador del lote',
  `FAMED_CODIGO` int(11) NOT NULL COMMENT 'Medicamento al que corresponde el lote',
  `FALOT_NUMERO` varchar(30) NOT NULL COMMENT 'Número o código del lote del fabricante',
  `FALOT_FECCAD` date NOT NULL COMMENT 'Fecha de caducidad del lote',
  `FALOT_CANINI` int(11) NOT NULL COMMENT 'Cantidad de unidades ingresadas inicialmente',
  `FALOT_CANDIS` int(11) NOT NULL COMMENT 'Cantidad de unidades actualmente disponibles',
  `FALOT_FECING` datetime NOT NULL COMMENT 'Fecha y hora de ingreso del lote al almacén'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Lotes de medicamentos';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `famed_medic`
--

CREATE TABLE `famed_medic` (
  `FAMED_CODIGO` int(11) NOT NULL COMMENT 'Identificador del medicamento',
  `FAMED_CODIGOM` varchar(20) NOT NULL COMMENT 'Código institucional o barra del medicamento',
  `FAMED_NOMBRE` varchar(100) NOT NULL COMMENT 'Nombre comercial o descriptivo del producto',
  `FAMED_PRIACT` varchar(100) NOT NULL COMMENT 'Principio activo (DCI)',
  `FAMED_PRESEN` varchar(50) NOT NULL COMMENT 'Forma farmacéutica (Tableta, Jarabe, Ampolla)',
  `FAMED_CONCEN` varchar(30) NOT NULL COMMENT 'Concentración (ej: 500 mg, 1 g, 10 mg/ml)',
  `FAMED_UNIDAD` varchar(15) NOT NULL COMMENT 'Unidad de medida (tableta, ampolla, frasco)',
  `FAMED_STKMIN` int(11) NOT NULL DEFAULT 10 COMMENT 'Nivel mínimo de stock para alerta de reposición',
  `FAMED_PRECIO` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Precio de venta al público institucional',
  `FAMED_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado del medicamento: A activo, I inactivo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Catálogo de medicamentos';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `famov_movin`
--

CREATE TABLE `famov_movin` (
  `FAMOV_CODIGO` int(11) NOT NULL COMMENT 'Identificador del movimiento de inventario',
  `FALOT_CODIGO` int(11) NOT NULL COMMENT 'Lote afectado por el movimiento',
  `FAMOV_TIPO` varchar(12) NOT NULL COMMENT 'Tipo: INGRESO, EGRESO, AJUSTE, DISPENSACION, DEVOLUCION',
  `FAMOV_CANTID` int(11) NOT NULL COMMENT 'Cantidad de unidades afectadas',
  `FAMOV_MOTIVO` varchar(200) DEFAULT NULL COMMENT 'Motivo o justificación del movimiento',
  `AUD_AUTOR` char(10) NOT NULL COMMENT 'Usuario o personal responsable del movimiento',
  `FAMOV_FECHA` datetime NOT NULL COMMENT 'Fecha y hora exacta del movimiento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Movimientos de inventario';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fcaju_ajus`
--

CREATE TABLE `fcaju_ajus` (
  `FCAJU_CODIGO` int(11) NOT NULL COMMENT 'Identificador del ajuste financiero',
  `FCCUE_CODIGO` int(11) NOT NULL COMMENT 'Cuenta hospitalaria sujeta al ajuste',
  `PEPER_CODIGO` char(10) DEFAULT NULL COMMENT 'Autoridad o auditor que aprobó el ajuste',
  `FCAJU_TIPO` varchar(20) NOT NULL COMMENT 'Tipo: DESCUENTO_AUDITORIA, REVERSA, EXONERACION',
  `FCAJU_MONTO` decimal(12,2) NOT NULL COMMENT 'Monto ajustado',
  `FCAJU_MOTIVO` varchar(300) NOT NULL COMMENT 'Motivo detallado del ajuste financiero',
  `FCAJU_FECHA` datetime NOT NULL COMMENT 'Fecha y hora de registro del ajuste',
  `FCAJU_ESTADO` varchar(15) NOT NULL DEFAULT 'APROBADO' COMMENT 'SOLICITADO, APROBADO, RECHAZADO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Anulación, devolución u otro ajuste monetario con motivo y trazabilidad';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fccue_cuent`
--

CREATE TABLE `fccue_cuent` (
  `FCCUE_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la cuenta hospitalaria',
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Paciente titular de la cuenta',
  `FCCUE_FECAPE` datetime NOT NULL COMMENT 'Fecha y hora de apertura de la cuenta',
  `FCCUE_TOTAL` decimal(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total acumulado de cargos activos',
  `FCCUE_SALDO` decimal(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Saldo pendiente de liquidación',
  `FCCUE_ESTADO` varchar(12) NOT NULL DEFAULT 'ABIERTA' COMMENT 'Estado: ABIERTA, REVISADA, CERRADA, LIQUIDADA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Cuenta del paciente para liquidación de servicios hospitalarios';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fcdoc_dfac`
--

CREATE TABLE `fcdoc_dfac` (
  `FCDOC_CODIGO` int(11) NOT NULL COMMENT 'Identificador del documento tributario',
  `FCCUE_CODIGO` int(11) NOT NULL COMMENT 'Cuenta hospitalaria liquidada',
  `FCDOC_NUMDOC` varchar(30) NOT NULL COMMENT 'Número de factura SRI (ej: 001-001-000000123)',
  `FCDOC_TIPO` varchar(20) NOT NULL DEFAULT 'FACTURA' COMMENT 'Tipo: FACTURA, NOTA_CREDITO, RECIBO',
  `FCDOC_FECHA` datetime NOT NULL COMMENT 'Fecha y hora de emisión del comprobante',
  `FCDOC_SUBTOT` decimal(12,2) NOT NULL COMMENT 'Subtotal gravado/exento',
  `FCDOC_IMP` decimal(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Monto de IVA liquidado',
  `FCDOC_TOTAL` decimal(12,2) NOT NULL COMMENT 'Importe total de la factura',
  `FCDOC_ESTADO` varchar(15) NOT NULL DEFAULT 'EMITIDO' COMMENT 'EMITIDO, ANULADO, AUTORIZADO_SRI',
  `FCDOC_URI` varchar(500) DEFAULT NULL COMMENT 'Ruta del archivo XML/PDF de la factura electrónica'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Documento de facturación o comprobante emitido para una cuenta hospitalaria';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fcpag_pago`
--

CREATE TABLE `fcpag_pago` (
  `FCPAG_CODIGO` int(11) NOT NULL COMMENT 'Identificador del pago',
  `FCCUE_CODIGO` int(11) NOT NULL COMMENT 'Cuenta hospitalaria receptora del abono',
  `FCPAG_NUMCOM` varchar(20) NOT NULL COMMENT 'Número de recibo o comprobante de pago',
  `FCPAG_MONTO` decimal(12,2) NOT NULL COMMENT 'Monto económico abonado',
  `FCPAG_FORMA` varchar(15) NOT NULL COMMENT 'Forma de pago: EFECTIVO, TARJETA, TRANSFERENCIA',
  `FCPAG_FECHA` datetime NOT NULL COMMENT 'Fecha y hora del cobro',
  `AUD_AUTOR` char(10) NOT NULL COMMENT 'Cajero o personal responsable que recibió el pago',
  `FCPAG_ESTADO` varchar(10) NOT NULL DEFAULT 'ACTIVO' COMMENT 'Estado: ACTIVO o ANULADO',
  `FCPAG_MOTANU` varchar(200) DEFAULT NULL COMMENT 'Motivo de anulación en caso de reversa'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pagos y comprobantes de recaudación';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `habitacion`
--

CREATE TABLE `habitacion` (
  `HABI_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la habitación',
  `UNHO_CODIGO` int(11) NOT NULL COMMENT 'Unidad hospitalaria a la que pertenece',
  `HABI_NUMERO` varchar(20) NOT NULL COMMENT 'Número o identificador visible de la habitación (ej: H-101)',
  `HABI_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado de la habitación: A activa, I inactiva, M mantenimiento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Habitación perteneciente a una unidad hospitalaria y contenedora de camas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hospitalizacion`
--

CREATE TABLE `hospitalizacion` (
  `HOHOS_CODIGO` int(11) NOT NULL COMMENT 'Identificador del episodio de hospitalización',
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Paciente hospitalizado',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Médico que autoriza el ingreso',
  `HOCAM_CODIGO` int(11) NOT NULL COMMENT 'Cama actual asignada al paciente',
  `CLATE_CODIGO` int(11) DEFAULT NULL COMMENT 'Atención de origen (consulta o emergencia)',
  `HOHOS_FECING` datetime NOT NULL COMMENT 'Fecha y hora de ingreso a hospitalización',
  `HOHOS_DIAING` varchar(200) NOT NULL COMMENT 'Diagnóstico principal de ingreso',
  `HOHOS_ALTMED` datetime DEFAULT NULL COMMENT 'Fecha y hora del alta médica',
  `HOHOS_ALTADM` datetime DEFAULT NULL COMMENT 'Fecha y hora del alta administrativa / facturación',
  `HOHOS_ESTADO` varchar(15) NOT NULL DEFAULT 'ACTIVA' COMMENT 'ACTIVA, ALTA_MEDICA, CERRADA, TRASLADADA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Episodios de hospitalización de pacientes';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `hotra_trasl`
--

CREATE TABLE `hotra_trasl` (
  `HOTRA_CODIGO` int(11) NOT NULL COMMENT 'Identificador del traslado de cama',
  `HOHOS_CODIGO` int(11) NOT NULL COMMENT 'Episodio de hospitalización asociado',
  `HOCAM_ORIGEN` int(11) NOT NULL COMMENT 'Cama de origen del paciente',
  `HOCAM_DESTINO` int(11) NOT NULL COMMENT 'Cama de destino del paciente',
  `HOTRA_FECHA` datetime NOT NULL COMMENT 'Fecha y hora en que se ejecutó el traslado',
  `AUD_AUTOR` char(10) NOT NULL COMMENT 'Personal responsable del traslado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Traslados entre camas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `imord_ordim`
--

CREATE TABLE `imord_ordim` (
  `IMORD_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la orden de imagen',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica asociada',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Médico solicitante',
  `IMINF_CODINF` int(11) DEFAULT NULL COMMENT 'Médico radiólogo que valida el informe',
  `IMORD_TIPO` varchar(50) NOT NULL COMMENT 'Modalidad (RAYOS_X, ECOGRAFIA, TOMOGRAFIA, RESONANCIA)',
  `IMORD_REGION` varchar(50) DEFAULT NULL COMMENT 'Región anatómica a explorar (Tórax, Abdomen, Cráneo, etc.)',
  `IMORD_PRIORI` varchar(15) NOT NULL DEFAULT 'RUTINA' COMMENT 'Prioridad: RUTINA o URGENTE',
  `IMORD_INDIC` text NOT NULL COMMENT 'Sospecha e indicación clínica del estudio',
  `IMORD_FECSOL` datetime NOT NULL COMMENT 'Fecha y hora de solicitud',
  `IMORD_FECPRO` datetime DEFAULT NULL COMMENT 'Fecha programada para la toma de la imagen',
  `IMORD_ESTADO` varchar(15) NOT NULL DEFAULT 'SOLICITADA' COMMENT 'SOLICITADA, AGENDADA, REALIZADA, INFORMADA, ANULADA',
  `IMINF_HALLA` text DEFAULT NULL COMMENT 'Descripción técnica de los hallazgos radiológicos',
  `IMINF_CONCL` text DEFAULT NULL COMMENT 'Conclusión diagnóstica del radiólogo',
  `IMINF_FECVAL` datetime DEFAULT NULL COMMENT 'Fecha y hora de validación del informe radiológico',
  `IMINF_ESTADO` varchar(15) DEFAULT NULL COMMENT 'Estado del informe (PRELIMINAR, DEFINITIVO)',
  `IMINF_URI` varchar(500) DEFAULT NULL COMMENT 'Ubicación PACS o repositorio de archivos DICOM/PDF'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Solicitud, ejecución e informe validado de un estudio de diagnóstico por imagen';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `laord_orden`
--

CREATE TABLE `laord_orden` (
  `LAORD_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la orden de laboratorio',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica origen de la orden',
  `LAORD_PRIORI` varchar(10) NOT NULL DEFAULT 'RUTINA' COMMENT 'Prioridad: RUTINA o URGENTE',
  `LAORD_FECSOL` datetime NOT NULL COMMENT 'Fecha y hora de la solicitud médica',
  `LAORD_ESTADO` varchar(20) NOT NULL DEFAULT 'REGISTRADA' COMMENT 'REGISTRADA, MUESTRA_RECIBIDA, EN_PROCESO, VALIDADA, ANULADA',
  `LAORD_CODMUE` varchar(20) DEFAULT NULL COMMENT 'Código de barras o identificador de muestra',
  `LAORD_FECMUE` datetime DEFAULT NULL COMMENT 'Fecha y hora de toma o recepción de muestra',
  `LAORD_INCIDE` varchar(300) DEFAULT NULL COMMENT 'Incidencias con la muestra (hemólisis, coagulación, etc.)',
  `LAORD_TIPMUE` varchar(40) DEFAULT NULL COMMENT 'Tipo de muestra biológica (SANGRE, ORINA, HECES, LCR)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Órdenes de laboratorio clínico';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `lares_resla`
--

CREATE TABLE `lares_resla` (
  `LADET_CODIGO` int(11) NOT NULL COMMENT 'Identificador del resultado de la prueba',
  `LAORD_CODIGO` int(11) NOT NULL COMMENT 'Orden de laboratorio asociada',
  `LADET_RESULT` varchar(100) DEFAULT NULL COMMENT 'Valor cuantitativo o cualitativo del resultado',
  `LADET_CRITIC` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Indicador de valor de alerta/pánico (1=Sí, 0=No)',
  `LADET_VERSIO` int(11) NOT NULL DEFAULT 1 COMMENT 'Versión del resultado en caso de rectificación',
  `LADET_ESTADO` varchar(15) NOT NULL DEFAULT 'PENDIENTE' COMMENT 'PENDIENTE, PRELIMINAR, VALIDADO, RECTIFICADO',
  `LADET_FECRES` datetime DEFAULT NULL COMMENT 'Fecha y hora de procesamiento técnico',
  `AUD_AUTOR` char(10) DEFAULT NULL COMMENT 'Personal de laboratorio que valida el resultado',
  `LADET_FECVAL` datetime DEFAULT NULL COMMENT 'Fecha y hora de validación clínica',
  `LARES_NOMEXA` varchar(120) DEFAULT NULL COMMENT 'Nombre del parámetro o examen analizado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Resultado asociado a una prueba solicitada dentro de una orden de laboratorio, con estado y validación';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `papac_pacie`
--

CREATE TABLE `papac_pacie` (
  `PAPAC_CODIGO` int(11) NOT NULL COMMENT 'Identificador único del paciente',
  `PAPAC_NUMHC` varchar(12) NOT NULL COMMENT 'Número único de historia clínica del paciente',
  `PAPAC_TIPDOC` char(1) NOT NULL COMMENT 'Tipo de documento: C cédula, P pasaporte, R refugiado, X provisional',
  `PAPAC_NUMDOC` varchar(20) DEFAULT NULL COMMENT 'Número de identificación del paciente',
  `PAPAC_NOMBRE` varchar(60) NOT NULL COMMENT 'Nombres del paciente',
  `PAPAC_APELLI` varchar(60) NOT NULL COMMENT 'Apellidos del paciente',
  `PAPAC_FECNAC` date DEFAULT NULL COMMENT 'Fecha de nacimiento',
  `PAPAC_SEXO` char(1) NOT NULL COMMENT 'Sexo biológico del paciente: M masculino, F femenino',
  `PAPAC_DIRECC` varchar(200) DEFAULT NULL COMMENT 'Dirección domiciliaria del paciente',
  `PAPAC_TELEF` varchar(15) DEFAULT NULL COMMENT 'Teléfono de contacto',
  `PAPAC_EMAIL` varchar(100) DEFAULT NULL COMMENT 'Correo electrónico',
  `PAPAC_CONEME` varchar(100) DEFAULT NULL COMMENT 'Nombre del contacto de emergencia',
  `PAPAC_TELEME` varchar(15) DEFAULT NULL COMMENT 'Teléfono del contacto de emergencia',
  `PAPAC_PROVIS` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Indicador de paciente provisional/NN (1=Sí, 0=No)',
  `PAPAC_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado del paciente: A activo, I inactivo',
  `PAPAC_FECREG` datetime NOT NULL COMMENT 'Fecha y hora de registro en el hospital'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Registro único de pacientes';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pecar_cargo`
--

CREATE TABLE `pecar_cargo` (
  `PEDEP_CODIGO` char(3) NOT NULL COMMENT 'Código del departamento asociado',
  `PECAR_CODIGO` char(3) NOT NULL COMMENT 'Código del cargo dentro del departamento',
  `PECAR_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del cargo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar la gestión de los cargos que pertenecerán a un departamento';

--
-- Volcado de datos para la tabla `pecar_cargo`
--

INSERT INTO `pecar_cargo` (`PEDEP_CODIGO`, `PECAR_CODIGO`, `PECAR_DESCRI`) VALUES
('ADM', '001', 'Recepcionista'),
('ADM', '002', 'Contador'),
('ADM', '003', 'Asistente administrativo'),
('ADM', '004', 'Gerente administrativo'),
('ADM', '005', 'Secretario'),
('CIR', '001', 'Cirujano general'),
('CIR', '002', 'Anestesiólogo'),
('CIR', '003', 'Instrumentista quirúrgico'),
('CIR', '004', 'Jefe de Cirugía'),
('ENF', '001', 'Licenciado en enfermería'),
('ENF', '002', 'Auxiliar de enfermería'),
('ENF', '003', 'Enfermero de quirófano'),
('ENF', '004', 'Jefe de enfermería'),
('FAR', '001', 'Químico farmacéutico'),
('FAR', '002', 'Auxiliar de farmacia'),
('FAR', '003', 'Bodeguero de medicamentos'),
('GIN', '001', 'Ginecólogo obstetra'),
('GIN', '002', 'Obstetriz'),
('GIN', '003', 'Auxiliar de enfermería gineco-obstétrica'),
('IMG', '001', 'Radiólogo'),
('IMG', '002', 'Tecnólogo en imagenología'),
('IMG', '003', 'Ecografista'),
('LAB', '001', 'Bioquímico clínico'),
('LAB', '002', 'Técnico de laboratorio'),
('LAB', '003', 'Flebotomista'),
('MED', '001', 'Médico general'),
('MED', '002', 'Médico internista'),
('MED', '003', 'Médico familiar'),
('MED', '004', 'Jefe de Medicina General'),
('NUT', '001', 'Nutricionista clínico'),
('NUT', '002', 'Auxiliar de dietética'),
('PED', '001', 'Pediatra'),
('PED', '002', 'Neonatólogo'),
('PED', '003', 'Enfermero pediátrico'),
('RRH', '001', 'Analista de talento humano'),
('RRH', '002', 'Asistente de nómina'),
('URG', '001', 'Médico de emergencias'),
('URG', '002', 'Enfermero de triaje'),
('URG', '003', 'Paramédico'),
('URG', '004', 'Jefe de Emergencias');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedep_depar`
--

CREATE TABLE `pedep_depar` (
  `PEDEP_CODIGO` char(3) NOT NULL COMMENT 'Código del departamento',
  `PEDEP_DESCRIP` varchar(50) DEFAULT NULL COMMENT 'Descripción del departamento'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes departamentos de la empresa';

--
-- Volcado de datos para la tabla `pedep_depar`
--

INSERT INTO `pedep_depar` (`PEDEP_CODIGO`, `PEDEP_DESCRIP`) VALUES
('ADM', 'Admisión y Gestión de Pacientes'),
('CIR', 'Cirugía'),
('DIR', 'Dirección General y Médica'),
('ENF', 'Servicio de Enfermería y Psiquiatría'),
('FAR', 'Farmacia Hospitalaria y Almacén'),
('FIN', 'Finanzas, Caja y Facturación'),
('GIN', 'Ginecología y Obstetricia'),
('IMG', 'Imagenología'),
('LAB', 'Laboratorio Clínico y Patología'),
('MED', 'Servicio Médico y Consulta Externa'),
('NUT', 'Nutrición y Dietética'),
('PED', 'Pediatría'),
('RRH', 'Talento Humano'),
('SIS', 'Tecnologías de la Información'),
('SOP', 'Servicio de Odontopediatría.'),
('URG', 'Emergencias');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peesc_civil`
--

CREATE TABLE `peesc_civil` (
  `PEESC_CODIGO` char(1) NOT NULL COMMENT 'Código del estado civil (S, C, D, V, U)',
  `PEESC_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del estado civil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para la gestión del estado civil de una persona';

--
-- Volcado de datos para la tabla `peesc_civil`
--

INSERT INTO `peesc_civil` (`PEESC_CODIGO`, `PEESC_DESCRI`) VALUES
('C', 'Casado'),
('D', 'Divorciado'),
('S', 'Soltero'),
('U', 'Unión libre'),
('V', 'Viudo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peesp_espec`
--

CREATE TABLE `peesp_espec` (
  `PEESP_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la especialidad',
  `PEESP_NOMBRE` varchar(60) NOT NULL COMMENT 'Nombre de la especialidad médica',
  `PEESP_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado de la especialidad: A activo, I inactivo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Especialidades médicas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pegen_genero`
--

CREATE TABLE `pegen_genero` (
  `PEGEN_CODIGO` char(1) NOT NULL COMMENT 'Código del género (M, F, O)',
  `PEGEN_DESCRI` varchar(50) DEFAULT NULL COMMENT 'Descripción del género'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para gestionar el género de una persona';

--
-- Volcado de datos para la tabla `pegen_genero`
--

INSERT INTO `pegen_genero` (`PEGEN_CODIGO`, `PEGEN_DESCRI`) VALUES
('F', 'Femenino'),
('M', 'Masculino');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `peper_perso`
--

CREATE TABLE `peper_perso` (
  `PEPER_CODIGO` char(10) NOT NULL COMMENT 'Código único identificador de la persona',
  `PEGEN_CODIGO` char(1) NOT NULL COMMENT 'Código del género',
  `PEESC_CODIGO` char(1) NOT NULL COMMENT 'Código del estado civil',
  `PEPER_APELLI` varchar(50) NOT NULL COMMENT 'Apellidos de la persona',
  `PEPER_NOMBRE` varchar(50) NOT NULL COMMENT 'Nombres de la persona',
  `PEPER_FECNAC` date NOT NULL COMMENT 'Fecha de nacimiento',
  `PEPER_CEDULA` varchar(10) DEFAULT NULL COMMENT 'Número de cédula de identidad ecuatoriana',
  `PEPER_PASAPO` varchar(15) DEFAULT NULL COMMENT 'Número de pasaporte o identificación extranjera',
  `PEPER_EMAIL` varchar(50) DEFAULT NULL COMMENT 'Correo electrónico de contacto',
  `PEPER_CARFAM` decimal(2,0) NOT NULL DEFAULT 0 COMMENT 'Número de cargas familiares',
  `PEPER_FOTO` varchar(100) NOT NULL DEFAULT 'default.png' COMMENT 'Ruta o nombre de la foto de perfil',
  `PEPER_DISCAPACIDAD` char(1) NOT NULL DEFAULT 'N' COMMENT 'Indicador de discapacidad (S/N)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para gestionar las personas que harán uso del sistema';

--
-- Volcado de datos para la tabla `peper_perso`
--

INSERT INTO `peper_perso` (`PEPER_CODIGO`, `PEGEN_CODIGO`, `PEESC_CODIGO`, `PEPER_APELLI`, `PEPER_NOMBRE`, `PEPER_FECNAC`, `PEPER_CEDULA`, `PEPER_PASAPO`, `PEPER_EMAIL`, `PEPER_CARFAM`, `PEPER_FOTO`, `PEPER_DISCAPACIDAD`) VALUES
('PER-000001', 'M', 'S', 'Sullivan', 'James', '2000-01-01', '1234567890', NULL, NULL, 0, 'PER-000001.jpg', 'N'),
('PER-000002', 'M', 'C', 'Andrade Villacís', 'Carlos Eduardo', '1978-03-14', '1728813997', NULL, 'carlos.andrade@sigh.example.com', 4, 'default.png', 'N'),
('PER-000003', 'F', 'C', 'Cevallos Mena', 'María Fernanda', '1985-07-22', '1741141707', NULL, 'maria.cevallos@sigh.example.com', 2, 'default.png', 'N'),
('PER-000004', 'M', 'S', 'Pazmiño Rivera', 'Juan Sebastián', '1992-11-05', NULL, 'AT5839210', 'juan.pazmino@sigh.example.com', 0, 'default.png', 'N'),
('PER-000005', 'F', 'S', 'Salazar Ortiz', 'Andrea Paola', '1994-02-18', '1108844729', NULL, 'andrea.salazar@sigh.example.com', 0, 'default.png', 'N'),
('PER-000006', 'M', 'C', 'Vega Torres', 'Luis Alberto', '1971-09-30', '1306987163', NULL, 'luis.vega@sigh.example.com', 4, 'default.png', 'N'),
('PER-000007', 'F', 'D', 'Moreno Játiva', 'Diana Carolina', '1980-05-09', '0938809324', NULL, 'diana.moreno@sigh.example.com', 2, 'default.png', 'N'),
('PER-000008', 'M', 'S', 'Herrera Basantes', 'Pablo Andrés', '1990-12-01', '0933177842', NULL, 'pablo.herrera@sigh.example.com', 1, 'default.png', 'N'),
('PER-000009', 'F', 'C', 'Zambrano Cedeño', 'Gabriela Alexandra', '1983-06-27', '1314400290', NULL, 'gabriela.zambrano@sigh.example.com', 2, 'default.png', 'N'),
('PER-000010', 'M', 'U', 'Intriago Loor', 'Jorge Luis', '1975-01-19', '0237876800', NULL, 'jorge.intriago@sigh.example.com', 2, 'default.png', 'N'),
('PER-000011', 'F', 'C', 'Guerrero Palacios', 'Verónica Isabel', '1979-10-12', '0258472679', NULL, 'veronica.guerrero@sigh.example.com', 3, 'default.png', 'N'),
('PER-000012', 'M', 'S', 'Narváez Chiriboga', 'Santiago Javier', '1996-04-03', '0156270100', NULL, 'santiago.narvaez@sigh.example.com', 1, 'default.png', 'N'),
('PER-000013', 'F', 'S', 'Aguirre Montalvo', 'Paula Estefanía', '1998-08-25', '1740845209', NULL, 'paula.aguirre@sigh.example.com', 0, 'default.png', 'N'),
('PER-000014', 'M', 'C', 'Bravo Alcívar', 'Fernando Xavier', '1969-02-07', '0919841627', NULL, 'fernando.bravo@sigh.example.com', 4, 'default.png', 'N'),
('PER-000015', 'F', 'V', 'Cárdenas Estrella', 'Lorena Patricia', '1966-12-15', '2418360166', NULL, 'lorena.cardenas@sigh.example.com', 0, 'default.png', 'S'),
('PER-000016', 'M', 'S', 'Tapia Naranjo', 'Diego Armando', '1993-07-11', '1747547519', NULL, 'diego.tapia@sigh.example.com', 1, 'default.png', 'N'),
('PER-000017', 'F', 'S', 'Ruiz Escobar', 'Karla Michelle', '1999-03-29', NULL, 'PA0937412', 'karla.ruiz@sigh.example.com', 0, 'default.png', 'N'),
('PER-000018', 'M', 'C', 'Mora Yánez', 'Ricardo Fabián', '1982-09-16', '0911860328', NULL, 'ricardo.mora@sigh.example.com', 3, 'default.png', 'N'),
('PER-000019', 'F', 'C', 'Jaramillo Reyes', 'Silvana Elizabeth', '1977-11-23', '0250283827', NULL, 'silvana.jaramillo@sigh.example.com', 3, 'default.png', 'N'),
('PER-000020', 'M', 'D', 'Cobos Espinoza', 'Mario Patricio', '1973-04-08', '1731642524', NULL, 'mario.cobos@sigh.example.com', 2, 'default.png', 'N'),
('PER-000021', 'F', 'U', 'Torres Benítez', 'Daniela Alejandra', '1991-01-31', '1015877184', NULL, 'daniela.torres@sigh.example.com', 1, 'default.png', 'N'),
('PER-000022', 'M', 'S', 'Proaño Cisneros', 'Esteban David', '1995-06-14', '1735682054', NULL, 'esteban.proano@sigh.example.com', 0, 'default.png', 'N'),
('PER-000023', 'F', 'C', 'Valencia Moncayo', 'Natalia Cristina', '1984-10-02', '0954893947', NULL, 'natalia.valencia@sigh.example.com', 1, 'default.png', 'N'),
('PER-000024', 'M', 'C', 'Suárez Delgado', 'Byron Wladimir', '1976-08-20', '1311052185', NULL, 'byron.suarez@sigh.example.com', 4, 'default.png', 'N'),
('PER-000025', 'F', 'V', 'Maldonado Pérez', 'Rosa Elena', '1962-05-17', '1114410648', NULL, 'rosa.maldonado@sigh.example.com', 0, 'default.png', 'N'),
('PER-000026', 'M', 'S', 'Chávez Burbano', 'Kevin Mauricio', '2001-02-26', '1721189551', NULL, 'kevin.chavez@sigh.example.com', 1, 'default.png', 'N'),
('PER-000027', 'F', 'C', 'Ponce Lascano', 'Tatiana Marcela', '1981-12-09', '0147615843', NULL, 'tatiana.ponce@sigh.example.com', 2, 'default.png', 'N'),
('PER-000028', 'M', 'C', 'Franco Sánchez', 'Marco Antonio', '1970-03-03', NULL, 'C9084721', 'marco.franco@sigh.example.com', 2, 'default.png', 'N'),
('PER-000029', 'F', 'S', 'Ayala Guamán', 'Estefanía Lucía', '1997-09-13', '0204659080', NULL, 'estefania.ayala@sigh.example.com', 0, 'default.png', 'N'),
('PER-000030', 'M', 'U', 'Quishpe Toapanta', 'Wilson Geovanny', '1987-07-07', '1719110288', NULL, 'wilson.quishpe@sigh.example.com', 2, 'default.png', 'N'),
('PER-000031', 'F', 'C', 'Montenegro Silva', 'Cristina Beatriz', '1974-01-25', '0926663634', NULL, 'cristina.montenegro@sigh.example.com', 4, 'default.png', 'N'),
('PER-000032', 'M', 'S', 'Lara Quinteros', 'Alex Fernando', '2000-10-21', '0248642308', NULL, 'alex.lara@sigh.example.com', 0, 'default.png', 'S'),
('PER-000033', 'F', 'D', 'Yépez Granda', 'Mónica Johanna', '1986-04-14', '1822912802', NULL, 'monica.yepez@sigh.example.com', 2, 'default.png', 'N'),
('PER-000034', 'M', 'C', 'Paredes Vinueza', 'Héctor Raúl', '1967-11-28', '0603703828', NULL, 'hector.paredes@sigh.example.com', 2, 'default.png', 'N'),
('PER-000035', 'F', 'C', 'Cuenca Ordóñez', 'Ivonne Alexandra', '1988-02-09', '2315577870', NULL, 'ivonne.cuenca@sigh.example.com', 2, 'default.png', 'N'),
('PER-000036', 'M', 'C', 'Albán Carrillo', 'Julio César', '1972-06-06', '1005860216', NULL, 'julio.alban@sigh.example.com', 4, 'default.png', 'N'),
('PER-000037', 'F', 'S', 'Núñez Arteaga', 'Belén Anahí', '2002-12-04', '0251083945', NULL, 'belen.nunez@sigh.example.com', 0, 'PER-000037.png', 'N'),
('PER-000038', 'M', 'S', 'Rosero Barahona', 'Henry Patricio', '1989-05-30', '1702658442', NULL, 'henry.rosero@sigh.example.com', 0, 'default.png', 'N'),
('PER-000039', 'F', 'U', 'Sandoval Mejía', 'Pamela Dayana', '1993-08-18', NULL, 'XDA482913', 'pamela.sandoval@sigh.example.com', 2, 'default.png', 'N'),
('PER-000040', 'M', 'C', 'Macías Vera', 'Eduardo Rafael', '1968-07-02', '0250976586', NULL, 'eduardo.macias@sigh.example.com', 2, 'default.png', 'N'),
('PER-000041', 'F', 'C', 'Loza Cabezas', 'Mayra Gisela', '1985-01-12', '0910180512', NULL, 'mayra.loza@sigh.example.com', 2, 'default.png', 'N'),
('PER-000042', 'M', 'S', 'Caiza Oña', 'Miguel Angel', '2004-04-25', '1753289048', NULL, 'miguel14caiza@gmail.com', 0, 'PER-000042.jpg', 'N');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pepro_profe`
--

CREATE TABLE `pepro_profe` (
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Identificador único del profesional de salud',
  `PEPER_CODIGO` char(10) NOT NULL COMMENT 'Persona asociada al profesional',
  `PEESP_CODIGO` int(11) NOT NULL COMMENT 'Especialidad principal del profesional',
  `PEPRO_REGPRO` varchar(20) NOT NULL COMMENT 'Número de registro del profesional de salud (ACESS/MSP)',
  `PEPRO_AGENDA` text DEFAULT NULL COMMENT 'Configuración o disponibilidad general de agenda'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Profesionales de salud';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `qupro_prqui`
--

CREATE TABLE `qupro_prqui` (
  `QUPRO_CODIGO` int(11) NOT NULL COMMENT 'Identificador del procedimiento quirúrgico',
  `CLATE_CODIGO` int(11) NOT NULL COMMENT 'Atención médica asociada',
  `PEPRO_CODIGO` int(11) NOT NULL COMMENT 'Cirujano principal responsable',
  `QUPRO_NOMBRE` varchar(150) NOT NULL COMMENT 'Nombre de la intervención o técnica quirúrgica',
  `QUPRO_FECPRO` datetime NOT NULL COMMENT 'Fecha y hora programada para la cirugía',
  `QUPRO_INICIO` datetime DEFAULT NULL COMMENT 'Hora real de inicio en quirófano',
  `QUPRO_FIN` datetime DEFAULT NULL COMMENT 'Hora real de salida de quirófano',
  `QUPRO_SALA` varchar(50) DEFAULT NULL COMMENT 'Quirófano o sala asignada',
  `QUPRO_ANEST` varchar(100) DEFAULT NULL COMMENT 'Tipo de anestesia administrada',
  `QUPRO_HALLA` text DEFAULT NULL COMMENT 'Descripción de hallazgos intraoperatorios',
  `QUPRO_ESTADO` varchar(15) NOT NULL DEFAULT 'PROGRAMADO' COMMENT 'PROGRAMADO, EN_CURSO, COMPLETADO, SUSPENDIDO',
  `QUPRO_EQUIPO` text DEFAULT NULL COMMENT 'Equipo médico participante (ayudantes, anestesiólogo, instrumentista)',
  `QUPRO_CHECK` text DEFAULT NULL COMMENT 'Lista de verificación de cirugía segura OMS'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Programación y registro de una intervención quirúrgica dentro de una atención clínica';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `seaud_even`
--

CREATE TABLE `seaud_even` (
  `SEAUD_CODIGO` int(11) NOT NULL COMMENT 'Identificador único del evento de auditoría',
  `PEPER_CODIGO` char(10) DEFAULT NULL COMMENT 'Persona o autor que ejecuta la acción',
  `SEAUD_FECHA` datetime NOT NULL COMMENT 'Fecha y hora exacta del evento registrado',
  `SEAUD_MODULO` varchar(30) NOT NULL COMMENT 'Módulo del sistema origen del evento',
  `SEAUD_ACCION` varchar(50) NOT NULL COMMENT 'Acción realizada (LOGIN, INSERT, UPDATE, DELETE, etc.)',
  `SEAUD_ENTID` varchar(60) DEFAULT NULL COMMENT 'Entidad o tabla afectada',
  `SEAUD_IDOBJ` varchar(60) DEFAULT NULL COMMENT 'Identificador del objeto afectado',
  `SEAUD_RESULT` varchar(20) NOT NULL COMMENT 'Resultado de la operación (EXITO, FALLO, ALERTA)',
  `SEAUD_JUSTIF` varchar(300) DEFAULT NULL COMMENT 'Justificación de la operación sensible',
  `SEAUD_ORIGEN` varchar(45) DEFAULT NULL COMMENT 'Dirección IP o terminal de origen',
  `SEAUD_DETALL` text DEFAULT NULL COMMENT 'Detalle completo del evento en formato estructurado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Evento relevante de acceso u operación sensible, con actor, resultado y contexto';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tarifa_servicio`
--

CREATE TABLE `tarifa_servicio` (
  `TASE_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la tarifa',
  `TASE_CONCEPTO` varchar(120) NOT NULL COMMENT 'Nombre o concepto facturable de la prestación',
  `TASE_TIPO` varchar(30) NOT NULL COMMENT 'Categoría (CONSULTA, ESTANCIA, EXAMEN, IMAGEN, CIRUGIA, MEDICAMENTO)',
  `TASE_VALOR` decimal(12,2) NOT NULL COMMENT 'Valor monetario base de la tarifa',
  `TASE_IMPUESTO` decimal(5,2) DEFAULT 0.00 COMMENT 'Porcentaje de IVA aplicable',
  `TASE_DESDE` date NOT NULL COMMENT 'Fecha de entrada en vigencia',
  `TASE_HASTA` date DEFAULT NULL COMMENT 'Fecha de fin de vigencia',
  `TASE_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado: A activo, I inactivo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tarifas vigentes utilizadas para el cálculo de cargos hospitalarios';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `unidad_hospitalaria`
--

CREATE TABLE `unidad_hospitalaria` (
  `UNHO_CODIGO` int(11) NOT NULL COMMENT 'Identificador de la unidad hospitalaria',
  `UNHO_NOMBRE` varchar(100) NOT NULL COMMENT 'Nombre de la unidad (ej: Medicina Interna, Cuidados Intensivos, Pediatría)',
  `UNHO_TIPO` varchar(50) DEFAULT NULL COMMENT 'Tipo de servicio (HOSPITALIZACION, CUIDADOS_CRITICOS, EMERGENCIAS)',
  `UNHO_ESTADO` char(1) NOT NULL DEFAULT 'A' COMMENT 'Estado de la unidad: A activa, I inactiva'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Servicio o unidad asistencial donde se encuentran las habitaciones y camas';

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeest_estad`
--

CREATE TABLE `xeest_estad` (
  `XEEST_CODIGO` char(1) NOT NULL COMMENT 'Código del estado de la entidad',
  `XEEST_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del estado'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para gestionar el estado de las diferentes tablas';

--
-- Volcado de datos para la tabla `xeest_estad`
--

INSERT INTO `xeest_estad` (`XEEST_CODIGO`, `XEEST_DESCRI`) VALUES
('A', 'Activo'),
('B', 'Bloqueado'),
('I', 'Inactivo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeopc_opcio`
--

CREATE TABLE `xeopc_opcio` (
  `XEOPC_CODIGO` char(3) NOT NULL COMMENT 'Código de la opción del sistema',
  `XESIS_CODIGO` char(1) NOT NULL COMMENT 'Código del subsistema al que pertenece',
  `XEOPC_DESCRI` varchar(100) NOT NULL COMMENT 'Descripción o etiqueta de la opción de menú'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar el registro de las diferentes opciones de un sistema';

--
-- Volcado de datos para la tabla `xeopc_opcio`
--

INSERT INTO `xeopc_opcio` (`XEOPC_CODIGO`, `XESIS_CODIGO`, `XEOPC_DESCRI`) VALUES
('1B1', '1', 'Departamentos'),
('1B2', '1', 'Cargos'),
('1B3', '1', 'Personas'),
('1B4', '1', 'Tipos de persona'),
('1P1', '1', 'Rol de pagos'),
('1P2', '1', 'Emitir factura'),
('1R1', '1', 'Reporte de departamentos'),
('1R2', '1', 'Reporte de cargos'),
('1R3', '1', 'Reporte de personas'),
('2B1', '2', 'Bancos'),
('2B2', '2', 'Plan de cuentas'),
('2B3', '2', 'Incidentes'),
('3B1', '3', 'Sistemas'),
('3B2', '3', 'Usuarios'),
('3B3', '3', 'Perfiles'),
('3B4', '3', 'Opciones'),
('3P1', '3', 'Cambiar claves'),
('3P2', '3', 'Asignar usuario a perfil'),
('3P3', '3', 'Asignar opción a perfil'),
('4B1', '4', 'Hospital'),
('4B2', '4', 'Especialidad');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeoxp_opcpe`
--

CREATE TABLE `xeoxp_opcpe` (
  `XEOPC_CODIGO` char(3) NOT NULL COMMENT 'Código de la opción del sistema',
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Código del perfil asignado',
  `XEOXP_FECASI` date NOT NULL COMMENT 'Fecha de asignación de la opción al perfil',
  `XEOXP_FECRET` date DEFAULT NULL COMMENT 'Fecha de retiro de la opción'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para llevar el registro de las opciones que pertenecen a un perfil';

--
-- Volcado de datos para la tabla `xeoxp_opcpe`
--

INSERT INTO `xeoxp_opcpe` (`XEOPC_CODIGO`, `XEPER_CODIGO`, `XEOXP_FECASI`, `XEOXP_FECRET`) VALUES
('1B1', 'ADMIN001', '2026-11-30', NULL),
('1B1', 'PERS0001', '2026-11-30', NULL),
('1B2', 'ADMIN001', '2026-11-30', NULL),
('1B2', 'PERS0001', '2026-11-30', NULL),
('1B3', 'ADMIN001', '2026-11-30', NULL),
('1B3', 'PERS0001', '2026-11-30', NULL),
('1B4', 'ADMIN001', '2026-11-30', NULL),
('1B4', 'PERS0001', '2026-11-30', NULL),
('1P1', 'ADMIN001', '2026-11-30', NULL),
('1P1', 'PERS0001', '2026-11-30', NULL),
('1P2', 'ADMIN001', '2026-11-30', NULL),
('1P2', 'PERS0001', '2026-11-30', NULL),
('1R1', 'ADMIN001', '2026-11-30', NULL),
('1R1', 'CONS0001', '2026-11-30', NULL),
('1R1', 'PERS0001', '2026-11-30', NULL),
('1R2', 'ADMIN001', '2026-11-30', NULL),
('1R2', 'CONS0001', '2026-11-30', NULL),
('1R2', 'PERS0001', '2026-11-30', NULL),
('1R3', 'ADMIN001', '2026-11-30', NULL),
('1R3', 'CONS0001', '2026-11-30', NULL),
('1R3', 'PERS0001', '2026-11-30', NULL),
('2B1', 'ADMIN001', '2026-11-30', NULL),
('2B2', 'ADMIN001', '2026-11-30', NULL),
('2B3', 'ADMIN001', '2026-11-30', NULL),
('3B1', 'ADMIN001', '2026-11-30', NULL),
('3B1', 'SEGU0001', '2026-11-30', NULL),
('3B2', 'ADMIN001', '2026-11-30', NULL),
('3B2', 'SEGU0001', '2026-11-30', NULL),
('3B3', 'ADMIN001', '2026-11-30', NULL),
('3B3', 'SEGU0001', '2026-11-30', NULL),
('3B4', 'ADMIN001', '2026-11-30', NULL),
('3B4', 'SEGU0001', '2026-11-30', NULL),
('3P1', 'ADMIN001', '2026-11-30', NULL),
('3P1', 'CONS0001', '2026-11-30', NULL),
('3P1', 'MEDI0001', '2026-11-30', NULL),
('3P1', 'PERS0001', '2026-11-30', NULL),
('3P1', 'SEGU0001', '2026-11-30', NULL),
('3P2', 'ADMIN001', '2026-11-30', NULL),
('3P2', 'SEGU0001', '2026-11-30', NULL),
('3P3', 'ADMIN001', '2026-11-30', NULL),
('3P3', 'SEGU0001', '2026-11-30', NULL),
('4B1', 'ADMIN001', '2026-11-30', NULL),
('4B1', 'MEDI0001', '2026-11-30', NULL),
('4B2', 'ADMIN001', '2026-11-30', NULL),
('4B2', 'MEDI0001', '2026-11-30', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeper_perfi`
--

CREATE TABLE `xeper_perfi` (
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Código identificador del perfil',
  `XEPER_DESCRI` varchar(100) NOT NULL COMMENT 'Descripción del perfil',
  `XEPER_OBSER` text DEFAULT NULL COMMENT 'Observaciones del perfil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes perfiles';

--
-- Volcado de datos para la tabla `xeper_perfi`
--

INSERT INTO `xeper_perfi` (`XEPER_CODIGO`, `XEPER_DESCRI`, `XEPER_OBSER`) VALUES
('ADMIN001', 'Administrador del sistema', 'Acceso total a todos los subsistemas'),
('CONS0001', 'Solo consulta', 'Lectura sin modificación'),
('MEDI0001', 'Personal médico', 'Consulta de agenda y atención'),
('PERS0001', 'Gestor de personal', 'Departamentos, cargos y personas'),
('SEGU0001', 'Administrador de seguridad', 'Gestión de usuarios y perfiles');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xesis_siste`
--

CREATE TABLE `xesis_siste` (
  `XESIS_CODIGO` char(1) NOT NULL COMMENT 'Código identificador del subsistema',
  `XESIS_DESCRI` varchar(50) NOT NULL COMMENT 'Descripción del subsistema'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar la gestión de los diferentes subsistemas';

--
-- Volcado de datos para la tabla `xesis_siste`
--

INSERT INTO `xesis_siste` (`XESIS_CODIGO`, `XESIS_DESCRI`) VALUES
('1', 'Personal'),
('2', 'Finanzas'),
('3', 'Seguridad'),
('4', 'Gestión hospitalaria');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeusu_usuar`
--

CREATE TABLE `xeusu_usuar` (
  `XEUSU_PASWD` varchar(64) NOT NULL COMMENT 'Identificador de acceso o login/hash seguro',
  `XEUSU_LOGIN` varchar(64) NOT NULL,
  `XEUSU_SALT` char(32) NOT NULL,
  `XEEST_CODIGO` char(1) NOT NULL COMMENT 'Estado del usuario (A activo, I inactivo, B bloqueado)',
  `PEPER_CODIGO` char(10) NOT NULL COMMENT 'Persona asociada al usuario',
  `XEUSU_FECCRE` datetime NOT NULL COMMENT 'Fecha y hora de creación de la cuenta',
  `XEUSU_FECMOD` datetime NOT NULL COMMENT 'Fecha y hora de última modificación',
  `XEUSU_PIEFIR` varchar(100) NOT NULL COMMENT 'Pie de firma digital o leyenda de responsabilidad'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad relacionada para gestionar los usuarios que ingresan al sistema';

--
-- Volcado de datos para la tabla `xeusu_usuar`
--

INSERT INTO `xeusu_usuar` (`XEUSU_PASWD`, `XEUSU_LOGIN`, `XEUSU_SALT`, `XEEST_CODIGO`, `PEPER_CODIGO`, `XEUSU_FECCRE`, `XEUSU_FECMOD`, `XEUSU_PIEFIR`) VALUES
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'paaguirre', 'f8ae0d341370206e2f4d594b69cf5dde', 'A', 'PER-000013', '2026-11-27 08:19:47', '2026-11-28 14:30:56', 'Aguirre Paula'),
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'sullivan', '6ed25772c7ee425ca620e646abdf944a', 'A', 'PER-000001', '2026-11-18 07:36:58', '2026-11-18 07:36:59', 'Usuario de prueba');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `xeuxp_usupe`
--

CREATE TABLE `xeuxp_usupe` (
  `XEUSU_PASWD` varchar(64) NOT NULL COMMENT 'Usuario del sistema',
  `XEPER_CODIGO` char(8) NOT NULL COMMENT 'Perfil asignado al usuario',
  `XEUXP_FECASI` date NOT NULL COMMENT 'Fecha de asignación del perfil al usuario',
  `XEUXP_FECRET` date DEFAULT NULL COMMENT 'Fecha de retiro del perfil'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Entidad utilizada para realizar el registro de los diferentes usuarios que pertenecen a un perfil';

--
-- Volcado de datos para la tabla `xeuxp_usupe`
--

INSERT INTO `xeuxp_usupe` (`XEUSU_PASWD`, `XEPER_CODIGO`, `XEUXP_FECASI`, `XEUXP_FECRET`) VALUES
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'ADMIN001', '2026-11-30', '2026-11-30'),
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'CONS0001', '2026-11-27', '2026-11-27'),
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'CONS0001', '2026-11-30', NULL),
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'MEDI0001', '2026-11-27', '2026-11-30'),
('24ef3a02b114d5243495e9354d5aa22784b213618ba9e6881b9e4ff6adec1f4f', 'MEDI0001', '2026-11-30', '2026-11-30'),
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'ADMIN001', '2026-11-27', '2026-11-30'),
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'ADMIN001', '2026-11-30', NULL),
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'CONS0001', '2026-11-27', '2026-11-27'),
('628132eae65b02df0004f3c6c557a3bee55d61f568e5ab1b453dc2b51d2580a2', 'SEGU0001', '2026-11-27', '2026-11-27');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `agenda`
--
ALTER TABLE `agenda`
  ADD PRIMARY KEY (`AGEN_CODIGO`),
  ADD KEY `FK_PROFESIONAL_AGENDA` (`PEPRO_CODIGO`),
  ADD KEY `FK_ESPECIALIDAD_AGENDA` (`PEESP_CODIGO`),
  ADD KEY `FK_CONSULTORIO_AGENDA` (`CONS_CODIGO`);

--
-- Indices de la tabla `asignacion_cama`
--
ALTER TABLE `asignacion_cama`
  ADD PRIMARY KEY (`ASCA_CODIGO`),
  ADD KEY `FK_HOSP_ASIGNACION` (`HOHOS_CODIGO`),
  ADD KEY `FK_CAMA_ASIGNACION` (`HOCAM_CODIGO`),
  ADD KEY `FK_PERSONA_ASIGNACION` (`PEPER_CODIGO`);

--
-- Indices de la tabla `cama`
--
ALTER TABLE `cama`
  ADD PRIMARY KEY (`HOCAM_CODIGO`),
  ADD KEY `FK_HABITACION_CAMA` (`HABI_CODIGO`);

--
-- Indices de la tabla `cargo_facturable`
--
ALTER TABLE `cargo_facturable`
  ADD PRIMARY KEY (`FCCAR_CODIGO`),
  ADD KEY `FK_CUENTA_CARGO` (`FCCUE_CODIGO`),
  ADD KEY `FK_TARIFA_CARGO` (`TASE_CODIGO`);

--
-- Indices de la tabla `cita`
--
ALTER TABLE `cita`
  ADD PRIMARY KEY (`PACIT_CODIGO`),
  ADD KEY `FK_PACIENTE_CITA` (`PAPAC_CODIGO`),
  ADD KEY `FK_PROFESIONAL_CITA` (`PEPRO_CODIGO`),
  ADD KEY `FK_AGENDA_CITA` (`AGEN_CODIGO`);

--
-- Indices de la tabla `clalr_alerg`
--
ALTER TABLE `clalr_alerg`
  ADD PRIMARY KEY (`CLALR_CODIGO`),
  ADD KEY `FK_PACIENTE_ALERGIA` (`PAPAC_CODIGO`);

--
-- Indices de la tabla `clate_atenc`
--
ALTER TABLE `clate_atenc`
  ADD PRIMARY KEY (`CLATE_CODIGO`),
  ADD KEY `FK_PACIENTE_ATENCION` (`PAPAC_CODIGO`),
  ADD KEY `FK_PROFESIONAL_ATENCION` (`PEPRO_CODIGO`),
  ADD KEY `FK_CITA_ATENCION` (`PACIT_CODIGO`);

--
-- Indices de la tabla `cldia_diagn`
--
ALTER TABLE `cldia_diagn`
  ADD PRIMARY KEY (`CLDIA_CODIGO`),
  ADD KEY `FK_ATENCION_DIAGNOSTICO` (`CLATE_CODIGO`);

--
-- Indices de la tabla `cldoc_docli`
--
ALTER TABLE `cldoc_docli`
  ADD PRIMARY KEY (`CLDOC_CODIGO`),
  ADD KEY `FK_ATENCION_DOCLI` (`CLATE_CODIGO`),
  ADD KEY `FK_PERSONA_DOCLI` (`PEPER_CODIGO`),
  ADD KEY `FK_DOCLI_PREDEC` (`CLDOC_PREDEC`);

--
-- Indices de la tabla `clpre_presc`
--
ALTER TABLE `clpre_presc`
  ADD PRIMARY KEY (`CLPRE_CODIGO`),
  ADD KEY `FK_ATENCION_PRESC` (`CLATE_CODIGO`),
  ADD KEY `FK_MEDICAMENTO_PRESC` (`FAMED_CODIGO`);

--
-- Indices de la tabla `consultorio`
--
ALTER TABLE `consultorio`
  ADD PRIMARY KEY (`CONS_CODIGO`);

--
-- Indices de la tabla `fadis_dispe`
--
ALTER TABLE `fadis_dispe`
  ADD PRIMARY KEY (`FADIS_CODIGO`),
  ADD KEY `FK_PRESC_DISPENSACION` (`CLPRE_CODIGO`),
  ADD KEY `FK_LOTE_DISPENSACION` (`FALOT_CODIGO`);

--
-- Indices de la tabla `falot_lote`
--
ALTER TABLE `falot_lote`
  ADD PRIMARY KEY (`FALOT_CODIGO`),
  ADD KEY `FK_MEDICAMENTO_LOTE` (`FAMED_CODIGO`);

--
-- Indices de la tabla `famed_medic`
--
ALTER TABLE `famed_medic`
  ADD PRIMARY KEY (`FAMED_CODIGO`);

--
-- Indices de la tabla `famov_movin`
--
ALTER TABLE `famov_movin`
  ADD PRIMARY KEY (`FAMOV_CODIGO`),
  ADD KEY `FK_LOTE_MOVIMIENTO` (`FALOT_CODIGO`);

--
-- Indices de la tabla `fcaju_ajus`
--
ALTER TABLE `fcaju_ajus`
  ADD PRIMARY KEY (`FCAJU_CODIGO`),
  ADD KEY `FK_CUENTA_AJUSTE` (`FCCUE_CODIGO`),
  ADD KEY `FK_PERSONA_AJUSTE` (`PEPER_CODIGO`);

--
-- Indices de la tabla `fccue_cuent`
--
ALTER TABLE `fccue_cuent`
  ADD PRIMARY KEY (`FCCUE_CODIGO`),
  ADD KEY `FK_PACIENTE_CUENTA` (`PAPAC_CODIGO`);

--
-- Indices de la tabla `fcdoc_dfac`
--
ALTER TABLE `fcdoc_dfac`
  ADD PRIMARY KEY (`FCDOC_CODIGO`),
  ADD KEY `FK_CUENTA_FACTURA` (`FCCUE_CODIGO`);

--
-- Indices de la tabla `fcpag_pago`
--
ALTER TABLE `fcpag_pago`
  ADD PRIMARY KEY (`FCPAG_CODIGO`),
  ADD KEY `FK_CUENTA_PAGO` (`FCCUE_CODIGO`);

--
-- Indices de la tabla `habitacion`
--
ALTER TABLE `habitacion`
  ADD PRIMARY KEY (`HABI_CODIGO`),
  ADD KEY `FK_UNIDAD_HABITACION` (`UNHO_CODIGO`);

--
-- Indices de la tabla `hospitalizacion`
--
ALTER TABLE `hospitalizacion`
  ADD PRIMARY KEY (`HOHOS_CODIGO`),
  ADD KEY `FK_PACIENTE_HOSPITALIZACION` (`PAPAC_CODIGO`),
  ADD KEY `FK_PROFESIONAL_HOSPITALIZACION` (`PEPRO_CODIGO`),
  ADD KEY `FK_CAMA_HOSPITALIZACION` (`HOCAM_CODIGO`),
  ADD KEY `FK_ATENCION_HOSPITALIZACION` (`CLATE_CODIGO`);

--
-- Indices de la tabla `hotra_trasl`
--
ALTER TABLE `hotra_trasl`
  ADD PRIMARY KEY (`HOTRA_CODIGO`),
  ADD KEY `FK_HOSP_TRASLADO` (`HOHOS_CODIGO`),
  ADD KEY `FK_CAMA_ORIGEN_TRASLADO` (`HOCAM_ORIGEN`),
  ADD KEY `FK_CAMA_DESTINO_TRASLADO` (`HOCAM_DESTINO`);

--
-- Indices de la tabla `imord_ordim`
--
ALTER TABLE `imord_ordim`
  ADD PRIMARY KEY (`IMORD_CODIGO`),
  ADD KEY `FK_ATENCION_ORDEN_IMAGEN` (`CLATE_CODIGO`),
  ADD KEY `FK_PROFESIONAL_ORDEN_IMAGEN` (`PEPRO_CODIGO`),
  ADD KEY `FK_PROFESIONAL_INFORME_IMAGEN` (`IMINF_CODINF`);

--
-- Indices de la tabla `laord_orden`
--
ALTER TABLE `laord_orden`
  ADD PRIMARY KEY (`LAORD_CODIGO`),
  ADD KEY `FK_ATENCION_ORDENLAB` (`CLATE_CODIGO`);

--
-- Indices de la tabla `lares_resla`
--
ALTER TABLE `lares_resla`
  ADD PRIMARY KEY (`LADET_CODIGO`),
  ADD KEY `FK_ORDEN_DETALLE_LAB` (`LAORD_CODIGO`);

--
-- Indices de la tabla `papac_pacie`
--
ALTER TABLE `papac_pacie`
  ADD PRIMARY KEY (`PAPAC_CODIGO`);

--
-- Indices de la tabla `pecar_cargo`
--
ALTER TABLE `pecar_cargo`
  ADD PRIMARY KEY (`PEDEP_CODIGO`,`PECAR_CODIGO`);

--
-- Indices de la tabla `pedep_depar`
--
ALTER TABLE `pedep_depar`
  ADD PRIMARY KEY (`PEDEP_CODIGO`);

--
-- Indices de la tabla `peesc_civil`
--
ALTER TABLE `peesc_civil`
  ADD PRIMARY KEY (`PEESC_CODIGO`);

--
-- Indices de la tabla `peesp_espec`
--
ALTER TABLE `peesp_espec`
  ADD PRIMARY KEY (`PEESP_CODIGO`);

--
-- Indices de la tabla `pegen_genero`
--
ALTER TABLE `pegen_genero`
  ADD PRIMARY KEY (`PEGEN_CODIGO`);

--
-- Indices de la tabla `peper_perso`
--
ALTER TABLE `peper_perso`
  ADD PRIMARY KEY (`PEPER_CODIGO`),
  ADD KEY `FK_PR_PEGEN_PEPER` (`PEGEN_CODIGO`),
  ADD KEY `FK_PR_PEESC_PEPER` (`PEESC_CODIGO`);

--
-- Indices de la tabla `pepro_profe`
--
ALTER TABLE `pepro_profe`
  ADD PRIMARY KEY (`PEPRO_CODIGO`),
  ADD KEY `FK_PERSONA_PROFESIONAL` (`PEPER_CODIGO`),
  ADD KEY `FK_ESPECIALIDAD_PROFESIONAL` (`PEESP_CODIGO`);

--
-- Indices de la tabla `qupro_prqui`
--
ALTER TABLE `qupro_prqui`
  ADD PRIMARY KEY (`QUPRO_CODIGO`),
  ADD KEY `FK_ATENCION_QUIROFANO` (`CLATE_CODIGO`),
  ADD KEY `FK_CIRUJANO_QUIROFANO` (`PEPRO_CODIGO`);

--
-- Indices de la tabla `seaud_even`
--
ALTER TABLE `seaud_even`
  ADD PRIMARY KEY (`SEAUD_CODIGO`),
  ADD KEY `FK_PERSONA_EVENTO_AUDITORIA` (`PEPER_CODIGO`);

--
-- Indices de la tabla `tarifa_servicio`
--
ALTER TABLE `tarifa_servicio`
  ADD PRIMARY KEY (`TASE_CODIGO`);

--
-- Indices de la tabla `unidad_hospitalaria`
--
ALTER TABLE `unidad_hospitalaria`
  ADD PRIMARY KEY (`UNHO_CODIGO`);

--
-- Indices de la tabla `xeest_estad`
--
ALTER TABLE `xeest_estad`
  ADD PRIMARY KEY (`XEEST_CODIGO`);

--
-- Indices de la tabla `xeopc_opcio`
--
ALTER TABLE `xeopc_opcio`
  ADD PRIMARY KEY (`XEOPC_CODIGO`),
  ADD KEY `FK_XR_XESIS_XEOPC` (`XESIS_CODIGO`);

--
-- Indices de la tabla `xeoxp_opcpe`
--
ALTER TABLE `xeoxp_opcpe`
  ADD PRIMARY KEY (`XEOPC_CODIGO`,`XEPER_CODIGO`,`XEOXP_FECASI`),
  ADD KEY `FK_XR_XEPER_XEOXP` (`XEPER_CODIGO`);

--
-- Indices de la tabla `xeper_perfi`
--
ALTER TABLE `xeper_perfi`
  ADD PRIMARY KEY (`XEPER_CODIGO`);

--
-- Indices de la tabla `xesis_siste`
--
ALTER TABLE `xesis_siste`
  ADD PRIMARY KEY (`XESIS_CODIGO`);

--
-- Indices de la tabla `xeusu_usuar`
--
ALTER TABLE `xeusu_usuar`
  ADD PRIMARY KEY (`XEUSU_PASWD`),
  ADD UNIQUE KEY `XEUSU_LOGIN` (`XEUSU_LOGIN`),
  ADD KEY `FK_XR_XEEST_XEUSU` (`XEEST_CODIGO`),
  ADD KEY `FK_XR_PEPER_XEUSU` (`PEPER_CODIGO`);

--
-- Indices de la tabla `xeuxp_usupe`
--
ALTER TABLE `xeuxp_usupe`
  ADD PRIMARY KEY (`XEUSU_PASWD`,`XEPER_CODIGO`,`XEUXP_FECASI`),
  ADD KEY `FK_XR_XEPER_XEUXP` (`XEPER_CODIGO`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `agenda`
--
ALTER TABLE `agenda`
  MODIFY `AGEN_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la agenda médica';

--
-- AUTO_INCREMENT de la tabla `asignacion_cama`
--
ALTER TABLE `asignacion_cama`
  MODIFY `ASCA_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la asignación de cama';

--
-- AUTO_INCREMENT de la tabla `cama`
--
ALTER TABLE `cama`
  MODIFY `HOCAM_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la cama';

--
-- AUTO_INCREMENT de la tabla `cargo_facturable`
--
ALTER TABLE `cargo_facturable`
  MODIFY `FCCAR_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del cargo facturable';

--
-- AUTO_INCREMENT de la tabla `cita`
--
ALTER TABLE `cita`
  MODIFY `PACIT_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la cita médica';

--
-- AUTO_INCREMENT de la tabla `clalr_alerg`
--
ALTER TABLE `clalr_alerg`
  MODIFY `CLALR_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la alerta de alergia';

--
-- AUTO_INCREMENT de la tabla `clate_atenc`
--
ALTER TABLE `clate_atenc`
  MODIFY `CLATE_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador único de la atención clínica';

--
-- AUTO_INCREMENT de la tabla `cldia_diagn`
--
ALTER TABLE `cldia_diagn`
  MODIFY `CLDIA_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del diagnóstico';

--
-- AUTO_INCREMENT de la tabla `cldoc_docli`
--
ALTER TABLE `cldoc_docli`
  MODIFY `CLDOC_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del documento clínico adjunto';

--
-- AUTO_INCREMENT de la tabla `clpre_presc`
--
ALTER TABLE `clpre_presc`
  MODIFY `CLPRE_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la prescripción';

--
-- AUTO_INCREMENT de la tabla `consultorio`
--
ALTER TABLE `consultorio`
  MODIFY `CONS_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del consultorio';

--
-- AUTO_INCREMENT de la tabla `fadis_dispe`
--
ALTER TABLE `fadis_dispe`
  MODIFY `FADIS_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la dispensación';

--
-- AUTO_INCREMENT de la tabla `falot_lote`
--
ALTER TABLE `falot_lote`
  MODIFY `FALOT_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del lote';

--
-- AUTO_INCREMENT de la tabla `famed_medic`
--
ALTER TABLE `famed_medic`
  MODIFY `FAMED_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del medicamento';

--
-- AUTO_INCREMENT de la tabla `famov_movin`
--
ALTER TABLE `famov_movin`
  MODIFY `FAMOV_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del movimiento de inventario';

--
-- AUTO_INCREMENT de la tabla `fcaju_ajus`
--
ALTER TABLE `fcaju_ajus`
  MODIFY `FCAJU_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del ajuste financiero';

--
-- AUTO_INCREMENT de la tabla `fccue_cuent`
--
ALTER TABLE `fccue_cuent`
  MODIFY `FCCUE_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la cuenta hospitalaria';

--
-- AUTO_INCREMENT de la tabla `fcdoc_dfac`
--
ALTER TABLE `fcdoc_dfac`
  MODIFY `FCDOC_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del documento tributario';

--
-- AUTO_INCREMENT de la tabla `fcpag_pago`
--
ALTER TABLE `fcpag_pago`
  MODIFY `FCPAG_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del pago';

--
-- AUTO_INCREMENT de la tabla `habitacion`
--
ALTER TABLE `habitacion`
  MODIFY `HABI_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la habitación';

--
-- AUTO_INCREMENT de la tabla `hospitalizacion`
--
ALTER TABLE `hospitalizacion`
  MODIFY `HOHOS_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del episodio de hospitalización';

--
-- AUTO_INCREMENT de la tabla `hotra_trasl`
--
ALTER TABLE `hotra_trasl`
  MODIFY `HOTRA_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del traslado de cama';

--
-- AUTO_INCREMENT de la tabla `imord_ordim`
--
ALTER TABLE `imord_ordim`
  MODIFY `IMORD_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la orden de imagen';

--
-- AUTO_INCREMENT de la tabla `laord_orden`
--
ALTER TABLE `laord_orden`
  MODIFY `LAORD_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la orden de laboratorio';

--
-- AUTO_INCREMENT de la tabla `lares_resla`
--
ALTER TABLE `lares_resla`
  MODIFY `LADET_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del resultado de la prueba';

--
-- AUTO_INCREMENT de la tabla `papac_pacie`
--
ALTER TABLE `papac_pacie`
  MODIFY `PAPAC_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del paciente';

--
-- AUTO_INCREMENT de la tabla `peesp_espec`
--
ALTER TABLE `peesp_espec`
  MODIFY `PEESP_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la especialidad';

--
-- AUTO_INCREMENT de la tabla `pepro_profe`
--
ALTER TABLE `pepro_profe`
  MODIFY `PEPRO_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del profesional de salud';

--
-- AUTO_INCREMENT de la tabla `qupro_prqui`
--
ALTER TABLE `qupro_prqui`
  MODIFY `QUPRO_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador del procedimiento quirúrgico';

--
-- AUTO_INCREMENT de la tabla `seaud_even`
--
ALTER TABLE `seaud_even`
  MODIFY `SEAUD_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador único del evento de auditoría';

--
-- AUTO_INCREMENT de la tabla `tarifa_servicio`
--
ALTER TABLE `tarifa_servicio`
  MODIFY `TASE_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la tarifa';

--
-- AUTO_INCREMENT de la tabla `unidad_hospitalaria`
--
ALTER TABLE `unidad_hospitalaria`
  MODIFY `UNHO_CODIGO` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Identificador de la unidad hospitalaria';

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `agenda`
--
ALTER TABLE `agenda`
  ADD CONSTRAINT `FK_CONSULTORIO_AGENDA` FOREIGN KEY (`CONS_CODIGO`) REFERENCES `consultorio` (`CONS_CODIGO`),
  ADD CONSTRAINT `FK_ESPECIALIDAD_AGENDA` FOREIGN KEY (`PEESP_CODIGO`) REFERENCES `peesp_espec` (`PEESP_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_AGENDA` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `asignacion_cama`
--
ALTER TABLE `asignacion_cama`
  ADD CONSTRAINT `FK_CAMA_ASIGNACION` FOREIGN KEY (`HOCAM_CODIGO`) REFERENCES `cama` (`HOCAM_CODIGO`),
  ADD CONSTRAINT `FK_HOSP_ASIGNACION` FOREIGN KEY (`HOHOS_CODIGO`) REFERENCES `hospitalizacion` (`HOHOS_CODIGO`),
  ADD CONSTRAINT `FK_PERSONA_ASIGNACION` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`);

--
-- Filtros para la tabla `cama`
--
ALTER TABLE `cama`
  ADD CONSTRAINT `FK_HABITACION_CAMA` FOREIGN KEY (`HABI_CODIGO`) REFERENCES `habitacion` (`HABI_CODIGO`);

--
-- Filtros para la tabla `cargo_facturable`
--
ALTER TABLE `cargo_facturable`
  ADD CONSTRAINT `FK_CUENTA_CARGO` FOREIGN KEY (`FCCUE_CODIGO`) REFERENCES `fccue_cuent` (`FCCUE_CODIGO`),
  ADD CONSTRAINT `FK_TARIFA_CARGO` FOREIGN KEY (`TASE_CODIGO`) REFERENCES `tarifa_servicio` (`TASE_CODIGO`);

--
-- Filtros para la tabla `cita`
--
ALTER TABLE `cita`
  ADD CONSTRAINT `FK_AGENDA_CITA` FOREIGN KEY (`AGEN_CODIGO`) REFERENCES `agenda` (`AGEN_CODIGO`),
  ADD CONSTRAINT `FK_PACIENTE_CITA` FOREIGN KEY (`PAPAC_CODIGO`) REFERENCES `papac_pacie` (`PAPAC_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_CITA` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `clalr_alerg`
--
ALTER TABLE `clalr_alerg`
  ADD CONSTRAINT `FK_PACIENTE_ALERGIA` FOREIGN KEY (`PAPAC_CODIGO`) REFERENCES `papac_pacie` (`PAPAC_CODIGO`);

--
-- Filtros para la tabla `clate_atenc`
--
ALTER TABLE `clate_atenc`
  ADD CONSTRAINT `FK_CITA_ATENCION` FOREIGN KEY (`PACIT_CODIGO`) REFERENCES `cita` (`PACIT_CODIGO`),
  ADD CONSTRAINT `FK_PACIENTE_ATENCION` FOREIGN KEY (`PAPAC_CODIGO`) REFERENCES `papac_pacie` (`PAPAC_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_ATENCION` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `cldia_diagn`
--
ALTER TABLE `cldia_diagn`
  ADD CONSTRAINT `FK_ATENCION_DIAGNOSTICO` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`);

--
-- Filtros para la tabla `cldoc_docli`
--
ALTER TABLE `cldoc_docli`
  ADD CONSTRAINT `FK_ATENCION_DOCLI` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`),
  ADD CONSTRAINT `FK_DOCLI_PREDEC` FOREIGN KEY (`CLDOC_PREDEC`) REFERENCES `cldoc_docli` (`CLDOC_CODIGO`),
  ADD CONSTRAINT `FK_PERSONA_DOCLI` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`);

--
-- Filtros para la tabla `clpre_presc`
--
ALTER TABLE `clpre_presc`
  ADD CONSTRAINT `FK_ATENCION_PRESC` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`),
  ADD CONSTRAINT `FK_MEDICAMENTO_PRESC` FOREIGN KEY (`FAMED_CODIGO`) REFERENCES `famed_medic` (`FAMED_CODIGO`);

--
-- Filtros para la tabla `fadis_dispe`
--
ALTER TABLE `fadis_dispe`
  ADD CONSTRAINT `FK_LOTE_DISPENSACION` FOREIGN KEY (`FALOT_CODIGO`) REFERENCES `falot_lote` (`FALOT_CODIGO`),
  ADD CONSTRAINT `FK_PRESC_DISPENSACION` FOREIGN KEY (`CLPRE_CODIGO`) REFERENCES `clpre_presc` (`CLPRE_CODIGO`);

--
-- Filtros para la tabla `falot_lote`
--
ALTER TABLE `falot_lote`
  ADD CONSTRAINT `FK_MEDICAMENTO_LOTE` FOREIGN KEY (`FAMED_CODIGO`) REFERENCES `famed_medic` (`FAMED_CODIGO`);

--
-- Filtros para la tabla `famov_movin`
--
ALTER TABLE `famov_movin`
  ADD CONSTRAINT `FK_LOTE_MOVIMIENTO` FOREIGN KEY (`FALOT_CODIGO`) REFERENCES `falot_lote` (`FALOT_CODIGO`);

--
-- Filtros para la tabla `fcaju_ajus`
--
ALTER TABLE `fcaju_ajus`
  ADD CONSTRAINT `FK_CUENTA_AJUSTE` FOREIGN KEY (`FCCUE_CODIGO`) REFERENCES `fccue_cuent` (`FCCUE_CODIGO`),
  ADD CONSTRAINT `FK_PERSONA_AJUSTE` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`);

--
-- Filtros para la tabla `fccue_cuent`
--
ALTER TABLE `fccue_cuent`
  ADD CONSTRAINT `FK_PACIENTE_CUENTA` FOREIGN KEY (`PAPAC_CODIGO`) REFERENCES `papac_pacie` (`PAPAC_CODIGO`);

--
-- Filtros para la tabla `fcdoc_dfac`
--
ALTER TABLE `fcdoc_dfac`
  ADD CONSTRAINT `FK_CUENTA_FACTURA` FOREIGN KEY (`FCCUE_CODIGO`) REFERENCES `fccue_cuent` (`FCCUE_CODIGO`);

--
-- Filtros para la tabla `fcpag_pago`
--
ALTER TABLE `fcpag_pago`
  ADD CONSTRAINT `FK_CUENTA_PAGO` FOREIGN KEY (`FCCUE_CODIGO`) REFERENCES `fccue_cuent` (`FCCUE_CODIGO`);

--
-- Filtros para la tabla `habitacion`
--
ALTER TABLE `habitacion`
  ADD CONSTRAINT `FK_UNIDAD_HABITACION` FOREIGN KEY (`UNHO_CODIGO`) REFERENCES `unidad_hospitalaria` (`UNHO_CODIGO`);

--
-- Filtros para la tabla `hospitalizacion`
--
ALTER TABLE `hospitalizacion`
  ADD CONSTRAINT `FK_ATENCION_HOSPITALIZACION` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`),
  ADD CONSTRAINT `FK_CAMA_HOSPITALIZACION` FOREIGN KEY (`HOCAM_CODIGO`) REFERENCES `cama` (`HOCAM_CODIGO`),
  ADD CONSTRAINT `FK_PACIENTE_HOSPITALIZACION` FOREIGN KEY (`PAPAC_CODIGO`) REFERENCES `papac_pacie` (`PAPAC_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_HOSPITALIZACION` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `hotra_trasl`
--
ALTER TABLE `hotra_trasl`
  ADD CONSTRAINT `FK_CAMA_DESTINO_TRASLADO` FOREIGN KEY (`HOCAM_DESTINO`) REFERENCES `cama` (`HOCAM_CODIGO`),
  ADD CONSTRAINT `FK_CAMA_ORIGEN_TRASLADO` FOREIGN KEY (`HOCAM_ORIGEN`) REFERENCES `cama` (`HOCAM_CODIGO`),
  ADD CONSTRAINT `FK_HOSP_TRASLADO` FOREIGN KEY (`HOHOS_CODIGO`) REFERENCES `hospitalizacion` (`HOHOS_CODIGO`);

--
-- Filtros para la tabla `imord_ordim`
--
ALTER TABLE `imord_ordim`
  ADD CONSTRAINT `FK_ATENCION_ORDEN_IMAGEN` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_INFORME_IMAGEN` FOREIGN KEY (`IMINF_CODINF`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`),
  ADD CONSTRAINT `FK_PROFESIONAL_ORDEN_IMAGEN` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `laord_orden`
--
ALTER TABLE `laord_orden`
  ADD CONSTRAINT `FK_ATENCION_ORDENLAB` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`);

--
-- Filtros para la tabla `lares_resla`
--
ALTER TABLE `lares_resla`
  ADD CONSTRAINT `FK_ORDEN_DETALLE_LAB` FOREIGN KEY (`LAORD_CODIGO`) REFERENCES `laord_orden` (`LAORD_CODIGO`);

--
-- Filtros para la tabla `pecar_cargo`
--
ALTER TABLE `pecar_cargo`
  ADD CONSTRAINT `FK_PR_PEDEP_PECAR` FOREIGN KEY (`PEDEP_CODIGO`) REFERENCES `pedep_depar` (`PEDEP_CODIGO`);

--
-- Filtros para la tabla `peper_perso`
--
ALTER TABLE `peper_perso`
  ADD CONSTRAINT `FK_PR_PEESC_PEPER` FOREIGN KEY (`PEESC_CODIGO`) REFERENCES `peesc_civil` (`PEESC_CODIGO`),
  ADD CONSTRAINT `FK_PR_PEGEN_PEPER` FOREIGN KEY (`PEGEN_CODIGO`) REFERENCES `pegen_genero` (`PEGEN_CODIGO`);

--
-- Filtros para la tabla `pepro_profe`
--
ALTER TABLE `pepro_profe`
  ADD CONSTRAINT `FK_ESPECIALIDAD_PROFESIONAL` FOREIGN KEY (`PEESP_CODIGO`) REFERENCES `peesp_espec` (`PEESP_CODIGO`),
  ADD CONSTRAINT `FK_PERSONA_PROFESIONAL` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`);

--
-- Filtros para la tabla `qupro_prqui`
--
ALTER TABLE `qupro_prqui`
  ADD CONSTRAINT `FK_ATENCION_QUIROFANO` FOREIGN KEY (`CLATE_CODIGO`) REFERENCES `clate_atenc` (`CLATE_CODIGO`),
  ADD CONSTRAINT `FK_CIRUJANO_QUIROFANO` FOREIGN KEY (`PEPRO_CODIGO`) REFERENCES `pepro_profe` (`PEPRO_CODIGO`);

--
-- Filtros para la tabla `seaud_even`
--
ALTER TABLE `seaud_even`
  ADD CONSTRAINT `FK_PERSONA_EVENTO_AUDITORIA` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`);

--
-- Filtros para la tabla `xeopc_opcio`
--
ALTER TABLE `xeopc_opcio`
  ADD CONSTRAINT `FK_XR_XESIS_XEOPC` FOREIGN KEY (`XESIS_CODIGO`) REFERENCES `xesis_siste` (`XESIS_CODIGO`);

--
-- Filtros para la tabla `xeoxp_opcpe`
--
ALTER TABLE `xeoxp_opcpe`
  ADD CONSTRAINT `FK_XR_XEOPC_XEOXP` FOREIGN KEY (`XEOPC_CODIGO`) REFERENCES `xeopc_opcio` (`XEOPC_CODIGO`),
  ADD CONSTRAINT `FK_XR_XEPER_XEOXP` FOREIGN KEY (`XEPER_CODIGO`) REFERENCES `xeper_perfi` (`XEPER_CODIGO`);

--
-- Filtros para la tabla `xeusu_usuar`
--
ALTER TABLE `xeusu_usuar`
  ADD CONSTRAINT `FK_XR_PEPER_XEUSU` FOREIGN KEY (`PEPER_CODIGO`) REFERENCES `peper_perso` (`PEPER_CODIGO`),
  ADD CONSTRAINT `FK_XR_XEEST_XEUSU` FOREIGN KEY (`XEEST_CODIGO`) REFERENCES `xeest_estad` (`XEEST_CODIGO`);

--
-- Filtros para la tabla `xeuxp_usupe`
--
ALTER TABLE `xeuxp_usupe`
  ADD CONSTRAINT `FK_XR_XEPER_XEUXP` FOREIGN KEY (`XEPER_CODIGO`) REFERENCES `xeper_perfi` (`XEPER_CODIGO`),
  ADD CONSTRAINT `FK_XR_XEUSU_XEUXP` FOREIGN KEY (`XEUSU_PASWD`) REFERENCES `xeusu_usuar` (`XEUSU_PASWD`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
