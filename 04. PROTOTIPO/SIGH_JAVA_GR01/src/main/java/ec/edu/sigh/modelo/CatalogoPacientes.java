package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

// Gestión hospitalaria: registro de pacientes y su número de historia clínica (PAPAC_PACIE).
public final class CatalogoPacientes {
    public static final int DOCUMENTO_REPETIDO = -1;
    private static final Object CERROJO = new Object();
    private static final String SELECT = "SELECT PAPAC_CODIGO, PAPAC_NUMHC, PAPAC_TIPDOC, PAPAC_NUMDOC, PAPAC_NOMBRE, "
            + "PAPAC_APELLI, DATE_FORMAT(PAPAC_FECNAC, '%Y-%m-%d'), PAPAC_SEXO, PAPAC_DIRECC, PAPAC_TELEF, PAPAC_EMAIL, "
            + "PAPAC_CONEME, PAPAC_TELEME, PAPAC_PROVIS, PAPAC_ESTADO, DATE_FORMAT(PAPAC_FECREG, '%Y-%m-%d %H:%i') "
            + "FROM papac_pacie";

    private static Paciente leer(ResultSet rs) throws SQLException {
        return new Paciente(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5),
                rs.getString(6), rs.getString(7), rs.getString(8), rs.getString(9), rs.getString(10),
                rs.getString(11), rs.getString(12), rs.getString(13), rs.getInt(14) == 1, rs.getString(15),
                rs.getString(16));
    }

    // Busca por apellidos, nombres, historia clínica o documento. Máximo 200 filas.
    public List<Paciente> listar(String texto) {
        boolean filtrar = texto != null && !texto.isBlank();
        String sql = SELECT + (filtrar ? " WHERE CONCAT_WS(' ', PAPAC_APELLI, PAPAC_NOMBRE, PAPAC_NUMHC, PAPAC_NUMDOC) LIKE ?" : "")
                + " ORDER BY PAPAC_APELLI, PAPAC_NOMBRE LIMIT 200";
        List<Paciente> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            if (filtrar) {
                ps.setString(1, "%" + texto.strip().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(leer(rs));
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar pacientes", e);
        }
        return lista;
    }

    public Paciente buscar(int codigo) {
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(SELECT + " WHERE PAPAC_CODIGO = ?")) {
            ps.setInt(1, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? leer(rs) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar el paciente", e);
        }
    }

    private boolean documentoRepetido(Connection c, Paciente p, int excepto) throws SQLException {
        if (p.getNumDoc() == null) {
            return false;
        }
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT 1 FROM papac_pacie WHERE PAPAC_TIPDOC = ? AND PAPAC_NUMDOC = ? AND PAPAC_CODIGO <> ?")) {
            ps.setString(1, p.getTipoDoc());
            ps.setString(2, p.getNumDoc());
            ps.setInt(3, excepto);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // Devuelve el código generado, o DOCUMENTO_REPETIDO. El número de historia (HC000001...) se asigna aquí.
    public int crear(Paciente p) {
        synchronized (CERROJO) {
            try (Connection c = ConexionBD.abrir()) {
                if (documentoRepetido(c, p, 0)) {
                    return DOCUMENTO_REPETIDO;
                }
                int siguiente = 1;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT COALESCE(MAX(CAST(SUBSTRING(PAPAC_NUMHC, 3) AS UNSIGNED)), 0) + 1 FROM papac_pacie "
                                + "WHERE PAPAC_NUMHC REGEXP '^HC[0-9]+$'");
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        siguiente = rs.getInt(1);
                    }
                }
                String sql = "INSERT INTO papac_pacie (PAPAC_NUMHC, PAPAC_TIPDOC, PAPAC_NUMDOC, PAPAC_NOMBRE, PAPAC_APELLI, "
                        + "PAPAC_FECNAC, PAPAC_SEXO, PAPAC_DIRECC, PAPAC_TELEF, PAPAC_EMAIL, PAPAC_CONEME, PAPAC_TELEME, "
                        + "PAPAC_PROVIS, PAPAC_ESTADO, PAPAC_FECREG) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
                try (PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, String.format("HC%06d", siguiente));
                    parametros(ps, p, 2);
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        return rs.next() ? rs.getInt(1) : 0;
                    }
                }
            } catch (SQLException e) {
                throw new IllegalStateException("Error al crear el paciente", e);
            }
        }
    }

    // Parámetros 2..14 comunes de INSERT: tipo, número, nombres, apellidos, nacimiento, sexo, dirección,
    // teléfono, correo, contacto, teléfono de contacto, provisional, estado.
    private static void parametros(PreparedStatement ps, Paciente p, int desde) throws SQLException {
        int i = desde;
        ps.setString(i++, p.getTipoDoc());
        ps.setString(i++, p.getNumDoc());
        ps.setString(i++, p.getNombre());
        ps.setString(i++, p.getApellido());
        ps.setString(i++, p.getFecNac());
        ps.setString(i++, p.getSexo());
        ps.setString(i++, p.getDireccion());
        ps.setString(i++, p.getTelefono());
        ps.setString(i++, p.getEmail());
        ps.setString(i++, p.getContacto());
        ps.setString(i++, p.getTelContacto());
        ps.setInt(i++, p.isProvisional() ? 1 : 0);
        ps.setString(i, p.getEstado());
    }

    // "ok", "documento" (repetido) o "inexistente". No cambia la historia clínica ni la fecha de registro.
    public String editar(int codigo, Paciente p) {
        synchronized (CERROJO) {
            try (Connection c = ConexionBD.abrir()) {
                if (documentoRepetido(c, p, codigo)) {
                    return "documento";
                }
                String sql = "UPDATE papac_pacie SET PAPAC_TIPDOC = ?, PAPAC_NUMDOC = ?, PAPAC_NOMBRE = ?, PAPAC_APELLI = ?, "
                        + "PAPAC_FECNAC = ?, PAPAC_SEXO = ?, PAPAC_DIRECC = ?, PAPAC_TELEF = ?, PAPAC_EMAIL = ?, "
                        + "PAPAC_CONEME = ?, PAPAC_TELEME = ?, PAPAC_PROVIS = ?, PAPAC_ESTADO = ? WHERE PAPAC_CODIGO = ?";
                try (PreparedStatement ps = c.prepareStatement(sql)) {
                    parametros(ps, p, 1);
                    ps.setInt(14, codigo);
                    ps.executeUpdate();
                }
            } catch (SQLException e) {
                throw new IllegalStateException("Error al editar el paciente", e);
            }
        }
        return buscar(codigo) != null ? "ok" : "inexistente";
    }

    // "ok", "inexistente" o "enuso" (tiene citas, atenciones, hospitalizaciones...: se inactiva).
    public String eliminar(int codigo) {
        if (buscar(codigo) == null) {
            return "inexistente";
        }
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement("DELETE FROM papac_pacie WHERE PAPAC_CODIGO = ?")) {
            ps.setInt(1, codigo);
            return ps.executeUpdate() > 0 ? "ok" : "inexistente";
        } catch (SQLIntegrityConstraintViolationException e) {
            return "enuso";
        } catch (SQLException e) {
            throw new IllegalStateException("Error al eliminar el paciente", e);
        }
    }
}