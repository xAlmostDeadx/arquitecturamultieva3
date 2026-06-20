<?php
// ====================================================================
// EVALUACIÓN SUMATIVA N°2 - ARQUITECTURA MULTI CLOUD (INACAP)
// CASO 4: "TUCRÉDITO" (FINTECH)
// ARCHIVO DE CONEXIÓN Y PROCESAMIENTO DE SIMULACIÓN
// ====================================================================

// 1. CONFIGURACIÓN DE CONEXIÓN (AppServ usa 'root' y la clave que tú le pusiste al instalar)
$host = "localhost";
$dbname = "tu_credito_db";
$username = "root";
$password = "12345678"; // <-- CAMBIA ESTO por la clave de tu MySQL de AppServ

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    die("Error de conexión al motor financiero (Azure): " . $e->getMessage());
}

// 2. CAPTURA Y VALIDACIÓN DE DATOS DEL FORMULARIO HTML
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $tipo_credito = $_POST['tipo_credito'] ?? '';
    $monto = floatval($_POST['monto'] ?? 0);
    $plazo_meses = intval($_POST['plazo'] ?? 0);

    // 3. CONSULTA SQL CON FILTRADO SEGURO
    $sql = "SELECT i.nombre AS banco, o.tasa_interes_anual, o.cae 
            FROM ofertas_tasas o
            JOIN instituciones_financieras i ON o.institucion_id = i.id
            JOIN tipos_credito t ON o.tipo_credito_id = t.id
            WHERE t.codigo = :tipo AND o.plazo_meses = :plazo AND i.activo = 1
            ORDER BY o.cae ASC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute(['tipo' => $tipo_credito, 'plazo' => $plazo_meses]);
    $resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Registrar la auditoría en la tabla simulaciones
    $sql_audit = "INSERT INTO simulaciones (tipo_credito_id, monto_solicitado, plazo_seleccionado) 
                  VALUES ((SELECT id FROM tipos_credito WHERE codigo = :tipo LIMIT 1), :monto, :plazo)";
    $stmt_audit = $pdo->prepare($sql_audit);
    $stmt_audit->execute(['tipo' => $tipo_credito, 'monto' => $monto, 'plazo' => $plazo_meses]);
} else {
    header("Location: index.html");
    exit();
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TuCrédito - Resultados de Simulación</title>
    <style>
        :root {
            --primary-color: #0052cc;
            --secondary-color: #00875a;
            --dark-color: #172b4d;
            --light-bg: #f4f5f7;
            --white: #ffffff;
            --text-muted: #5e6c84;
        }

        body {
            background-color: var(--light-bg);
            color: var(--dark-color);
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            padding: 40px 20px;
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
            background: var(--white);
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        h2 { color: var(--primary-color); margin-bottom: 10px; }
        .meta-info { margin-bottom: 20px; color: var(--text-muted); font-size: 15px;}

        .alert-info {
            background-color: #deebff;
            border-left: 4px solid var(--primary-color);
            padding: 15px;
            margin-bottom: 25px;
            border-radius: 4px;
            font-size: 14px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 30px;
        }

        table th, table td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #dfe1e6;
        }

        table th { background-color: var(--dark-color); color: var(--white); }

        .badge-tasa {
            background-color: #e3f2fd;
            color: var(--primary-color);
            padding: 4px 8px;
            border-radius: 4px;
            font-weight: bold;
        }

        .badge-cae {
            background-color: #e6f4ea;
            color: var(--secondary-color);
            padding: 4px 8px;
            border-radius: 4px;
            font-weight: bold;
        }

        .btn-back {
            display: inline-block;
            background-color: var(--primary-color);
            color: var(--white);
            text-decoration: none;
            padding: 10px 20px;
            border-radius: 6px;
            font-weight: bold;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Resultados de tu Simulación</h2>
    <div class="meta-info">
        Tipo de Crédito: <strong><?php echo ucfirst(htmlspecialchars($tipo_credito)); ?></strong> | 
        Monto: <strong>$<?php echo number_format($monto, 0, ',', '.'); ?> CLP</strong> | 
        Plazo original enviado: <strong><?php echo htmlspecialchars($plazo_meses); ?> meses</strong>
    </div>

    <div class="alert-info">
        🔒 <strong>Aislamiento Multi-Cloud:</strong> Los datos de este formulario web provienen de la capa de distribución (AWS CloudFront), pero las tasas y registros expuestos abajo se han procesado de manera aislada en el nodo seguro de base de datos (Azure) bajo cumplimiento normativo estricto.
    </div>

    <?php foreach ($resultados as $row): ?>
                    <tr>
                        <td><strong><?php echo htmlspecialchars($row['banco']); ?></strong></td>
                        <td><span class="badge-tasa"><?php echo htmlspecialchars($row['tasa_interes_anual']); ?>%</span></td>
                        <td><span class="badge-cae"><?php echo htmlspecialchars($row['cae']); ?>%</span></td>
                    </tr>
                <?php endforeach; ?>
            </tbody>