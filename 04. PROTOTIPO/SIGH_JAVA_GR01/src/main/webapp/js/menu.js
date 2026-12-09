// Menú dinámico: abre/cierra desplegables con clic o teclado.
(function () {
    var items = Array.prototype.slice.call(document.querySelectorAll('.menu-sigh .menu-item'));
    if (!items.length) { return; }

    function cerrarTodos(excepto) {
        items.forEach(function (item) {
            if (item !== excepto) {
                item.classList.remove('abierto');
                item.querySelector('.menu-boton').setAttribute('aria-expanded', 'false');
            }
        });
    }

    items.forEach(function (item, i) {
        var boton = item.querySelector('.menu-boton');
        boton.addEventListener('click', function () {
            var abrir = !item.classList.contains('abierto');
            cerrarTodos(item);
            item.classList.toggle('abierto', abrir);
            boton.setAttribute('aria-expanded', abrir ? 'true' : 'false');
        });
        boton.addEventListener('keydown', function (e) {
            var salto = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
            if (salto) {
                e.preventDefault();
                items[(i + salto + items.length) % items.length].querySelector('.menu-boton').focus();
            }
        });
    });

    document.addEventListener('click', function (e) {
        if (!e.target.closest('.menu-item')) { cerrarTodos(null); }
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') { cerrarTodos(null); }
    });

    var acerca = document.getElementById('menu-acerca');
    var dialogo = document.getElementById('dialogo-acerca');
    if (acerca && dialogo && dialogo.showModal) {
        acerca.addEventListener('click', function () { cerrarTodos(null); dialogo.showModal(); });
    }
})();