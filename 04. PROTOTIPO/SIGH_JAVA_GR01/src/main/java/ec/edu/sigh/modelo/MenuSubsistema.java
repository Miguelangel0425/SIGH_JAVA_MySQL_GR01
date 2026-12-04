package ec.edu.sigh.modelo;

import java.util.List;

public final class MenuSubsistema {
    private final String codigo;
    private final String descripcion;
    private final List<MenuGrupo> grupos;

    public MenuSubsistema(String codigo, String descripcion, List<MenuGrupo> grupos) {
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.grupos = grupos;
    }

    public String getCodigo() {
        return codigo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public List<MenuGrupo> getGrupos() {
        return grupos;
    }
    
    public boolean isAccesible(){
        return !grupos.isEmpty();
    }
}
