package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoEspecialidades;
import ec.edu.sigh.modelo.Especialidad;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

// Gestión hospitalaria, tablas básicas: especialidades médicas.
@WebServlet("/especialidades")
public final class EspecialidadesServlet extends HttpServlet {
    private static final String RUTA = "/especialidades";
    private final CatalogoEspecialidades catalogo = new CatalogoEspecialidades();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession();
        String modo = solicitud.getParameter("modo");
        Especialidad actual = null;
        if ("editar".equals(modo) || "eliminar".equals(modo)) {
            actual = catalogo.buscar(entero(solicitud.getParameter("codigo")));
            if (actual == null) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "A", 404, "La especialidad no existe.");
                return;
            }
        }
        mostrar(solicitud, respuesta, sesion, actual == null ? "crear" : modo, actual,
                actual == null ? "" : actual.getNombre(), actual == null ? "A" : actual.getEstado(), 200, "");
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
        String modo = solicitud.getParameter("modo");
        if (!"crear".equals(modo) && !"editar".equals(modo) && !"eliminar".equals(modo)) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        int codigo = entero(solicitud.getParameter("codigo"));
        String nombre = valor(solicitud, "nombre");
        String estado = valor(solicitud, "estado");
        if ("eliminar".equals(modo)) {
            String resultado = catalogo.eliminar(codigo);
            if ("ok".equals(resultado)) {
                redirigir(solicitud, respuesta);
            } else if ("enuso".equals(resultado)) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "A", 409,
                        "No se puede eliminar: la usan profesionales o agendas. Inactívala en su lugar.");
            } else {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "A", 404, "La especialidad no existe.");
            }
            return;
        }
        if (nombre.isEmpty() || nombre.codePointCount(0, nombre.length()) > 60) {
            mostrar(solicitud, respuesta, sesion, modo, null, nombre, estado, 400,
                    "El nombre es obligatorio (hasta 60 caracteres).");
            return;
        }
        if (!"A".equals(estado) && !"I".equals(estado)) {
            mostrar(solicitud, respuesta, sesion, modo, null, nombre, "A", 400, "Selecciona un estado válido.");
            return;
        }
        if ("crear".equals(modo)) {
            if (catalogo.crear(nombre, estado)) {
                redirigir(solicitud, respuesta);
            } else {
                mostrar(solicitud, respuesta, sesion, modo, null, nombre, estado, 409,
                        "Ya existe una especialidad con ese nombre.");
            }
            return;
        }
        String resultado = catalogo.editar(codigo, nombre, estado);
        if ("ok".equals(resultado)) {
            redirigir(solicitud, respuesta);
        } else if ("repetida".equals(resultado)) {
            mostrar(solicitud, respuesta, sesion, modo, catalogo.buscar(codigo), nombre, estado, 409,
                    "Ya existe otra especialidad con ese nombre.");
        } else {
            mostrar(solicitud, respuesta, sesion, "crear", null, "", "A", 404, "La especialidad no existe.");
        }
    }

    private static int entero(String texto) {
        try {
            return texto == null ? 0 : Integer.parseInt(texto.strip());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static String valor(HttpServletRequest s, String nombre) {
        String v = s.getParameter(nombre);
        return v == null ? "" : v.strip();
    }

    private static void redirigir(HttpServletRequest solicitud, HttpServletResponse respuesta) {
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + RUTA);
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         String modo, Especialidad especialidad, String nombre, String estadoCampo,
                         int estado, String error) throws ServletException, IOException {
        solicitud.setAttribute("especialidades", catalogo.listar());
        solicitud.setAttribute("especialidad", especialidad);
        solicitud.setAttribute("nombre", nombre);
        solicitud.setAttribute("estadoCampo", estadoCampo);
        solicitud.setAttribute("modo", modo);
        solicitud.setAttribute("error", error);
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmespecialidad.jsp").forward(solicitud, respuesta);
    }
}