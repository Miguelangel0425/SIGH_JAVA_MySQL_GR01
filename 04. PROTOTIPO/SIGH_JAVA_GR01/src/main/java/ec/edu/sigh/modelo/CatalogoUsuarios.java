package ec.edu.sigh.modelo;

import java.security.GeneralSecurityException;
import java.text.Normalizer;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HexFormat;
import java.util.List;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

// Subsistema de seguridad: usuarios (XEUSU_USUAR). Misma derivación que AutenticacionBD.
// Convención sin columnas nuevas: clave temporal = XEUSU_FECMOD igual a XEUSU_FECCRE.
public final class CatalogoUsuarios {
    private static final SecureRandom ALEATORIO = new SecureRandom();

    public List<Opcion> personasSinUsuario() {
        String sql = "SELECT p.PEPER_CODIGO, CONCAT(p.PEPER_APELLI, ' ', p.PEPER_NOMBRE) FROM peper_perso p "
                + "WHERE NOT EXISTS (SELECT 1 FROM xeusu_usuar u WHERE u.PEPER_CODIGO = p.PEPER_CODIGO) "
                + "ORDER BY p.PEPER_APELLI, p.PEPER_NOMBRE";
        List<Opcion> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new Opcion(rs.getString(1), rs.getString(2)));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar personas", e);
        }
        return lista;
    }

    // UsuarioAsignable(login, persona, estado): aquí "estado" es la letra A/I/B.
    public List<UsuarioAsignable> listar() {
        String sql = "SELECT u.XEUSU_LOGIN, CONCAT(p.PEPER_APELLI, ' ', p.PEPER_NOMBRE), u.XEEST_CODIGO "
                + "FROM xeusu_usuar u JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO "
                + "ORDER BY u.XEUSU_LOGIN";
        List<UsuarioAsignable> lista = new ArrayList<>();
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                lista.add(new UsuarioAsignable(rs.getString(1), rs.getString(2), rs.getString(3)));
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al listar usuarios", e);
        }
        return lista;
    }

    public static final String PERFIL_ADMIN = "ADMIN001";
    private static final String ALFABETO = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";

    // Administrador = usuario activo con el perfil ADMIN001 vigente.
    public boolean esAdministrador(String login) {
        String sql = "SELECT 1 FROM xeusu_usuar u JOIN xeuxp_usupe a ON a.XEUSU_PASWD = u.XEUSU_PASWD "
                + "WHERE u.XEUSU_LOGIN = ? AND u.XEEST_CODIGO = 'A' AND a.XEPER_CODIGO = ? AND a.XEUXP_FECRET IS NULL";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, login);
            ps.setString(2, PERFIL_ADMIN);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar permisos", e);
        }
    }

    // Nombre para mostrar (primer nombre y primer apellido) de la persona del usuario, o null.
    public String nombrePersona(String login) {
        String sql = "SELECT p.PEPER_NOMBRE, p.PEPER_APELLI FROM xeusu_usuar u "
                + "JOIN peper_perso p ON p.PEPER_CODIGO = u.PEPER_CODIGO WHERE u.XEUSU_LOGIN = ?";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, login);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? (primero(rs.getString(1)) + " " + primero(rs.getString(2))).strip() : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar la persona", e);
        }
    }

    // {nombres, apellidos} de la persona, o null si no existe.
    public String[] datosPersona(String codigo) {
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement("SELECT PEPER_NOMBRE, PEPER_APELLI FROM peper_perso WHERE PEPER_CODIGO = ?")) {
            ps.setString(1, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? new String[] {rs.getString(1), rs.getString(2)} : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar la persona", e);
        }
    }

    // Usuario sugerido: inicial del nombre + primer apellido, sin tildes ni espacios (jperez, jperez2, ...).
    public String generarLogin(String nombres, String apellidos) {
        String base = limpiar(primero(nombres)).isEmpty() ? "" : limpiar(primero(nombres)).substring(0, 1);
        base += limpiar(primero(apellidos));
        if (base.length() < 3) {
            base = "usuario";
        }
        base = base.substring(0, Math.min(base.length(), 30));
        String candidato = base;
        for (int i = 2; estado(candidato) != null; i++) {
            candidato = base + i;
        }
        return candidato;
    }

    // Contraseña temporal aleatoria de 12 caracteres con mayúscula, minúscula y número.
    public static String generarClave() {
        while (true) {
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < 12; i++) {
                sb.append(ALFABETO.charAt(ALEATORIO.nextInt(ALFABETO.length())));
            }
            String s = sb.toString();
            if (s.chars().anyMatch(Character::isUpperCase) && s.chars().anyMatch(Character::isLowerCase)
                    && s.chars().anyMatch(Character::isDigit)) {
                return s;
            }
        }
    }

    private static String primero(String texto) {
        String t = texto == null ? "" : texto.strip();
        int i = t.indexOf(' ');
        return i < 0 ? t : t.substring(0, i);
    }

    private static String limpiar(String texto) {
        return Normalizer.normalize(texto, Normalizer.Form.NFD).replaceAll("\\p{M}", "")
                .toLowerCase(java.util.Locale.ROOT).replaceAll("[^a-z0-9]", "");
    }

    // Letra de estado (A/I/B) o null si el usuario no existe.
    public String estado(String login) {
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement("SELECT XEEST_CODIGO FROM xeusu_usuar WHERE XEUSU_LOGIN = ?")) {
            ps.setString(1, login);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar el usuario", e);
        }
    }

    public boolean debeCambiarClave(String login) {
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement(
                     "SELECT XEUSU_FECMOD <= XEUSU_FECCRE FROM xeusu_usuar WHERE XEUSU_LOGIN = ?")) {
            ps.setString(1, login);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) == 1;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al consultar el usuario", e);
        }
    }

    public boolean cambiarEstado(String login, char estado) {
        if (estado != 'A' && estado != 'I' && estado != 'B') {
            return false;
        }
        try (Connection c = ConexionBD.abrir();
             PreparedStatement ps = c.prepareStatement("UPDATE xeusu_usuar SET XEEST_CODIGO = ? WHERE XEUSU_LOGIN = ?")) {
            ps.setString(1, String.valueOf(estado));
            ps.setString(2, login);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al cambiar el estado", e);
        }
    }

    // true = creado; false = login repetido o persona ya con usuario.
    // La clave inicial es temporal: FECMOD = FECCRE obliga a cambiarla en el primer ingreso.
    public boolean crear(String login, String clave, String persona, String pieFirma) {
        byte[] sal = new byte[16];
        ALEATORIO.nextBytes(sal);
        String hash = HexFormat.of().formatHex(derivar(clave, sal));
        String sql = "INSERT INTO xeusu_usuar (XEUSU_PASWD, XEUSU_LOGIN, XEUSU_SALT, XEEST_CODIGO, PEPER_CODIGO, "
                + "XEUSU_FECCRE, XEUSU_FECMOD, XEUSU_PIEFIR) "
                + "SELECT ?, ?, ?, 'A', p.PEPER_CODIGO, NOW(), NOW(), ? FROM peper_perso p "
                + "WHERE p.PEPER_CODIGO = ? AND NOT EXISTS (SELECT 1 FROM xeusu_usuar u WHERE u.PEPER_CODIGO = p.PEPER_CODIGO)";
        try (Connection c = ConexionBD.abrir(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, hash);
            ps.setString(2, login);
            ps.setString(3, HexFormat.of().formatHex(sal));
            ps.setString(4, pieFirma);
            ps.setString(5, persona);
            return ps.executeUpdate() == 1;
        } catch (SQLIntegrityConstraintViolationException e) {
            return false;
        } catch (SQLException e) {
            throw new IllegalStateException("Error al crear el usuario", e);
        }
    }

    // La clave es la llave primaria (XEUSU_PASWD) y la referencia XEUXP_USUPE sin ON UPDATE CASCADE:
    // se actualizan ambas tablas en una transacción con las llaves foráneas suspendidas en esta conexión.
    // temporal = true (restablecer por el administrador): el usuario deberá cambiarla al ingresar.
    public boolean cambiarClave(String login, String clave, boolean temporal) {
        byte[] sal = new byte[16];
        ALEATORIO.nextBytes(sal);
        String hash = HexFormat.of().formatHex(derivar(clave, sal));
        String salHex = HexFormat.of().formatHex(sal);
        try (Connection c = ConexionBD.abrir()) {
            c.setAutoCommit(false);
            try (Statement st = c.createStatement()) {
                st.execute("SET FOREIGN_KEY_CHECKS = 0");
                String viejo;
                try (PreparedStatement ps = c.prepareStatement(
                        "SELECT XEUSU_PASWD FROM xeusu_usuar WHERE XEUSU_LOGIN = ? FOR UPDATE")) {
                    ps.setString(1, login);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            c.rollback();
                            return false;
                        }
                        viejo = rs.getString(1);
                    }
                }
                try (PreparedStatement ps = c.prepareStatement(
                        "UPDATE xeuxp_usupe SET XEUSU_PASWD = ? WHERE XEUSU_PASWD = ?")) {
                    ps.setString(1, hash);
                    ps.setString(2, viejo);
                    ps.executeUpdate();
                }
                String fecmod = temporal ? "XEUSU_FECCRE"
                        : "GREATEST(NOW(), DATE_ADD(XEUSU_FECCRE, INTERVAL 1 SECOND))";
                try (PreparedStatement ps = c.prepareStatement(
                        "UPDATE xeusu_usuar SET XEUSU_PASWD = ?, XEUSU_SALT = ?, XEUSU_FECMOD = " + fecmod
                                + " WHERE XEUSU_LOGIN = ?")) {
                    ps.setString(1, hash);
                    ps.setString(2, salHex);
                    ps.setString(3, login);
                    ps.executeUpdate();
                }
                st.execute("SET FOREIGN_KEY_CHECKS = 1");
                c.commit();
                return true;
            } catch (SQLException e) {
                c.rollback();
                throw e;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Error al cambiar la contraseña", e);
        }
    }

    private static byte[] derivar(String clave, byte[] sal) {
        PBEKeySpec spec = new PBEKeySpec(clave.toCharArray(), sal, 210_000, 256);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException("No se pudo proteger la clave.", ex);
        } finally {
            spec.clearPassword();
        }
    }
}