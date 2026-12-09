package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

// Subsistema de seguridad: asignación de opciones a perfiles (XEOXP_OPCPE).
// Una asignación está vigente mientras XEOXP_FECRET sea NULL; retirar = poner la fecha.
public final class CatalogoOpciones {
    private static final String BASE = "SELECT o.XEOPC_CODIGO, s.XESIS_DESCRI, o.XEOPC_DESCRI FROM xeopc_opcio o "
            + "JOIN xesis_siste s ON s.XESIS_CODIGO = o.XESIS_CODIGO WHERE ";
    private static final String ORDEN = " ORDER BY o.XESIS_CODIGO, SUBSTRING(o.XEOPC_CODIGO, 2, 1), o.XEOPC_CODIGO";
    private static final String VIGENTE = "EXISTS (SELECT 1 FROM xeoxp_opcpe x WHERE x.XEOPC_CODIGO = o.XEOPC_CODIGO "
            + "AND x.XEPER_CODIGO = ? AND x.XEOXP_FECRET IS NULL)";

    public List<OpcionAsignable> disponibles(String perfil) {
        return consultar(BASE + "NOT " + VIGENTE + ORDEN, perfil);
    }

    public List<OpcionAsignable> asignadas(String perfil) {
        return consultar(BASE + VIGENTE + ORDEN, perfil);
    }

    private List<OpcionAsignable> consultar(String sql, String perfil) {
        List<OpcionAsignable> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, perfil);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    lista.add(new OpcionAsignable(rs.getString(1), rs.getString(2), rs.getString(3)));
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar opciones", e);
        }
        return lista;
    }

    public int asignar(String perfil, List<String> codigos) {
        // Si ya hubo una asignación hoy (misma clave), se reactiva en vez de fallar.
        String sql = "INSERT INTO xeoxp_opcpe (XEOPC_CODIGO, XEPER_CODIGO, XEOXP_FECASI, XEOXP_FECRET) "
                + "SELECT o.XEOPC_CODIGO, ?, CURDATE(), NULL FROM xeopc_opcio o WHERE o.XEOPC_CODIGO = ? "
                + "AND NOT " + VIGENTE + " ON DUPLICATE KEY UPDATE XEOXP_FECRET = NULL";
        return ejecutar(sql, perfil, codigos, true);
    }

    public int retirar(String perfil, List<String> codigos) {
        String sql = "UPDATE xeoxp_opcpe SET XEOXP_FECRET = CURDATE() "
                + "WHERE XEPER_CODIGO = ? AND XEOPC_CODIGO = ? AND XEOXP_FECRET IS NULL";
        return ejecutar(sql, perfil, codigos, false);
    }

    public int asignarTodas(String perfil) {
        List<String> codigos = disponibles(perfil).stream().map(OpcionAsignable::getCodigo).toList();
        return codigos.isEmpty() ? 0 : asignar(perfil, codigos);
    }

    public int retirarTodas(String perfil) {
        List<String> codigos = asignadas(perfil).stream().map(OpcionAsignable::getCodigo).toList();
        return codigos.isEmpty() ? 0 : retirar(perfil, codigos);
    }

    private int ejecutar(String sql, String perfil, List<String> codigos, boolean tresParametros) {
        int total = 0;
        try (Connection c = ConexionBD.abrir()) {
            c.setAutoCommit(false);
            try (PreparedStatement ps = c.prepareStatement(sql)) {
                for (String codigo : codigos) {
                    ps.setString(1, perfil);
                    ps.setString(2, codigo);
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