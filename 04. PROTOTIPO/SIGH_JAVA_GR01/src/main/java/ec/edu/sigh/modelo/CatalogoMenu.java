package ec.edu.sigh.modelo;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

// Menú dinámico del subsistema de seguridad: xesis_siste → xeopc_opcio → xeoxp_opcpe → xeuxp_usupe.
// Convención del código de opción (char 3), sin columnas nuevas:
//   [1] subsistema (1 Personal, 2 Finanzas, 3 Seguridad, 4 Gestión hospitalaria)
//   [2] grupo (B tablas básicas, P procesos, R reportes)   [3] número
public final class CatalogoMenu {
    // Opción → pantalla. Las opciones sin pantalla abren la plantilla "Seguimos en construcción".
    private static final Map<String, String> RUTAS = Map.ofEntries(
            Map.entry("1B1", "/departamentos"),
            Map.entry("1B2", "/cargos"),
            Map.entry("1B3", "/persona"),
            Map.entry("1R1", "/reporte?r=departamentos"),
            Map.entry("1R2", "/reporte?r=cargos"),
            Map.entry("1R3", "/reporte?r=personas"),
            Map.entry("3B2", "/usuarios"),
            Map.entry("4B2", "/especialidades"),
            Map.entry("4B3", "/pacientes"),
            Map.entry("3B3", "/perfiles"),
            Map.entry("3P1", "/clave"),
            Map.entry("3P2", "/asignacion"),
            Map.entry("3P3", "/opciones"));

    private static final Map<Character, String> GRUPOS = Map.of(
            'B', "Administración de tablas básicas",
            'P', "Procesos",
            'R', "Reportes");

    // Opción exigida por cada ruta protegida; null = basta con haber iniciado sesión.
    // "parametro" es r en /reporte y op en /construccion.
    public static String opcionRequerida(String ruta, String parametro) {
        return switch (ruta) {
            case "/departamentos" -> "1B1";
            case "/cargos" -> "1B2";
            case "/persona", "/foto" -> "1B3";
            case "/usuarios" -> "3B2";
            case "/perfiles" -> "3B3";
            case "/especialidades" -> "4B2";
            case "/pacientes" -> "4B3";
            case "/asignacion" -> "3P2";
            case "/opciones" -> "3P3";
            case "/construccion" -> parametro != null && parametro.matches("[0-9][BPR][0-9]") ? parametro : null;
            case "/reporte" -> parametro == null ? null : switch (parametro) {
                case "departamentos" -> "1R1";
                case "cargos" -> "1R2";
                case "personas" -> "1R3";
                case "ficha" -> "1B3";
                default -> null;
            };
            default -> null;
        };
    }

    private static final String PERMITIDO = """
            EXISTS (SELECT 1 FROM xeoxp_opcpe x
                    JOIN xeuxp_usupe a ON a.XEPER_CODIGO = x.XEPER_CODIGO
                    JOIN xeusu_usuar u ON u.XEUSU_PASWD = a.XEUSU_PASWD
                    WHERE x.XEOPC_CODIGO = %s AND u.XEUSU_LOGIN = ? AND u.XEEST_CODIGO = 'A'
                      AND a.XEUXP_FECRET IS NULL AND x.XEOXP_FECRET IS NULL)
            """;

    // {subsistema, descripción} de una opción, o null si no existe.
    public String[] describir(String codigo) {
        String sql = "SELECT s.XESIS_DESCRI, o.XEOPC_DESCRI FROM xeopc_opcio o "
                + "JOIN xesis_siste s ON s.XESIS_CODIGO = o.XESIS_CODIGO WHERE o.XEOPC_CODIGO = ?";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? new String[] {rs.getString(1), rs.getString(2)} : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar la opción", e);
        }
    }

    public boolean tienePermiso(String login, String opcion) {
        String sql = "SELECT " + PERMITIDO.formatted("?");
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, opcion);
            ps.setString(2, login);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) == 1;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar permisos", e);
        }
    }

    // Todos los subsistemas, con solo las opciones permitidas. El administrador ve todas las opciones.
    public List<MenuSubsistema> construir(String login, boolean administrador) {
        String sql = "SELECT s.XESIS_CODIGO, s.XESIS_DESCRI, o.XEOPC_CODIGO, o.XEOPC_DESCRI, "
                + (administrador ? "1" : PERMITIDO.formatted("o.XEOPC_CODIGO"))
                + " FROM xesis_siste s LEFT JOIN xeopc_opcio o ON o.XESIS_CODIGO = s.XESIS_CODIGO "
                + "ORDER BY s.XESIS_CODIGO, SUBSTRING(o.XEOPC_CODIGO, 2, 1), o.XEOPC_CODIGO";
        Map<String, String> nombres = new LinkedHashMap<>();
        Map<String, Map<Character, List<MenuItem>>> porSubsistema = new LinkedHashMap<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            if (!administrador) {
                ps.setString(1, login);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String sis = rs.getString(1);
                    nombres.putIfAbsent(sis, rs.getString(2));
                    Map<Character, List<MenuItem>> grupos =
                            porSubsistema.computeIfAbsent(sis, k -> new LinkedHashMap<>());
                    String codigo = rs.getString(3);
                    if (codigo != null && rs.getInt(5) == 1) {
                        grupos.computeIfAbsent(codigo.charAt(1), k -> new ArrayList<>())
                                .add(new MenuItem(rs.getString(4),
                                        RUTAS.getOrDefault(codigo, "/construccion?op=" + codigo)));
                    }
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al construir el menú", e);
        }
        List<MenuSubsistema> menu = new ArrayList<>();
        porSubsistema.forEach((sis, grupos) -> {
            List<MenuGrupo> lista = new ArrayList<>();
            for (char g : new char[] {'B', 'P', 'R'}) {
                if (grupos.containsKey(g)) {
                    lista.add(new MenuGrupo(GRUPOS.get(g), grupos.get(g)));
                }
            }
            menu.add(new MenuSubsistema(sis, nombres.get(sis), lista));
        });
        return menu;
    }
}