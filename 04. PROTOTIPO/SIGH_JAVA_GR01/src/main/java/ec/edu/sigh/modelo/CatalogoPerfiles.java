package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

// Subsistema de seguridad: mantenimiento de perfiles (XEPER_PERFI).
public final class CatalogoPerfiles {
    public static final String CODIGO_VALIDO = "[A-Z0-9]{1,8}";

    public static String normalizarCodigo(String codigo) {
        return codigo == null ? "" : codigo.strip().toUpperCase(java.util.Locale.ROOT);
    }

    public List<PerfilDetalle> listar() {
        String sql = "SELECT p.XEPER_CODIGO, p.XEPER_DESCRI, p.XEPER_OBSER, "
                + "(SELECT COUNT(*) FROM xeuxp_usupe a WHERE a.XEPER_CODIGO = p.XEPER_CODIGO AND a.XEUXP_FECRET IS NULL), "
                + "(SELECT COUNT(*) FROM xeoxp_opcpe x WHERE x.XEPER_CODIGO = p.XEPER_CODIGO AND x.XEOXP_FECRET IS NULL) "
                + "FROM xeper_perfi p ORDER BY p.XEPER_CODIGO";
        List<PerfilDetalle> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new PerfilDetalle(rs.getString(1), rs.getString(2), rs.getString(3), rs.getInt(4), rs.getInt(5)));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar perfiles", e);
        }
        return lista;
    }

    public PerfilDetalle buscar(String codigo) {
        return listar().stream().filter(p -> p.getCodigo().equals(codigo)).findFirst().orElse(null);
    }

    // false = el código ya existe.
    public boolean crear(String codigo, String descripcion, String observacion) {
        String sql = "INSERT INTO xeper_perfi (XEPER_CODIGO, XEPER_DESCRI, XEPER_OBSER) "
                + "SELECT ?, ?, ? FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM xeper_perfi WHERE XEPER_CODIGO = ?)";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, codigo);
            ps.setString(2, descripcion);
            ps.setString(3, observacion);
            ps.setString(4, codigo);
            return ps.executeUpdate() == 1;
        } catch (SQLIntegrityConstraintViolationException e) {
            return false;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear el perfil", e);
        }
    }

    public boolean editar(String codigo, String descripcion, String observacion) {
        String sql = "UPDATE xeper_perfi SET XEPER_DESCRI = ?, XEPER_OBSER = ? WHERE XEPER_CODIGO = ?";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, descripcion);
            ps.setString(2, observacion);
            ps.setString(3, codigo);
            // En MariaDB, "0 filas" también ocurre si no hubo cambios: se confirma que exista.
            ps.executeUpdate();
            return buscar(codigo) != null;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al editar el perfil", e);
        }
    }

    // "ok", "inexistente" o "enuso" (tiene usuarios u opciones asignados, vigentes o históricos).
    public String eliminar(String codigo) {
        if (buscar(codigo) == null) {
            return "inexistente";
        }
        String uso = "SELECT (SELECT COUNT(*) FROM xeuxp_usupe WHERE XEPER_CODIGO = ?) "
                + "+ (SELECT COUNT(*) FROM xeoxp_opcpe WHERE XEPER_CODIGO = ?)";
        try (Connection c = ConexionBD.abrir()) {
            try (PreparedStatement ps = c.prepareStatement(uso)) {
                ps.setString(1, codigo);
                ps.setString(2, codigo);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        return "enuso";
                    }
                }
            }
            try (PreparedStatement ps = c.prepareStatement("DELETE FROM xeper_perfi WHERE XEPER_CODIGO = ?")) {
                ps.setString(1, codigo);
                return ps.executeUpdate() > 0 ? "ok" : "inexistente";
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            return "enuso";
        } catch (SQLException e) {
            throw new IllegalStateException("Error al eliminar el perfil", e);
        }
    }
}