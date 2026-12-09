// Con "generar automáticamente" marcado, los campos manuales se ocultan y no se envían.
(function () {
    var auto = document.getElementById('auto');
    if (!auto) { return; }
    function aplicar() {
        document.querySelectorAll('.manual').forEach(function (bloque) {
            bloque.hidden = auto.checked;
            bloque.querySelectorAll('input').forEach(function (campo) {
                campo.disabled = auto.checked;
            });
        });
    }
    auto.addEventListener('change', aplicar);
    aplicar();
})();

// Buscador de personas: filtra mientras se escribe (sin tildes, sin importar mayúsculas ni el orden de las palabras).
(function () {
    var buscador = document.getElementById('buscar-persona');
    var lista = document.getElementById('persona');
    var resultado = document.getElementById('resultado-persona');
    if (!buscador || !lista) { return; }

    function normalizar(texto) {
        return texto.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
    }

    var opciones = Array.prototype.slice.call(lista.options)
        .filter(function (o) { return o.value !== ''; })
        .map(function (o) { return { valor: o.value, texto: o.text, clave: normalizar(o.text), elegida: o.selected }; });
    var elegido = (opciones.filter(function (o) { return o.elegida; })[0] || {}).valor || '';

    function pintar() {
        var palabras = normalizar(buscador.value).split(/\s+/).filter(Boolean);
        var coinciden = opciones.filter(function (o) {
            return palabras.every(function (p) { return o.clave.indexOf(p) !== -1; });
        });
        lista.innerHTML = '';
        coinciden.forEach(function (o) {
            var opcion = new Option(o.texto, o.valor, false, o.valor === elegido);
            lista.add(opcion);
        });
        if (coinciden.length === 1) {
            lista.selectedIndex = 0;
            elegido = coinciden[0].valor;
        } else if (!coinciden.some(function (o) { return o.valor === elegido; })) {
            lista.selectedIndex = -1;
        }
        resultado.hidden = false;
        resultado.textContent = coinciden.length === 0
            ? 'Ninguna persona sin usuario coincide con la búsqueda.'
            : coinciden.length + ' persona(s) sin usuario.';
    }

    lista.addEventListener('change', function () { elegido = lista.value; });
    buscador.addEventListener('input', pintar);
    buscador.hidden = false;
    lista.size = 6;
    pintar();
})();