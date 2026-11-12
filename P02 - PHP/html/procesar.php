<?php
// Recoger los datos enviados mediante POST
$nombre        = $_POST["nombre"] ?? "";
$correo        = $_POST["correo"] ?? "";
$actividad     = $_POST["actividad"] ?? "";
$turno         = $_POST["turno"] ?? "";
$observaciones = trim($_POST["observaciones"] ?? "");

// Las casillas marcadas llegan como un array; si no se marca ninguna, no llega nada
$material = $_POST["material"] ?? [];

// Evitar insertar directamente datos del usuario en el HTML
function limpiar($dato) {
    return htmlspecialchars($dato, ENT_QUOTES, "UTF-8");
}

// Mostrar un número como precio en euros (ej: 36,50 €)
function euros($cantidad) {
    return number_format($cantidad, 2, ",", ".") . " €";
}

// Traducir el código de la actividad a un texto descriptivo
$actividades = [
    "robotica"       => "Robótica",
    "videojuegos"    => "Desarrollo de videojuegos",
    "ciberseguridad" => "Ciberseguridad",
    "3d"             => "Diseño e impresión 3D"
];

$nombreActividad = $actividades[$actividad] ?? "No especificada";

// Traducir el turno a un texto descriptivo
$turnos = [
    "manana" => "Mañana",
    "tarde"  => "Tarde"
];

$nombreTurno = $turnos[$turno] ?? "No especificado";

// Catálogo de materiales con su nombre y precio.
// Los precios se guardan en el servidor para que el usuario no pueda modificarlos.
$catalogo = [
    "portatil"    => ["nombre" => "Ordenador portátil",    "precio" => 25.00],
    "auriculares" => ["nombre" => "Auriculares",           "precio" => 8.50],
    "escritura"   => ["nombre" => "Material de escritura", "precio" => 3.00]
];

// Recorrer los materiales marcados, quedarnos solo con los válidos y sumar el total
$materialesElegidos = [];
$total = 0;

if (is_array($material)) {
    foreach ($material as $clave) {
        if (isset($catalogo[$clave])) {
            $materialesElegidos[] = $catalogo[$clave];
            $total += $catalogo[$clave]["precio"];
        }
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Resumen de la inscripción</title>
    <link rel="stylesheet" href="estilos.css">
</head>

<body>

    <div class="contenedor">

        <h1>Inscripción realizada</h1>

        <p class="descripcion">
            Este es el resumen de los datos de tu inscripción.
        </p>

        <div class="resultado">

            <div class="dato">
                <span class="etiqueta">Nombre y apellidos:</span>
                <span><?= limpiar($nombre) ?></span>
            </div>

            <div class="dato">
                <span class="etiqueta">Correo electrónico:</span>
                <span><?= limpiar($correo) ?></span>
            </div>

            <div class="dato">
                <span class="etiqueta">Actividad:</span>
                <span><?= limpiar($nombreActividad) ?></span>
            </div>

            <div class="dato">
                <span class="etiqueta">Turno:</span>
                <span><?= limpiar($nombreTurno) ?></span>
            </div>

            <div class="dato">
                <span class="etiqueta">Material necesario:</span>

                <?php if (empty($materialesElegidos)): ?>
                    <!-- Extra 1: mensaje si no se ha seleccionado ningún material -->
                    <span>Sin material adicional</span>
                <?php else: ?>
                    <!-- Extra 2: materiales con su precio y el total -->
                    <ul class="lista-material">
                        <?php foreach ($materialesElegidos as $m): ?>
                            <li>
                                <span><?= limpiar($m["nombre"]) ?></span>
                                <span><?= euros($m["precio"]) ?></span>
                            </li>
                        <?php endforeach; ?>
                        <li class="total">
                            <span>Total</span>
                            <span><?= euros($total) ?></span>
                        </li>
                    </ul>
                <?php endif; ?>
            </div>

            <?php if ($observaciones !== ""): ?>
                <!-- Extra 3: solo se muestra si el usuario escribió observaciones -->
                <div class="dato">
                    <span class="etiqueta">Observaciones:</span>
                    <span><?= nl2br(limpiar($observaciones)) ?></span>
                </div>
            <?php endif; ?>

        </div>

        <div class="botones">
            <a href="index.html" class="boton-enlace">
                Volver al formulario
            </a>
        </div>

        <p class="nota">
            Esta página se ha generado en el servidor mediante PHP.
        </p>

    </div>

</body>
</html>
