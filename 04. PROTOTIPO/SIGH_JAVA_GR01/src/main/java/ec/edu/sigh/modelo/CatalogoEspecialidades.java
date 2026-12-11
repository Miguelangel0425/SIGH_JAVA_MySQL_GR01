package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

public final class CatalogoEspecialidades {

    public List<Especialidad> listar() {
        String sql = "SELECT e.PEESP_CODIGO, e.PEESP_NOMBRE, e.PEESP_ESTADO, "
                + "(SELECT COUNT(*) FROM pepro_profe p WHERE p.PEESP_CODIGO = e.PEESP_CODIGO) "
                + "FROM peesp_espec e ORDER BY e.PEESP_NOMBRE";
        List<Especialidad> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Especialidad(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getInt(4)));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar especialidades", e);
        }
        return lista;
    }

    public Especialidad buscar(int codigo) {
        return listar().stream().filter(e -> e.getCodigo() == codigo).findFirst().orElse(null);
    }

    private boolean nombreRepetido(Connection c, String nombre, int excepto) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement("SELECT 1 FROM peesp_espec WHERE PEESP_NOMBRE = ? AND PEESP_CODIGO <> ?")) {
            ps.setString(1, nombre);
            ps.setInt(2, excepto);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean crear(String nombre, String estado) {
        try (Connection c = ConexionBD.abrir()) {
            if (nombreRepetido(c, nombre, 0)) {
                return false;
            }
            try (PreparedStatement ps = c.prepareStatement("INSERT INTO peesp_espec (PEESP_NOMBRE, PEESP_ESTADO) VALUES (?,?)")) {
                ps.setString(1, nombre);
                ps.setString(2, estado);
                return ps.executeUpdate() == 1;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear la especialidad.", e);
        }
    }

    public String editar(int codigo, String nombre, String estado) {
        try (Connection c = ConexionBD.abrir()) {
            if (nombreRepetido(c, nombre, codigo)) {
                return "repetida";
            }
            try (PreparedStatement ps = c.prepareStatement("UPDATE peesp_espec SET PEESP_NOMBRE = ?, PEESP_ESTADO = ? WHERE PEESP_CODIGO = ?")) {
                ps.setString(1, nombre);
                ps.setString(2, estado);
                ps.setInt(3, codigo);
                ps.executeUpdate();
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear la especialidad", e);
        }
        return buscar(codigo) != null ? "ok" : "inexistente";
    }

    public String eliminar(int codigo) {
        if (buscar(codigo) == null) {
            return "inexistente";
        }

        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement("DELETE FROM peesp_espec WHERE PEESP_CODIGO = ?")) {
            ps.setInt(1, codigo);
            return ps.executeUpdate() > 0 ? "OK" : "inexistente";
        } catch (SQLIntegrityConstraintViolationException e) {
            return "en uso";
        } catch (SQLException e) {
            throw new IllegalStateException("Error al eliminar la especialidad", e);
        }
    }
}
