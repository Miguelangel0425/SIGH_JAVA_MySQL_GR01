package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoPerfiles;
import ec.edu.sigh.modelo.CatalogoUsuarios;
import ec.edu.sigh.modelo.PerfilDetalle;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

// Subsistema de seguridad, tablas básicas: mantenimiento de perfiles.
@WebServlet("/perfiles")
public final class PerfilesServlet extends HttpServlet {
    private static final String RUTA = "/perfiles";
    private final CatalogoPerfiles catalogo = new CatalogoPerfiles();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession();
        String modo = solicitud.getParameter("modo");
        PerfilDetalle actual = null;
        if ("editar".equals(modo) || "eliminar".equals(modo)) {
            actual = catalogo.buscar(CatalogoPerfiles.normalizarCodigo(solicitud.getParameter("codigo")));
            if (actual == null) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 404, "El perfil no existe.");
                return;
            }
            if ("eliminar".equals(modo) && actual.isProtegido()) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 403,
                        "El perfil de administrador no se puede eliminar.");
                return;
            }
        }
        mostrar(solicitud, respuesta, sesion, actual == null ? "crear" : modo, actual,
                actual == null ? "" : actual.getCodigo(), actual == null ? "" : actual.getDescripcion(),
                actual == null || actual.getObservacion() == null ? "" : actual.getObservacion(), 200, "");
    }

    @Override
    protected void doPost(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        solicitud.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (solicitud.getContentLengthLong() > 8192 || sesion == null
                || !SesionAcceso.token(sesion).equals(solicitud.getParameter("token"))) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST, "Formulario inválido o vencido.");
            return;
        }
        String modo = solicitud.getParameter("modo");
        if (!"crear".equals(modo) && !"editar".equals(modo) && !"eliminar".equals(modo)) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        String codigo = CatalogoPerfiles.normalizarCodigo(solicitud.getParameter("codigo"));
        String descripcion = texto(solicitud, "descripcion");
        String observacion = texto(solicitud, "observacion");
        if (!codigo.matches(CatalogoPerfiles.CODIGO_VALIDO)) {
            mostrar(solicitud, respuesta, sesion, "crear", null, codigo, descripcion, observacion, 400,
                    "El código debe tener de 1 a 8 letras mayúsculas o números.");
            return;
        }
        if ("eliminar".equals(modo)) {
            if (CatalogoUsuarios.PERFIL_ADMIN.equals(codigo)) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 403,
                        "El perfil de administrador no se puede eliminar.");
                return;
            }
            String resultado = catalogo.eliminar(codigo);
            if ("ok".equals(resultado)) {
                redirigir(solicitud, respuesta);
            } else if ("enuso".equals(resultado)) {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 409,
                        "No se puede eliminar: el perfil tiene usuarios u opciones asignados. Retíralos primero.");
            } else {
                mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 404, "El perfil no existe.");
            }
            return;
        }
        if (descripcion.isEmpty() || descripcion.codePointCount(0, descripcion.length()) > 100) {
            mostrar(solicitud, respuesta, sesion, modo, null, codigo, descripcion, observacion, 400,
                    "La descripción es obligatoria (hasta 100 caracteres).");
            return;
        }
        if (observacion.codePointCount(0, observacion.length()) > 1000) {
            mostrar(solicitud, respuesta, sesion, modo, null, codigo, descripcion, observacion, 400,
                    "La observación debe tener hasta 1000 caracteres.");
            return;
        }
        String obs = observacion.isEmpty() ? null : observacion;
        boolean guardado = "crear".equals(modo)
                ? catalogo.crear(codigo, descripcion, obs) : catalogo.editar(codigo, descripcion, obs);
        if (guardado) {
            redirigir(solicitud, respuesta);
        } else if ("crear".equals(modo)) {
            mostrar(solicitud, respuesta, sesion, modo, null, codigo, descripcion, observacion, 409,
                    "Ese código ya está registrado.");
        } else {
            mostrar(solicitud, respuesta, sesion, "crear", null, "", "", "", 404, "El perfil no existe.");
        }
    }

    private static String texto(HttpServletRequest s, String nombre) {
        String v = s.getParameter(nombre);
        return v == null ? "" : v.strip();
    }

    private static void redirigir(HttpServletRequest solicitud, HttpServletResponse respuesta) {
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + RUTA);
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         String modo, PerfilDetalle perfil, String codigo, String descripcion, String observacion,
                         int estado, String error) throws ServletException, IOException {
        solicitud.setAttribute("perfiles", catalogo.listar());
        solicitud.setAttribute("perfil", perfil);
        solicitud.setAttribute("codigo", codigo);
        solicitud.setAttribute("descripcion", descripcion);
        solicitud.setAttribute("observacion", observacion);
        solicitud.setAttribute("modo", modo);
        solicitud.setAttribute("error", error);
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmperfiles.jsp").forward(solicitud, respuesta);
    }
}