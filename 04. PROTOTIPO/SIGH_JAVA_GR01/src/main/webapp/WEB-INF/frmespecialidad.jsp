<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Especialidades | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/asignacion.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE GESTIÓN HOSPITALARIA</p>
                <h1>Especialidades</h1>
                <p class="gestion-texto">Administra las especialidades médicas del hospital.</p>
            </div>
        </header>
        <div class="gestion-contenido">
            <section aria-labelledby="listado">
                <h2 id="listado">Especialidades registradas</h2>
                <div class="gestion-tabla">
                    <table>
                        <thead>
                            <tr><th scope="col">Código</th><th scope="col">Nombre</th><th scope="col">Estado</th><th scope="col">Profesionales</th><th scope="col">Acciones</th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="e" items="${especialidades}">
                                <tr>
                                    <th scope="row"><c:out value="${e.codigo}" /></th>
                                    <td><c:out value="${e.nombre}" /></td>
                                    <td><span class="est est-${e.estado}">${e.estado eq 'A' ? 'Activa' : 'Inactiva'}</span></td>
                                    <td><c:out value="${e.profesionales}" /></td>
                                    <td class="gestion-acciones">
                                        <a href="${base}/especialidades?modo=editar&amp;codigo=${e.codigo}#operacion">Editar</a>
                                        <a class="peligro" href="${base}/especialidades?modo=eliminar&amp;codigo=${e.codigo}#operacion">Eliminar</a>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty especialidades}">
                                <tr><td colspan="5">Aún no hay especialidades registradas.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </section>
            <section class="gestion-formulario" aria-labelledby="operacion">
                <c:choose>
                    <c:when test="${modo eq 'editar'}"><h2 id="operacion">Editar especialidad</h2></c:when>
                    <c:when test="${modo eq 'eliminar'}"><h2 id="operacion">Eliminar especialidad</h2></c:when>
                    <c:otherwise><h2 id="operacion">Nueva especialidad</h2></c:otherwise>
                </c:choose>
                <c:if test="${not empty error}">
                    <p class="alerta" role="alert"><c:out value="${error}" /></p>
                </c:if>
                <form action="${base}/especialidades" method="post" autocomplete="off">
                    <input type="hidden" name="token" value="${token}">
                    <input type="hidden" name="modo" value="${modo}">
                    <c:choose>
                        <c:when test="${modo eq 'eliminar'}">
                            <input type="hidden" name="codigo" value="${especialidad.codigo}">
                            <p class="gestion-texto">¿Quieres eliminar la especialidad <strong><c:out value="${especialidad.nombre}" /></strong>? Si ya la usan profesionales o agendas, inactívala en su lugar.</p>
                            <button class="accion accion-peligro" type="submit">Confirmar eliminación</button>
                        </c:when>
                        <c:otherwise>
                            <c:if test="${modo eq 'editar'}">
                                <input type="hidden" name="codigo" value="${especialidad.codigo}">
                                <div class="campo">
                                    <label for="codigo">Código</label>
                                    <input id="codigo" value="${especialidad.codigo}" readonly>
                                </div>
                            </c:if>
                            <div class="campo">
                                <label for="nombre">Nombre</label>
                                <input id="nombre" name="nombre" value="<c:out value='${nombre}' />" maxlength="60" placeholder="Ej. Cardiología" required>
                            </div>
                            <div class="campo">
                                <label for="estado">Estado</label>
                                <select id="estado" name="estado">
                                    <option value="A" ${estadoCampo ne 'I' ? 'selected' : ''}>Activa</option>
                                    <option value="I" ${estadoCampo eq 'I' ? 'selected' : ''}>Inactiva</option>
                                </select>
                            </div>
                            <button class="accion" type="submit">Guardar especialidad</button>
                        </c:otherwise>
                    </c:choose>
                </form>
                <c:if test="${modo ne 'crear'}">
                    <a class="enlace-personal gestion-cancelar" href="${base}/especialidades">Cancelar</a>
                </c:if>
            </section>
        </div>
    </main>
</body>
</html>
