<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<c:if test="${not empty menu}">
<link rel="stylesheet" href="${base}/css/menu.css">
<nav class="menu-sigh" aria-label="Menú principal">
    <a class="menu-marca" href="${base}/inicio"><span class="menu-escudo" aria-hidden="true">S</span> SIGH</a>
    <ul class="menu-barra">
        <li class="menu-item">
            <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false">Archivo</button>
            <div class="menu-desplegable">
                <span class="menu-pronto" aria-disabled="true">Conectar</span>
                <form action="${base}/salir" method="post">
                    <input type="hidden" name="token" value="${token}">
                    <button class="menu-enlace" type="submit">Desconectar</button>
                </form>
                <hr>
                <a href="${base}/construccion?op=importar">Importar datos</a>
                <a href="${base}/construccion?op=exportar">Exportar datos</a>
                <hr>
                <form action="${base}/salir" method="post">
                    <input type="hidden" name="token" value="${token}">
                    <button class="menu-enlace" type="submit">Salir</button>
                </form>
            </div>
        </li>
        <c:forEach var="s" items="${menu}">
            <li class="menu-item ${s.accesible ? '' : 'menu-sin-acceso'}">
                <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false"
                        title="${s.accesible ? '' : 'Sin opciones asignadas'}"><c:out value="${s.descripcion}" /><c:if test="${not s.accesible}"> <span aria-hidden="true">🔒</span></c:if></button>
                <div class="menu-desplegable">
                    <c:if test="${not s.accesible}"><span class="menu-pronto" aria-disabled="true">No tienes opciones asignadas en este subsistema.</span></c:if>
                    <c:forEach var="g" items="${s.grupos}">
                        <p class="menu-grupo"><c:out value="${g.titulo}" /></p>
                        <c:forEach var="i" items="${g.items}">
                            <c:choose>
                                <c:when test="${not empty i.ruta}">
                                    <a href="${base}${i.ruta}"<c:if test="${fn:startsWith(i.ruta, '/reporte')}"> target="_blank" rel="noopener"</c:if>><c:out value="${i.descripcion}" /></a>
                                </c:when>
                                <c:otherwise>
                                    <span class="menu-pronto" aria-disabled="true"><c:out value="${i.descripcion}" /></span>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                    </c:forEach>
                </div>
            </li>
        </c:forEach>
        <li class="menu-item">
            <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false">Ayuda</button>
            <div class="menu-desplegable menu-derecha">
                <button class="menu-enlace" type="button" id="menu-acerca">Acerca de</button>
                <a href="${base}/construccion?op=ayuda">Ayuda en línea</a>
            </div>
        </li>
    </ul>
    <dialog id="dialogo-acerca" class="menu-dialogo">
        <h2>SIGH</h2>
        <p>Sistema Integral de Gestión Hospitalaria.</p>
        <p>Subsistemas: Personal, Finanzas, Seguridad y Gestión hospitalaria.</p>
        <form method="dialog"><button class="accion" type="submit">Cerrar</button></form>
    </dialog>
</nav>
<script src="${base}/js/menu.js" defer></script>
</c:if>
