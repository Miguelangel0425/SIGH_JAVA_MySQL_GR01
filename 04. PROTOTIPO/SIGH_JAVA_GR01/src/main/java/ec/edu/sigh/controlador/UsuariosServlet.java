package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoUsuarios;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.regex.Pattern;

// Subsistema de seguridad: registro de usuarios, restablecer contraseña y cambio de estado.
@WebServlet("/usuarios")
public final class UsuariosServlet extends HttpServlet {
    private static final String RUTA = "/usuarios";
    private static final Pattern LOGIN = Pattern.compile("[\\p{L}\\p{N}._@-]{3,64}");
    private static final String CREDENCIALES = "credencialesNuevas";
    private final CatalogoUsuarios catalogo = new CatalogoUsuarios();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        String objetivo = "";
        if ("restablecer".equals(solicitud.getParameter("modo"))) {
            String l = texto(solicitud, "login");
            if (LOGIN.matcher(l).matches() && catalogo.estado(l) != null) {
                objetivo = l;
            }
        }
        mostrar(solicitud, respuesta, solicitud.getSession(), 200, "", "", "", "", objetivo);
    }

    @Override
    protected void doPost(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        solicitud.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (solicitud.getContentLengthLong() > 4096 || sesion == null
                || !SesionAcceso.token(sesion).equals(solicitud.getParameter("token"))) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST, "Formulario inválido o vencido.");
            return;
        }
        String accion = texto(solicitud, "accion");
        String yo = SesionAcceso.usuario(sesion).nombre();
        String ok;
        switch (accion) {
            case "estado" -> {
                String login = texto(solicitud, "login");
                String estado = texto(solicitud, "estado");
                if (!LOGIN.matcher(login).matches() || estado.length() != 1 || "AIB".indexOf(estado) < 0) {
                    respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }
                if (login.equalsIgnoreCase(yo)) {
                    mostrar(solicitud, respuesta, sesion, 400, "No puedes cambiar el estado de tu propio usuario.", "", "", "", "");
                    return;
                }
                if (!catalogo.cambiarEstado(login, estado.charAt(0))) {
                    mostrar(solicitud, respuesta, sesion, 404, "El usuario no existe.", "", "", "", "");
                    return;
                }
                ok = "estado";
            }
            case "restablecer" -> {
                String login = texto(solicitud, "login");
                boolean auto = "1".equals(solicitud.getParameter("auto")) && catalogo.esAdministrador(yo);
                String clave = auto ? CatalogoUsuarios.generarClave() : solicitud.getParameter("clave");
                String error = auto ? null : validarClave(clave, solicitud.getParameter("repetir"));
                if (!LOGIN.matcher(login).matches() || catalogo.estado(login) == null) {
                    respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }
                if (error != null) {
                    mostrar(solicitud, respuesta, sesion, 400, error, "", "", "", login);
                    return;
                }
                catalogo.cambiarClave(login, clave, true);
                if (auto) {
                    sesion.setAttribute(CREDENCIALES, new String[] {login, clave});
                }
                ok = "restablecida";
            }
            case "crear" -> {
                String persona = texto(solicitud, "persona");
                boolean auto = "1".equals(solicitud.getParameter("auto")) && catalogo.esAdministrador(yo);
                String login = texto(solicitud, "login");
                String pie = texto(solicitud, "piefir");
                String clave = solicitud.getParameter("clave");
                String error = null;
                if (auto) {
                    String[] datos = persona.isEmpty() ? null : catalogo.datosPersona(persona);
                    if (datos == null) {
                        error = "Selecciona la persona.";
                    } else {
                        login = catalogo.generarLogin(datos[0], datos[1]);
                        clave = CatalogoUsuarios.generarClave();
                        pie = (datos[0] + " " + datos[1]).strip();
                        pie = pie.substring(0, Math.min(pie.length(), 100));
                        if (!catalogo.crear(login, clave, persona, pie)) {
                            error = "No se pudo crear: la persona ya tiene usuario o el usuario ya existe.";
                        } else {
                            sesion.setAttribute(CREDENCIALES, new String[] {login, clave});
                        }
                    }
                } else if (persona.isEmpty()) {
                    error = "Selecciona la persona.";
                } else if (!LOGIN.matcher(login).matches()) {
                    error = "El usuario debe tener de 3 a 64 caracteres (letras, números, . _ @ -).";
                } else if ((error = validarClave(clave, solicitud.getParameter("repetir"))) != null) {
                    // mensaje ya asignado
                } else if (pie.isEmpty() || pie.length() > 100) {
                    error = "El pie de firma es obligatorio (máximo 100 caracteres).";
                } else if (!catalogo.crear(login, clave, persona, pie)) {
                    error = "No se pudo crear: el usuario ya existe o la persona ya tiene usuario.";
                }
                if (error != null) {
                    mostrar(solicitud, respuesta, sesion, 400, error, persona, login, pie, "");
                    return;
                }
                ok = "creado";
            }
            default -> {
                respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
        }
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + RUTA + "?ok=" + ok);
    }

    private static String validarClave(String clave, String repetir) {
        if (clave == null || clave.length() < 8 || clave.length() > 64) {
            return "La contraseña debe tener entre 8 y 64 caracteres.";
        }
        return clave.equals(repetir) ? null : "Las contraseñas no coinciden.";
    }

    private static String texto(HttpServletRequest s, String n) {
        String v = s.getParameter(n);
        return v == null ? "" : v.strip();
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         int estado, String error, String persona, String login, String pie, String objetivo)
            throws ServletException, IOException {
        solicitud.setAttribute("personas", catalogo.personasSinUsuario());
        solicitud.setAttribute("usuarios", catalogo.listar());
        solicitud.setAttribute("persona", persona);
        solicitud.setAttribute("login", login);
        solicitud.setAttribute("piefir", pie);
        solicitud.setAttribute("objetivo", objetivo);
        solicitud.setAttribute("yo", SesionAcceso.usuario(sesion).nombre());
        solicitud.setAttribute("error", error);
        String ok = solicitud.getParameter("ok");
        if (error.isEmpty() && ok != null) {
            switch (ok) {
                case "creado" -> solicitud.setAttribute("mensaje",
                        "Usuario creado con contraseña temporal: deberá cambiarla al ingresar. Ya puedes asignarle un perfil.");
                case "restablecida" -> solicitud.setAttribute("mensaje",
                        "Contraseña restablecida: es temporal y deberá cambiarla al ingresar.");
                case "estado" -> solicitud.setAttribute("mensaje", "Estado actualizado.");
                default -> { }
            }
        }
        // Credenciales generadas: se muestran una sola vez y se descartan.
        Object credenciales = sesion.getAttribute(CREDENCIALES);
        if (credenciales != null) {
            sesion.removeAttribute(CREDENCIALES);
            solicitud.setAttribute("credenciales", credenciales);
        }
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmusuarios.jsp").forward(solicitud, respuesta);
    }
}