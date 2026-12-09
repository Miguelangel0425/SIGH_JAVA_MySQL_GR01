<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Cambiar contraseña | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/acceso.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion clave">
        <header class="gestion-cabecera">
            <div>
                <p class="gestion-etiqueta">SIGH · SUBSISTEMA DE SEGURIDAD</p>
                <h1>Cambiar contraseña</h1>
                <p class="gestion-texto">
                    <c:choose>
                        <c:when test="${obligatorio}">Tu contraseña es temporal. Debes cambiarla para continuar.</c:when>
                        <c:otherwise>Ingresa tu contraseña actual y elige una nueva.</c:otherwise>
                    </c:choose>
                </p>
            </div>
            <div class="gestion-acciones">
                <c:if test="${not obligatorio}"><a class="enlace-personal" href="${base}/inicio">Inicio</a></c:if>
                <form action="${base}/salir" method="post">
                    <input type="hidden" name="token" value="${token}">
                    <button class="accion" type="submit">Cerrar sesión</button>
                </form>
            </div>
        </header>
        <section class="gestion-formulario clave-form">
            <c:if test="${not empty error}"><p class="alerta" role="alert"><c:out value="${error}" /></p></c:if>
            <form action="${base}/clave" method="post" autocomplete="off">
                <input type="hidden" name="token" value="${token}">
                <div class="campo">
                    <label for="actual">Contraseña actual</label>
                    <input id="actual" name="actual" type="password" maxlength="128" autocomplete="current-password" required>
                </div>
                <div class="campo">
                    <label for="nueva">Nueva contraseña</label>
                    <input id="nueva" name="nueva" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                </div>
                <div class="campo">
                    <label for="repetir">Repetir nueva contraseña</label>
                    <input id="repetir" name="repetir" type="password" minlength="8" maxlength="64" autocomplete="new-password" required>
                </div>
                <button class="accion" type="submit">Cambiar contraseña</button>
            </form>
        </section>
    </main>
</body>
</html>
