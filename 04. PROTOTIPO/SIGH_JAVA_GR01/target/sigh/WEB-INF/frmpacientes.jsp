<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Pacientes | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/asignacion.css">
    <link rel="stylesheet" href="${base}/css/pacientes.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE GESTIÓN HOSPITALARIA</p>
                <h1>Pacientes e historia clínica</h1>
                <p class="gestion-texto">Registra pacientes; el número de historia clínica se asigna al guardar.</p>
            </div>
            <div class="gestion-acciones">
                <a class="enlace-personal" href="${base}/pacientes?modo=crear#operacion">+ Nuevo paciente</a>
            </div>
        </header>

        <c:if test="${modo ne 'lista'}">
        <section class="gestion-formulario pac-formulario" aria-labelledby="operacion">
            <c:choose>
                <c:when test="${modo eq 'editar'}"><h2 id="operacion">Editar paciente</h2></c:when>
                <c:when test="${modo eq 'eliminar'}"><h2 id="operacion">Eliminar paciente</h2></c:when>
                <c:otherwise><h2 id="operacion">Nuevo paciente</h2></c:otherwise>
            </c:choose>
            <c:if test="${not empty error}"><p class="alerta" role="alert"><c:out value="${error}" /></p></c:if>
            <form action="${base}/pacientes" method="post" autocomplete="off">
                <input type="hidden" name="token" value="${token}">
                <input type="hidden" name="modo" value="${modo}">
                <c:choose>
                    <c:when test="${modo eq 'eliminar'}">
                        <input type="hidden" name="codigo" value="${paciente.codigo}">
                        <p class="gestion-texto">¿Quieres eliminar a <strong><c:out value="${paciente.nombreCompleto}" /></strong> (historia <c:out value="${paciente.historia}" />)? Si tiene citas o atenciones, inactívalo en su lugar.</p>
                        <button class="accion accion-peligro" type="submit">Confirmar eliminación</button>
                    </c:when>
                    <c:otherwise>
                        <input type="hidden" name="codigo" value="${paciente.codigo}">
                        <h3 class="pac-seccion">Identificación</h3>
                        <div class="pac-grid">
                            <div class="campo">
                                <label for="historia">Historia clínica</label>
                                <input id="historia" value="${modo eq 'editar' ? paciente.historia : 'Se asigna al guardar'}" readonly>
                            </div>
                            <div class="campo">
                                <label for="tipoDoc">Tipo de documento</label>
                                <select id="tipoDoc" name="tipoDoc">
                                    <option value="C" ${paciente.tipoDoc eq 'C' ? 'selected' : ''}>Cédula</option>
                                    <option value="P" ${paciente.tipoDoc eq 'P' ? 'selected' : ''}>Pasaporte</option>
                                    <option value="R" ${paciente.tipoDoc eq 'R' ? 'selected' : ''}>Refugiado</option>
                                    <option value="X" ${paciente.tipoDoc eq 'X' ? 'selected' : ''}>Provisional (sin documento)</option>
                                </select>
                            </div>
                            <div class="campo">
                                <label for="numDoc" id="etiqueta-doc">Número de documento</label>
                                <input id="numDoc" name="numDoc" value="<c:out value='${paciente.numDoc}' />" maxlength="20">
                            </div>
                            <div class="campo">
                                <label for="apellido">Apellidos</label>
                                <input id="apellido" name="apellido" value="<c:out value='${paciente.apellido}' />" maxlength="60" required>
                            </div>
                            <div class="campo">
                                <label for="nombre">Nombres</label>
                                <input id="nombre" name="nombre" value="<c:out value='${paciente.nombre}' />" maxlength="60" required>
                            </div>
                            <div class="campo">
                                <label for="fecNac">Fecha de nacimiento <span>(opcional)</span></label>
                                <input id="fecNac" name="fecNac" type="date" min="1900-01-01" value="<c:out value='${paciente.fecNac}' />">
                            </div>
                            <div class="campo">
                                <label for="sexo">Sexo</label>
                                <select id="sexo" name="sexo" required>
                                    <option value="">Selecciona</option>
                                    <option value="M" ${paciente.sexo eq 'M' ? 'selected' : ''}>Masculino</option>
                                    <option value="F" ${paciente.sexo eq 'F' ? 'selected' : ''}>Femenino</option>
                                </select>
                            </div>
                            <div class="campo">
                                <label for="estado">Estado</label>
                                <select id="estado" name="estado">
                                    <option value="A" ${paciente.estado ne 'I' ? 'selected' : ''}>Activo</option>
                                    <option value="I" ${paciente.estado eq 'I' ? 'selected' : ''}>Inactivo</option>
                                </select>
                            </div>
                        </div>
                        <h3 class="pac-seccion">Contacto</h3>
                        <div class="pac-grid">
                            <div class="campo pac-ancho">
                                <label for="direccion">Dirección <span>(opcional)</span></label>
                                <input id="direccion" name="direccion" value="<c:out value='${paciente.direccion}' />" maxlength="200">
                            </div>
                            <div class="campo">
                                <label for="telefono">Teléfono <span>(opcional)</span></label>
                                <input id="telefono" name="telefono" type="tel" value="<c:out value='${paciente.telefono}' />" maxlength="15">
                            </div>
                            <div class="campo">
                                <label for="email">Correo electrónico <span>(opcional)</span></label>
                                <input id="email" name="email" type="email" value="<c:out value='${paciente.email}' />" maxlength="100">
                            </div>
                        </div>
                        <h3 class="pac-seccion">Contacto de emergencia</h3>
                        <div class="pac-grid">
                            <div class="campo">
                                <label for="contacto">Nombre <span>(opcional)</span></label>
                                <input id="contacto" name="contacto" value="<c:out value='${paciente.contacto}' />" maxlength="100">
                            </div>
                            <div class="campo">
                                <label for="telContacto">Teléfono <span>(opcional)</span></label>
                                <input id="telContacto" name="telContacto" type="tel" value="<c:out value='${paciente.telContacto}' />" maxlength="15">
                            </div>
                        </div>
                        <button class="accion pac-guardar" type="submit">Guardar paciente</button>
                    </c:otherwise>
                </c:choose>
            </form>
            <a class="enlace-personal gestion-cancelar" href="${base}/pacientes">Cancelar</a>
        </section>
        </c:if>

        <section class="pac-listado" aria-labelledby="listado">
            <h2 id="listado">Pacientes registrados</h2>
            <c:if test="${not empty mensaje}"><p class="estado" role="status"><c:out value="${mensaje}" /></p></c:if>
            <c:if test="${modo eq 'lista' and not empty error}"><p class="alerta" role="alert"><c:out value="${error}" /></p></c:if>
            <form class="pac-buscar" action="${base}/pacientes" method="get">
                <input id="q" name="q" type="search" value="<c:out value='${q}' />" placeholder="Buscar por apellidos, nombres, historia o documento" aria-label="Buscar paciente">
                <button class="mini" type="submit">Buscar</button>
                <c:if test="${not empty q}"><a class="enlace-personal" href="${base}/pacientes">Limpiar</a></c:if>
            </form>
            <div class="gestion-tabla">
                <table>
                    <thead>
                        <tr><th scope="col">Historia</th><th scope="col">Paciente</th><th scope="col">Documento</th><th scope="col">Nacimiento</th><th scope="col">Sexo</th><th scope="col">Estado</th><th scope="col">Acciones</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="p" items="${pacientes}">
                            <tr>
                                <th scope="row"><c:out value="${p.historia}" /></th>
                                <td><c:out value="${p.nombreCompleto}" /></td>
                                <td><c:out value="${p.tipoDocTexto}" /> <c:out value="${p.numDoc}" /></td>
                                <td><c:out value="${p.fecNac}" default="—" /></td>
                                <td>${p.sexo eq 'M' ? 'Masculino' : 'Femenino'}</td>
                                <td><span class="est est-${p.estado}">${p.estado eq 'A' ? 'Activo' : 'Inactivo'}</span></td>
                                <td class="gestion-acciones">
                                    <a href="${base}/pacientes?modo=editar&amp;codigo=${p.codigo}#operacion">Editar</a>
                                    <a class="peligro" href="${base}/pacientes?modo=eliminar&amp;codigo=${p.codigo}#operacion">Eliminar</a>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty pacientes}"><tr><td colspan="7">No hay pacientes para mostrar.</td></tr></c:if>
                    </tbody>
                </table>
            </div>
        </section>
    </main>
    <script src="${base}/js/pacientes.js"></script>
</body>
</html>
