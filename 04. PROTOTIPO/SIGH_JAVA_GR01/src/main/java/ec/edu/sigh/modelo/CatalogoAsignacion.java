package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

// Subsistema de seguridad: asignación de usuarios a perfiles (XEUXP_USUPE).
// Una asignación está vigente mientras XEUXP_FECRET sea NULL; retirar = poner la fecha, no borrar.
public final class CatalogoAsignacion {
    private static final String NOMBRE = "CONCAT(p.PEPER_APELLI, ' ', p.PEPER_NOMBRE)";

    public List<Perfil> perfiles() {
        List<Perfil> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement(
                     "SELECT XEPER_CODIGO, XEPER_DESCRI FROM xeper_perfi ORDER BY XEPER_CODIGO");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Perfil(rs.getString(1), rs.getString(2)));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar perfiles", e);
        }
        return lista;
    }

    public Perfil buscarPerfil(String codigo) {
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement(
                     "SELECT XEPER_CODIGO, XEPER_DESCRI FROM xeper_perfi WHERE XEPER_CODIGO = ?")) {
            ps.setString(1, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? new Perfil(rs.getString(1), rs.getString(2)) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al buscar el perfil", e);
        }
    }

    // Usuarios activos que todavía no tienen vigente este perfil.
    public List<UsuarioAsignable> disponibles(String perfil) {
        String sql = "SELECT u.XEUSU_LOGIN, " + NOMBRE + ", u.XEEST_CODIGO FROM xeusu_usuar u "
                + "JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO "
                + "WHERE u.XEEST_CODIGO = 'A' AND NOT EXISTS (SELECT 1 FROM xeuxp_usupe a "
                + "WHERE a.XEUSU_PASWD = u.XEUSU_PASWD AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL) "
                + "ORDER BY u.XEUSU_LOGIN";
        return consultar(sql, perfil);
    }

    public List<UsuarioAsignable> asignados(String perfil) {
        String sql = "SELECT u.XEUSU_LOGIN, " + NOMBRE + ", u.XEEST_CODIGO FROM xeusu_usuar u "
                + "JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO "
                + "JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL ORDER BY u.XEUSU_LOGIN";
        return consultar(sql, perfil);
    }

    private List<UsuarioAsignable> consultar(String sql, String perfil) {
        List<UsuarioAsignable> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, perfil);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(new UsuarioAsignable(rs.getString(1), rs.getString(2), rs.getString(3)));
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar usuarios", e);
        }
        return lista;
    }

    // Asigna el perfil a los logins indicados; devuelve cuántos se asignaron.
    public int asignar(String perfil, List<String> logins) {
        // Si ya hubo una asignación hoy (misma clave), se reactiva en vez de fallar.
        String sql = "INSERT INTO xeuxp_usupe (XEUSU_PASWD, XEPER_CODIGO, XEUXP_FECASI, XEUXP_FECRET) "
                + "SELECT u.XEUSU_PASWD, ?, CURDATE(), NULL FROM xeusu_usuar u "
                + "WHERE u.XEUSU_LOGIN = ? AND u.XEEST_CODIGO = 'A' AND NOT EXISTS ("
                + "SELECT 1 FROM xeuxp_usupe a WHERE a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL) "
                + "ON DUPLICATE KEY UPDATE XEUXP_FECRET = NULL";
        return ejecutar(sql, perfil, logins, true);
    }

    public int retirar(String perfil, List<String> logins) {
        String sql = "UPDATE xeuxp_usupe a JOIN xeusu_usuar u ON u.XEUSU_PASWD = a.XEUSU_PASWD "
                + "SET a.XEUXP_FECRET = CURDATE() "
                + "WHERE a.XEPER_CODIGO = ? AND u.XEUSU_LOGIN = ? AND a.XEUXP_FECRET IS NULL";
        return ejecutar(sql, perfil, logins, false);
    }

    // Asigna el perfil a todos los usuarios activos que aún no lo tienen.
    public int asignarTodos(String perfil) {
        List<String> logins = disponibles(perfil).stream().map(UsuarioAsignable::login).toList();
        return logins.isEmpty() ? 0 : asignar(perfil, logins);
    }

    // Retira el perfil a todos los usuarios que lo tienen vigente.
    public int retirarTodos(String perfil) {
        List<String> logins = asignados(perfil).stream().map(UsuarioAsignable::login).toList();
        return logins.isEmpty() ? 0 : retirar(perfil, logins);
    }

    private int ejecutar(String sql, String perfil, List<String> logins, boolean tresParametros) {
        int total = 0;
        try (Connection c = ConexionBD.abrir()) {
            c.setAutoCommit(false);
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                for (String login : logins) {
                    ps.setString(1, perfil);
                    ps.setString(2, login);
                    if (tresParametros) {
                        ps.setString(3, perfil);
                    }
                    if (ps.executeUpdate() > 0) {
                        total++;
                    }
                }
                c.commit();
            } catch (SQLException e) {
                c.rollback();
                throw e;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al guardar la asignación", e);
        }
        return total;
    }
}