package ec.edu.sigh.modelo;

import java.util.List;

// Grupo dentro de un subsistema: tablas básicas, procesos o reportes.
public final class MenuGrupo {
    private final String titulo;
    private final List<MenuItem> items;

    public MenuGrupo(String titulo, List<MenuItem> items) {
        this.titulo = titulo;
        this.items = items;
    }

    public String getTitulo() {
        return titulo;
    }

    public List<MenuItem> getItems() {
        return items;
    }
}