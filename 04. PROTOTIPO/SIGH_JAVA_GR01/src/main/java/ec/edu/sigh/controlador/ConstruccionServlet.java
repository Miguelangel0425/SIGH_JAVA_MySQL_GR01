package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoMenu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Map;

// Plantilla "Seguimos en construcción" para toda opción del menú que aún no tiene pantalla.
@WebServlet("/construccion")
public final class ConstruccionServlet extends HttpServlet {
    private static final Map<String, String> ARCHIVO = Map.of(
            "importar", "Importar datos",
            "exportar", "Exportar datos",
            "ayuda", "Ayuda en línea");
    private final CatalogoMenu menu = new CatalogoMenu();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        String op = solicitud.getParameter("op");
        String titulo = op == null ? null : ARCHIVO.get(op);
        String subsistema = "SIGH";
        if (titulo == null && op != null && op.matches("[0-9][BPR][0-9]")) {
            String[] datos = menu.describir(op);
            if (datos != null) {
                subsistema = datos[0];
                titulo = datos[1];
            }
        }
        if (titulo == null) {
            respuesta.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        solicitud.setAttribute("subsistema", subsistema);
        solicitud.setAttribute("titulo", titulo);
        respuesta.setHeader("Cache-Control", "no-store");
        solicitud.getRequestDispatcher("/WEB-INF/frmconstruccion.jsp").forward(solicitud, respuesta);
    }
}