<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Asignar opciones a perfil | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/acceso.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE SEGURIDAD</p>
                <h1>Asignar opciones a perfil</h1>
                <p class="gestion-texto">Elige un perfil y define qué opciones del menú puede usar.</p>
            </div>
        </header>
        <section class="asig">
            <form class="gestion-filtro" action="${base}/opciones" method="get">
                <div class="campo">
                    <label for="perfil">Perfil</label>
                    <select id="perfil" name="perfil" onchange="this.form.submit()">
                        <option value="">Selecciona un perfil</option>
                        <c:forEach var="p" items="${perfiles}">
                            <option value="${p.codigo}" ${p.codigo eq perfil.codigo ? 'selected' : ''}><c:out value="${p.codigo}" /> - <c:out value="${p.descripcion}" /></option>
                        </c:forEach>
                    </select>
                </div>
                <noscript><button class="accion" type="submit">Ver</button></noscript>
            </form>
            <c:if test="${not empty error}"><p class="alerta" role="alert"><c:out value="${error}" /></p></c:if>
            <c:if test="${not empty mensaje}"><p class="estado" role="status"><c:out value="${mensaje}" /></p></c:if>
            <c:if test="${empty perfiles}"><p class="gestion-texto">No hay perfiles registrados (xeper_perfi está vacía).</p></c:if>
            <c:if test="${not empty perfil}">
                <div class="asig-listas">
                    <form action="${base}/opciones" method="post" class="asig-caja">
                        <input type="hidden" name="token" value="${token}">
                        <input type="hidden" name="perfil" value="${perfil.codigo}">
                        <h2>Disponibles <span>(${disponibles.size()})</span></h2>
                        <ul class="asig-lista">
                            <c:forEach var="u" items="${disponibles}">
                                <li><label><input type="checkbox" name="opciones" value="${u.codigo}"> <strong><c:out value="${u.subsistema}" /></strong> <span><c:out value="${u.descripcion}" /></span></label></li>
                            </c:forEach>
                            <c:if test="${empty disponibles}"><li class="vacio">Sin opciones disponibles.</li></c:if>
                        </ul>
                        <div class="botones">
                            <button class="accion" type="submit" name="accion" value="asignar" ${empty disponibles ? 'disabled' : ''}>Asignar seleccionados →</button>
                            <button class="accion" type="submit" name="accion" value="asignar_todos" formnovalidate ${empty disponibles ? 'disabled' : ''}
                                    onclick="return confirm('¿Asignar las ${disponibles.size()} opciones disponibles?')">Asignar todos ⇒</button>
                        </div>
                    </form>
                    <form action="${base}/opciones" method="post" class="asig-caja">
                        <input type="hidden" name="token" value="${token}">
                        <input type="hidden" name="perfil" value="${perfil.codigo}">
                        <h2>Opciones de <c:out value="${perfil.descripcion}" /> <span>(${asignados.size()})</span></h2>
                        <ul class="asig-lista">
                            <c:forEach var="u" items="${asignados}">
                                <li><label><input type="checkbox" name="opciones" value="${u.codigo}"> <strong><c:out value="${u.subsistema}" /></strong> <span><c:out value="${u.descripcion}" /></span></label></li>
                            </c:forEach>
                            <c:if test="${empty asignados}"><li class="vacio">Ninguna opción asignada.</li></c:if>
                        </ul>
                        <div class="botones">
                            <button class="accion accion-peligro" type="submit" name="accion" value="retirar" ${empty asignados ? 'disabled' : ''}>← Retirar seleccionados</button>
                            <button class="accion accion-peligro" type="submit" name="accion" value="retirar_todos" ${empty asignados ? 'disabled' : ''}
                                    onclick="return confirm('¿Retirar las ${asignados.size()} opciones asignadas al perfil?')">⇐ Retirar todos</button>
                        </div>
                    </form>
                </div>
            </c:if>
        </section>
    </main>
</body>
</html>
