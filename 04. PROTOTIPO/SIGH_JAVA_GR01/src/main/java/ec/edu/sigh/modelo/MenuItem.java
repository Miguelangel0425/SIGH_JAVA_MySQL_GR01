package ec.edu.sigh.modelo;

public final class MenuItem {
    private final String descripcion;
    private final String ruta;

    public MenuItem(String descripcion, String ruta) {
        this.descripcion = descripcion;
        this.ruta = ruta;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public String getRuta() {
        return ruta;
    }
    
}
