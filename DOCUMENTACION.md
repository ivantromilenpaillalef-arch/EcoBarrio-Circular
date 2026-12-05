# Documentación técnica y guía de defensa — EcoBarrio Circular

Este documento es material de apoyo al informe, no sustituye las pruebas ni la reflexión personal. Se basa en el caso y las decisiones de alcance acordadas.

## Modelo y justificación

| Tabla | Responsabilidad |
|---|---|
| tipo_socio | Catálogo de vecinos, comercios y juntas vecinales (tercer tipo inferido del contexto). |
| socio | Datos de contacto, RUT único y saldo de puntos. |
| monitor | Personal que registra entregas; asociación con usuario del motor. |
| tipo_acopio | Catálogo de tres niveles. |
| punto_acopio | Sede, centros y puntos limpios; FK opcional a su nodo padre. |
| categoria_material | Categorías de residuos. |
| material | Catálogo con puntos/kg, precio de referencia y ficha técnica JSON. |
| campana | Campañas de emergencia, descripción y vigencia. |
| entrega | Cabecera: quién, cuándo, dónde, monitor y campaña opcional. |
| detalle_entrega | Material, peso y tasa de puntos aplicada históricamente. |
| alerta_entrega | Evidencia única por entrega cuyo peso supera 50 kg. |
| planta_recicladora | Datos de plantas compradoras. |
| orden_despacho | Cabecera de venta, destino, fecha de retiro y monto. |
| detalle_despacho | Materiales, kilos y precio/kg histórico de la venta. |

Cada tabla tiene `id_...` INT, PK y `AUTO_INCREMENT` en MySQL, y `activo` TINYINT (0/1) con DEFAULT 1. Las FK usan RESTRICT: no eliminan ni modifican IDs en cascada. Los IDs son únicos dentro de su tabla; el motor puede dejar saltos después de rollbacks. El RUT impide el doble registro incluso para un socio inactivo. Un socio inactivo se reactiva, no se duplica. Los catálogos y datos históricos se mantienen separados.

### Cardinalidades

- tipo_socio 1 : 0..N socio.
- tipo_acopio 1 : 0..N punto_acopio.
- punto_acopio padre 0..1 por hijo; cada padre 0..N hijos. Única raíz; los zonales dependen de ella y los barriales de zonales.
- categoria_material 1 : 0..N material.
- socio, monitor y punto_acopio: cada uno 1 : 0..N entrega; cada entrega tiene uno de cada uno.
- campana 0..1 por entrega; una campaña puede tener 0..N entregas.
- entrega y material 1 : 0..N detalle_entrega (resuelve N:M); cada entrega completa requiere al menos un detalle. Cabecera y detalle se registran en una transacción.
- entrega 1 : 0..1 alerta_entrega; FK única impide alerta duplicada.
- planta_recicladora 1 : 0..N orden_despacho.
- orden_despacho y material 1 : 0..N detalle_despacho (resuelve N:M); cada orden completa requiere al menos un detalle.

## Normalización hasta 3FN

Ejemplo de una planilla original: `(entrega, fecha, rut, nombre_socio, punto, monitor, lista_materiales, lista_pesos, lista_puntajes)`.

**1FN:** convertir grupos de materiales en filas individuales (una fila por entrega/material), no listas separadas por comas. La ficha técnica variable JSON es una excepción intencional solicitada por el caso; los datos relacionales principales se conservan en columnas y las fichas contienen propiedades de un solo material, no listas de entregas ni socios.

**2FN:** en una representación de detalle cuya clave natural es `(id_entrega, id_material)`, fecha, socio, monitor y acopio dependen solo de id_entrega; nombre de material depende solo de id_material. Se separan cabecera y catálogos. El detalle mantiene la clave surrogate autoincremental y UNIQUE de la combinación natural. El peso y la tasa realmente aplicada dependen de la ocurrencia de entrega/material. Se aplica el mismo principio a orden y detalle de despacho.

**3FN:** eliminar dependencias transitivas: `id_entrega -> id_socio -> nombre/contacto`; `id_material -> id_categoria_material -> nombre_categoria`; `id_punto_acopio -> id_tipo_acopio -> nombre_tipo`; `id_orden_despacho -> id_planta_recicladora -> datos_planta`. Los datos de descripción se almacenan en su propia tabla y se recuperan con JOIN. Las tasas/precios aplicados son hechos históricos de la operación, no copias del valor vigente que deban actualizarse cuando cambie el catálogo.

**Redundancia controlada:** el modelo de hechos y catálogos se organiza según 3FN. En la implementación se mantienen tres valores agregados por razones operativas: `saldo_puntos` (exigido), `monto_total` (exigido) y `peso_total_kg` (decisión para facilitar alertas y actualización concurrente). Estos son datos derivados almacenados, no se presenta el diseño como libre de toda redundancia. Los triggers actualizan las diferencias en la misma transacción y las consultas Q11–Q13 verifican consistencia. El administrador no debe editarlos directamente. El subtotal y los puntos de cada detalle se calculan al consultar.

## Triggers y procesos

| Grupo | Comportamiento |
|---|---|
| Socios | Canonicalizar RUT, verificar formato, impedir duplicidad por UNIQUE e inicializar saldo. |
| Acopio | Validar niveles y padre, impedir otra sede central con código único, bloquear cambios de estructura histórica. |
| Entrega | Validar socio y monitor activos, punto barrial y vigencia de campaña; mantener la cabecera histórica. |
| Detalle entrega | Guardar puntos/kg vigentes; aplicar diferencias al insertar/editar/desactivar; alerta única por entrega. |
| Orden y detalle despacho | Validar planta/material; mantener precio histórico y monto al modificar detalles. |
| Borrado | Impedir eliminación física de entregas, despachos, detalles y alertas; usar activo. |

