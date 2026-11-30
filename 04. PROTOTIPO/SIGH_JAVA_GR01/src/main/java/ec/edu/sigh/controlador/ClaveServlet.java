package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.AutenticacionBD;
import ec.edu.sigh.modelo.CatalogoUsuarios;
import ec.edu.sigh.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

// Cambio de contraseña del usuario en sesión. Es obligatorio cuando la clave es temporal.
// No está en FiltroAcceso porque el filtro envía aquí a quien debe cambiarla.
@WebServlet("/clave")
public final class ClaveServlet extends HttpServlet {
    static final String PENDIENTE = "cambiarClave";
    private final AutenticacionBD autenticacion = new AutenticacionBD();
    private final CatalogoUsuarios usuarios = new CatalogoUsuarios();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        if (SesionAcceso.usuario(sesion) == null) {
            redirigir(solicitud, respuesta, "/");
            return;
        }
        mostrar(solicitud, respuesta, sesion, 200, "");
    }

    @Override
    protected void doPost(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        Usuario usuario = SesionAcceso.usuario(sesion);
        solicitud.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (usuario == null || solicitud.getContentLengthLong() > 4096
                || !SesionAcceso.token(sesion).equals(solicitud.getParameter("token"))) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST, "Formulario inválido o vencido.");
            return;
        }
        String actual = valor(solicitud, "actual");
        String nueva = valor(solicitud, "nueva");
        String repetir = valor(solicitud, "repetir");
        String error = null;
        if (autenticacion.autenticar(usuario.nombre(), actual).isEmpty()) {
            error = "La contraseña actual no es correcta.";
        } else if (nueva.length() < 8 || nueva.length() > 64) {
            error = "La nueva contraseña debe tener entre 8 y 64 caracteres.";
        } else if (!nueva.equals(repetir)) {
            error = "Las contraseñas no coinciden.";
        } else if (nueva.equals(actual)) {
            error = "La nueva contraseña debe ser distinta de la actual.";
        }
        if (error != null) {
            mostrar(solicitud, respuesta, sesion, 400, error);
            return;
        }
        usuarios.cambiarClave(usuario.nombre(), nueva, false);
        sesion.removeAttribute(PENDIENTE);
        redirigir(solicitud, respuesta, "/inicio");
    }

    private static String valor(HttpServletRequest s, String n) {
        String v = s.getParameter(n);
        return v == null ? "" : v;
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         int estado, String error) throws ServletException, IOException {
        solicitud.setAttribute("obligatorio", sesion.getAttribute(PENDIENTE) != null);
        solicitud.setAttribute("error", error);
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmclave.jsp").forward(solicitud, respuesta);
    }

    private static void redirigir(HttpServletRequest solicitud, HttpServletResponse respuesta, String ruta) {
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + ruta);
    }
}