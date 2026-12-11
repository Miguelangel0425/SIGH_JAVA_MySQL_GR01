// Documento del paciente: cédula con módulo 10, pasaporte/refugiado alfanumérico, provisional sin número.
(function () {
    var tipo = document.getElementById('tipoDoc');
    var doc = document.getElementById('numDoc');
    var etiqueta = document.getElementById('etiqueta-doc');
    if (!tipo || !doc) { return; }

    function cedulaValida(c) {
        if (!/^[0-9]{10}$/.test(c)) { return false; }
        var provincia = parseInt(c.slice(0, 2), 10);
        if ((provincia < 1 || provincia > 24) && provincia !== 30) { return false; }
        if (parseInt(c[2], 10) >= 6) { return false; }
        var suma = 0;
        for (var i = 0; i < 9; i++) {
            var v = parseInt(c[i], 10) * (i % 2 === 0 ? 2 : 1);
            suma += v > 9 ? v - 9 : v;
        }
        return (10 - (suma % 10)) % 10 === parseInt(c[9], 10);
    }

    function validar() {
        var mensaje = '';
        if (tipo.value === 'C' && doc.value !== '' && !cedulaValida(doc.value)) {
            mensaje = 'Cédula no válida (verificación módulo 10).';
        }
        doc.setCustomValidity(mensaje);
    }

    function ajustar(limpiar) {
        var t = tipo.value;
        etiqueta.textContent = t === 'C' ? 'Número de cédula' : t === 'P' ? 'Número de pasaporte'
            : t === 'R' ? 'Número de documento de refugiado' : 'Número de documento (opcional)';
        doc.maxLength = t === 'C' ? 10 : 20;
        doc.pattern = t === 'C' ? '[0-9]{10}' : '[A-Za-z0-9]{1,20}';
        doc.inputMode = t === 'C' ? 'numeric' : 'text';
        doc.required = t !== 'X';
        if (limpiar && t === 'X') { doc.value = ''; }
        validar();
    }

    tipo.addEventListener('change', function () { ajustar(true); });
    doc.addEventListener('input', validar);
    ajustar(false);
})();