La alerta registra fecha, peso inicial que superó el umbral y máximo observado. Si una corrección reduce el peso a 50 o menos, la alerta permanece histórica (`activo=0`); si vuelve a superar 50, se reactiva sin duplicarse. La alerta es para revisión y no prueba un uso indebido.

## Manual de consultas y resultados previstos

| ID | Técnica | Para qué sirve | Resultado ilustrativo esperado con los datos iniciales |
|---|---|---|---|
| Q01 | WITH RECURSIVE | Visualizar estructura de acopio. | 1 sede, 2 centros zonales y 3 puntos barriales. |
| Q02 | JSON_EXTRACT | Consultar características variables. | PET y batería/voltaje en electrónicos; NULL en campos ausentes. |
| Q03 | INNER JOIN | Detallar entregas, materiales y puntos. | 8 filas de detalle; no repetir cabeceras como entregas distintas. |
| Q04 | LEFT JOIN, COUNT, SUM | Socios con y sin aportes. | Pedro 105 kg, Comercio 115 kg, Junta 75 kg, Ana 0 kg. |
| Q05 | JOIN | Consultar alertas históricas y vigentes. | 3 alertas: entregas 3, 4, 6. |
| Q06 | SUM, COUNT, GROUP BY, HAVING | Acumulado diario superior a 50 kg por socio, toda la red. | 4 filas: Pedro 55, Comercio 55, Junta 75 (03/12); Comercio 60 (04/12). |
| Q07 | SUM, AVG, MIN, MAX | Kilos recibidos por categoría. | PET 75 kg; vidrio 70; metales 110; cartón 35; electrónicos 5; total 295 kg. |
| Q08 | LEFT JOIN, SUM | Montos por planta. | $21.000, $41.000 y $23.500; total $85.500. |
| Q09 | JOIN, ROUND | Detalle y precios efectivamente pactados. | 6 líneas de venta. |
| Q10 | COUNT DISTINCT, SUM | Evaluar campaña y participación. | Campaña 1: 130 kg, 2 socios, 2 puntos. Las otras, 0. |
| Q11 | JOIN, SUM | Conciliar saldo de puntos. | Pedro 655; Comercio 705; Junta 190; Ana 0. Diferencia 0. |
| Q12 | LEFT JOIN, HAVING | Conciliar peso de cabecera y detalles activos. | Cero filas (sin diferencias). |
| Q13 | LEFT JOIN, HAVING | Conciliar monto de cabecera y detalles activos. | Cero filas (sin diferencias). |

Los resultados son cálculos esperados, no ejecución certificada. Usar las consultas reales de `05_Consultas.sql` y las capturas de Workbench como evidencia. La información de peso es material recibido, no necesariamente valorizado; no se infiere CO2 evitado ni impacto que los datos no midan.

## Seguridad DCL

Administrador: privilegios totales sobre el esquema, no sobre todo el servidor. Monitor: consultar catálogos y vistas de identificación mínima; INSERT sobre columnas operativas de entrega y detalle, sin UPDATE/DELETE ni acceso a contacto/dirección completos. Los triggers operan con privilegios de su definidor. La auditoría general de cambios no se implementa. Se bloquea o revoca la cuenta del monitor al desvincularse, además de desactivar su registro. La creación de roles no equivale a crear una cuenta; `08_Cuentas_Demo_Optativo.sql` permite verificar con dos cuentas distintas.

## VCM y contingencia

La solución busca reconocer los aportes de vecinos y recicladores, evitar pérdidas de incentivos por errores de cálculo y generar información transparente sobre kilos recibidos y despachos. Los permisos diferenciados reducen la exposición de datos personales. La información histórica permite rendición de cuentas ante directiva y organismos externos sin afirmar que todas las toneladas recibidas fueron efectivamente valorizadas.

Campaña extraordinaria: se registra su nombre, objetivo y fechas. Una entrega puede asociarse explícitamente a una sola campaña vigente; `NULL` indica entrega habitual. Se conserva el historial después del término. Q10 muestra kilos, socios y puntos de acopio con entregas; no se planifican puntos participantes sin aportes. No se alteran las reglas de puntos y alertas en campañas.

Retroalimentación real: el docente aclaró que los triggers pueden implementarse en MySQL u Oracle y autorizó usar exclusivamente MySQL. Se adoptó MySQL para implementación y se mantuvo Data Modeler para diseño. Las convenciones de ID autoincremental y activo se incorporaron desde el inicio. En el informe, añadir la evidencia real de la comunicación docente sin exponer datos personales innecesarios.

Proyecciones: capacidad física de almacenamiento, control de stock y traslados en tránsito, compatibilidad planta-material, login de socios, canjes, auditoría general e integración con pesaje. Se documentan como riesgos/mejoras futuras, no como funcionalidades implementadas. La consulta de kilos diarios sí se incorpora como uso complementario de JOIN y funciones de agregación, sin tablas adicionales.

Reflexión a completar por el equipo tras las pruebas: explicar cómo se identificaron las reglas, cómo se resolvió la relación recursiva, qué dificultades aparecieron al probar los triggers y qué mejoras se priorizarían en una implementación real.
