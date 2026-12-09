<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Usuarios | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/acceso.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE SEGURIDAD</p>
                <h1>Usuarios</h1>
                <p class="gestion-texto">Registra accesos, restablece contraseñas y administra el estado.</p>
            </div>
        </header>
        <div class="gestion-contenido">
            <section aria-labelledby="listado">
                <h2 id="listado">Usuarios registrados</h2>
                <c:if test="${not empty mensaje}"><p class="estado" role="status"><c:out value="${mensaje}" /></p></c:if>
                <div class="gestion-tabla">
                    <table>
                        <thead><tr><th scope="col">Usuario</th><th scope="col">Persona</th><th scope="col">Estado</th><th scope="col">Acciones</th></tr></thead>
                        <tbody>
                            <c:forEach var="u" items="${usuarios}">
                                <tr>
                                    <th scope="row"><c:out value="${u.login}" /></th>
                                    <td><c:out value="${u.persona}" /></td>
                                    <td><span class="est est-${u.estado}">${u.estado eq 'A' ? 'Activo' : (u.estado eq 'I' ? 'Inactivo' : 'Bloqueado')}</span></td>
                                    <td>
                                        <a href="${base}/usuarios?modo=restablecer&amp;login=${u.login}#operacion">Restablecer contraseña</a>
                                        <c:if test="${u.login ne yo}">
                                            <form class="en-linea" action="${base}/usuarios" method="post">
                                                <input type="hidden" name="token" value="${token}">
                                                <input type="hidden" name="accion" value="estado">
                                                <input type="hidden" name="login" value="${u.login}">
                                                <c:if test="${u.estado ne 'A'}"><button class="mini" name="estado" value="A">Activar</button></c:if>
                                                <c:if test="${u.estado eq 'A'}"><button class="mini" name="estado" value="I">Inactivar</button>
                                                <button class="mini mini-peligro" name="estado" value="B">Bloquear</button></c:if>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty usuarios}"><tr><td colspan="4">No hay usuarios registrados.</td></tr></c:if>
                        </tbody>
                    </table>
                </div>
            </section>
            <section class="gestion-formulario" aria-labelledby="operacion">
                <c:if test="${not empty error}"><p class="alerta" role="alert"><c:out value="${error}" /></p></c:if>
                <c:if test="${not empty credenciales}">
                    <div class="credenciales" role="status">
                        <strong>Credenciales generadas</strong>
                        <p>Usuario: <code><c:out value="${credenciales[0]}" /></code></p>
                        <p>Contraseña temporal: <code><c:out value="${credenciales[1]}" /></code></p>
                        <p class="gestion-texto">Cópialas ahora: no se volverán a mostrar. El usuario deberá cambiar la contraseña al ingresar.</p>
                    </div>
                </c:if>
                <c:choose>
                    <c:when test="${not empty objetivo}">
                        <h2 id="operacion">Restablecer contraseña</h2>
                        <p class="gestion-texto">Usuario: <strong><c:out value="${objetivo}" /></strong>. La contraseña será temporal: la cambiará al ingresar.</p>
                        <form action="${base}/usuarios" method="post" autocomplete="off">
                            <input type="hidden" name="token" value="${token}">
                            <input type="hidden" name="accion" value="restablecer">
                            <input type="hidden" name="login" value="${objetivo}">
                            <c:if test="${admin}">
                            <label class="auto"><input type="checkbox" id="auto" name="auto" value="1" checked> Generar contraseña automáticamente</label>
                            </c:if>
                            <div class="campo manual">
                                <label for="clave">Contraseña temporal</label>
                                <input id="clave" name="clave" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                            </div>
                            <div class="campo manual">
                                <label for="repetir">Repetir contraseña</label>
                                <input id="repetir" name="repetir" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                            </div>
                            <button class="accion" type="submit">Restablecer</button>
                        </form>
                        <a class="enlace-personal gestion-cancelar" href="${base}/usuarios">Cancelar</a>
                    </c:when>
                    <c:otherwise>
                        <h2 id="operacion">Nuevo usuario</h2>
                        <form action="${base}/usuarios" method="post" autocomplete="off">
                            <input type="hidden" name="token" value="${token}">
                            <input type="hidden" name="accion" value="crear">
                            <div class="campo">
                                <label for="buscar-persona">Persona</label>
                                <input id="buscar-persona" type="search" placeholder="Buscar por apellidos, nombres o código" autocomplete="off" hidden>
                                <select id="persona" name="persona" required>
                                    <option value="">Selecciona una persona sin usuario</option>
                                    <c:forEach var="p" items="${personas}">
                                        <option value="${p.codigo}" ${p.codigo eq persona ? 'selected' : ''}><c:out value="${p.codigo}" /> - <c:out value="${p.descripcion}" /></option>
                                    </c:forEach>
                                </select>
                                <p class="gestion-texto" id="resultado-persona" aria-live="polite" hidden></p>
                            </div>
                            <c:if test="${admin}">
                            <label class="auto"><input type="checkbox" id="auto" name="auto" value="1" checked> Generar usuario y contraseña automáticamente</label>
                            </c:if>
                            <div class="campo manual">
                                <label for="login">Usuario</label>
                                <input id="login" name="login" value="<c:out value='${login}' />" minlength="3" maxlength="64" required>
                            </div>
                            <div class="campo manual">
                                <label for="clave">Contraseña temporal</label>
                                <input id="clave" name="clave" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                            </div>
                            <div class="campo manual">
                                <label for="repetir">Repetir contraseña</label>
                                <input id="repetir" name="repetir" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                            </div>
                            <div class="campo manual">
                                <label for="piefir">Pie de firma</label>
                                <input id="piefir" name="piefir" value="<c:out value='${piefir}' />" maxlength="100" required>
                            </div>
                            <button class="accion" type="submit">Crear usuario</button>
                        </form>
                    </c:otherwise>
                </c:choose>
            </section>
        </div>
    </main>
    <script src="${base}/js/usuarios.js?v=2"></script>
</body>
</html>
