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