package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoAsignacion;
import ec.edu.sigh.modelo.Perfil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.List;
import java.util.regex.Pattern;

// Subsistema de seguridad: asignar usuarios a un perfil.
@WebServlet("/asignacion")
public final class AsignacionServlet extends HttpServlet {
    private static final String RUTA = "/asignacion";
    private static final Pattern LOGIN = Pattern.compile("[\\p{L}\\p{N}._@-]{1,64}");
    private static final java.util.Set<String> ACCIONES =
            java.util.Set.of("asignar", "retirar", "asignar_todos", "retirar_todos");
    private final CatalogoAsignacion catalogo = new CatalogoAsignacion();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        mostrar(solicitud, respuesta, solicitud.getSession(), solicitud.getParameter("perfil"), 200, "");
    }

    @Override
    protected void doPost(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        solicitud.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (solicitud.getContentLengthLong() > 16384 || sesion == null
                || !SesionAcceso.token(sesion).equals(solicitud.getParameter("token"))) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST, "Formulario inválido o vencido.");
            return;
        }
        String codigo = solicitud.getParameter("perfil");
        String accion = solicitud.getParameter("accion");
        Perfil perfil = codigo == null ? null : catalogo.buscarPerfil(codigo);
        if (perfil == null || accion == null || !ACCIONES.contains(accion)) {
            mostrar(solicitud, respuesta, sesion, null, 400, "Selecciona un perfil válido.");
            return;
        }
        if (accion.endsWith("_todos")) {
            int n = "asignar_todos".equals(accion) ? catalogo.asignarTodos(codigo) : catalogo.retirarTodos(codigo);
            redirigir(solicitud, respuesta, codigo, accion, n);
            return;
        }
        String[] marcados = solicitud.getParameterValues("usuarios");
        List<String> logins = marcados == null ? List.of()
                : Arrays.stream(marcados).filter(l -> LOGIN.matcher(l).matches()).distinct().toList();
        if (logins.isEmpty()) {
            mostrar(solicitud, respuesta, sesion, codigo, 400, "Selecciona al menos un usuario.");
            return;
        }
        int n = "asignar".equals(accion) ? catalogo.asignar(codigo, logins) : catalogo.retirar(codigo, logins);
        redirigir(solicitud, respuesta, codigo, accion, n);
    }

    private static void redirigir(HttpServletRequest solicitud, HttpServletResponse respuesta,
                                  String codigo, String accion, int n) {
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + RUTA + "?perfil="
                + java.net.URLEncoder.encode(codigo, StandardCharsets.UTF_8) + "&ok=" + accion + "&n=" + n);
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         String codigo, int estado, String error) throws ServletException, IOException {
        Perfil perfil = codigo == null || codigo.isBlank() ? null : catalogo.buscarPerfil(codigo);
        solicitud.setAttribute("perfiles", catalogo.perfiles());
        solicitud.setAttribute("perfil", perfil);
        if (perfil != null) {
            solicitud.setAttribute("disponibles", catalogo.disponibles(perfil.codigo()));
            solicitud.setAttribute("asignados", catalogo.asignados(perfil.codigo()));
        }
        String ok = solicitud.getParameter("ok");
        String n = solicitud.getParameter("n");
        if (error.isEmpty() && ok != null && ACCIONES.contains(ok) && n != null && n.matches("\\d{1,4}")) {
            solicitud.setAttribute("mensaje", n + (ok.startsWith("asignar") ? " usuario(s) asignado(s)." : " usuario(s) retirado(s)."));
        }
        solicitud.setAttribute("error", error);
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmusuper.jsp").forward(solicitud, respuesta);
    }
}