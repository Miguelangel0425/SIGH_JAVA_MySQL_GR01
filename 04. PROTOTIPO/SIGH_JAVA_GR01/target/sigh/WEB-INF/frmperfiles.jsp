<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Perfiles | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/acceso.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE SEGURIDAD</p>
                <h1>Perfiles</h1>
                <p class="gestion-texto">Administra el catálogo de perfiles. Sus opciones y usuarios se asignan en los procesos de Seguridad.</p>
            </div>
        </header>
        <div class="gestion-contenido">
            <section aria-labelledby="listado">
                <h2 id="listado">Perfiles registrados</h2>
                <div class="gestion-tabla">
                    <table>
                        <thead>
                            <tr><th scope="col">Código</th><th scope="col">Descripción</th><th scope="col">Usuarios</th><th scope="col">Opciones</th><th scope="col">Acciones</th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="p" items="${perfiles}">
                                <tr>
                                    <th scope="row"><c:out value="${p.codigo}" /></th>
                                    <td><c:out value="${p.descripcion}" /></td>
                                    <td><c:out value="${p.usuarios}" /></td>
                                    <td><c:out value="${p.opciones}" /></td>
                                    <td class="gestion-acciones">
                                        <a href="${base}/perfiles?modo=editar&amp;codigo=${p.codigo}#operacion">Editar</a>
                                        <c:if test="${not p.protegido}">
                                            <a class="peligro" href="${base}/perfiles?modo=eliminar&amp;codigo=${p.codigo}#operacion">Eliminar</a>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty perfiles}">
                                <tr><td colspan="5">Aún no hay perfiles registrados.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </section>
            <section class="gestion-formulario" aria-labelledby="operacion">
                <c:choose>
                    <c:when test="${modo eq 'editar'}"><h2 id="operacion">Editar perfil</h2></c:when>
                    <c:when test="${modo eq 'eliminar'}"><h2 id="operacion">Eliminar perfil</h2></c:when>
                    <c:otherwise><h2 id="operacion">Nuevo perfil</h2></c:otherwise>
                </c:choose>
                <c:if test="${not empty error}">
                    <p class="alerta" role="alert"><c:out value="${error}" /></p>
                </c:if>
                <form action="${base}/perfiles" method="post" autocomplete="off">
                    <input type="hidden" name="token" value="${token}">
                    <input type="hidden" name="modo" value="${modo}">
                    <c:choose>
                        <c:when test="${modo eq 'eliminar'}">
                            <input type="hidden" name="codigo" value="${perfil.codigo}">
                            <p class="gestion-texto">¿Quieres eliminar el perfil <strong><c:out value="${perfil.codigo}" /></strong> (<c:out value="${perfil.descripcion}" />)? Solo se puede si no tiene usuarios ni opciones asignados.</p>
                            <button class="accion accion-peligro" type="submit">Confirmar eliminación</button>
                        </c:when>
                        <c:otherwise>
                            <div class="campo">
                                <label for="codigo">Código</label>
                                <c:choose>
                                    <c:when test="${modo eq 'editar'}">
                                        <input id="codigo" name="codigo" value="<c:out value='${codigo}' />" readonly>
                                    </c:when>
                                    <c:otherwise>
                                        <input id="codigo" name="codigo" value="<c:out value='${codigo}' />" maxlength="8" pattern="[A-Za-z0-9]{1,8}" placeholder="Ej. ENFE0001" style="text-transform: uppercase" required>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="campo">
                                <label for="descripcion">Descripción</label>
                                <input id="descripcion" name="descripcion" value="<c:out value='${descripcion}' />" maxlength="100" required>
                            </div>
                            <div class="campo">
                                <label for="observacion">Observación <span>(opcional)</span></label>
                                <textarea id="observacion" name="observacion" rows="3" maxlength="1000"><c:out value="${observacion}" /></textarea>
                            </div>
                            <button class="accion" type="submit">Guardar perfil</button>
                        </c:otherwise>
                    </c:choose>
                </form>
                <c:if test="${modo ne 'crear'}">
                    <a class="enlace-personal gestion-cancelar" href="${base}/perfiles">Cancelar</a>
                </c:if>
            </section>
        </div>
    </main>
</body>
</html>
