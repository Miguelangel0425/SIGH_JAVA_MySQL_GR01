<%@ page contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="sigh" tagdir="/WEB-INF/tags" %>
<sigh:marco titulo="Sesión iniciada" menu="true">
    <p class="estado">✓ Sesión iniciada</p>
    <h1 id="titulo">Hola, <c:out value="${requestScope.nombre}" />.</h1>
    <p class="introduccion">Ingresaste al prototipo del Sistema Integral de Gestión Hospitalaria. Usa el menú superior para navegar por los subsistemas.</p>
</sigh:marco>
