<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>En construcción | SIGH</title>
    <link rel="stylesheet" href="${base}/css/departamentos.css">
    <link rel="stylesheet" href="${base}/css/construccion.css">
</head>
<body>
    <jsp:include page="/WEB-INF/menu.jsp" />
    <main class="gestion construccion">
        <img class="construccion-imagen" src="${base}/resources/sullivan.png" alt="Sullivan con bata médica y estetoscopio" width="459" height="668">
        <div class="construccion-texto">
            <p class="gestion-etiqueta">SIGH · <c:out value="${subsistema}" /></p>
            <h1>Seguimos en construcción</h1>
            <p class="construccion-opcion"><c:out value="${titulo}" /></p>
            <p class="gestion-texto">Esta opción todavía no tiene funcionalidad. Sullivan y el equipo están trabajando en ella.</p>
            <a class="accion" href="${base}/inicio">Volver al inicio</a>
        </div>
    </main>
</body>
</html>
