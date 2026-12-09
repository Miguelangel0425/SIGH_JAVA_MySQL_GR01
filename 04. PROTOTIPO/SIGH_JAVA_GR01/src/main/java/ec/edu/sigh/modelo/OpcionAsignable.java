package ec.edu.sigh.modelo;

public final class OpcionAsignable {
    private final String codigo;
    private final String subsistema;
    private final String descripcion;

    public OpcionAsignable(String codigo, String subsistema, String descripcion) {
        this.codigo = codigo;
        this.subsistema = subsistema;
        this.descripcion = descripcion;
    }

    public String getCodigo() {
        return codigo;
    }

    public String getSubsistema() {
        return subsistema;
    }

    public String getDescripcion() {
        return descripcion;
    }
    
}
