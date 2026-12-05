-- Manual de consultas | Ejecutar tras datos de prueba.
USE ecobarrio_circular;
-- Q01. CTE recursiva: jerarquia completa, incluido historial de nodos inactivos.
WITH RECURSIVE red AS (
    SELECT p.id_punto_acopio,p.id_punto_padre,p.codigo,p.nombre,p.activo,1 AS nivel,
           CAST(p.nombre AS CHAR(600)) AS ruta
    FROM punto_acopio p WHERE p.id_punto_padre IS NULL
    UNION ALL
    SELECT h.id_punto_acopio,h.id_punto_padre,h.codigo,h.nombre,h.activo,r.nivel+1,
           CONCAT(r.ruta,' > ',h.nombre)
    FROM punto_acopio h JOIN red r ON h.id_punto_padre=r.id_punto_acopio
)
SELECT r.nivel,r.codigo,r.ruta,r.activo,t.nombre AS tipo
FROM red r JOIN punto_acopio p USING(id_punto_acopio)
JOIN tipo_acopio t USING(id_tipo_acopio) ORDER BY r.ruta;
-- Q02. JSON: extraer caracteristicas flexibles de materiales.
SELECT nombre, JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica,'$.polimero')) AS polimero,
       JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica,'$.bateria')) AS bateria,
       JSON_EXTRACT(ficha_tecnica,'$.voltaje') AS voltaje,ficha_tecnica
FROM material WHERE activo=1;
-- Q03. INNER JOIN: detalle de recepciones validas y puntos historicos.
SELECT e.id_entrega,e.fecha_hora_entrega,s.nombre AS socio, p.nombre AS punto_limpio,
       mo.nombre AS monitor,m.nombre AS material,d.peso_kg,d.puntos_kg_aplicados,
       d.peso_kg*d.puntos_kg_aplicados AS puntos_generados
FROM entrega e JOIN socio s USING(id_socio) JOIN monitor mo USING(id_monitor)
JOIN punto_acopio p USING(id_punto_acopio) JOIN detalle_entrega d USING(id_entrega)
JOIN material m USING(id_material)
WHERE e.activo=1 AND d.activo=1 ORDER BY e.id_entrega,d.id_detalle_entrega;
-- Q04. LEFT JOIN: socios sin entregas incluidos; no filtrar el lado derecho en WHERE.
SELECT s.id_socio,s.nombre,COUNT(e.id_entrega) AS entregas,
       COALESCE(SUM(e.peso_total_kg),0) AS kilos,s.saldo_puntos
FROM socio s LEFT JOIN entrega e ON e.id_socio=s.id_socio AND e.activo=1 AND e.peso_total_kg>0
GROUP BY s.id_socio,s.nombre,s.saldo_puntos ORDER BY s.id_socio;
-- Q05. Reporte obligatorio: alerta automatica, estado actual y evidencia historica.
SELECT a.id_alerta_entrega,e.id_entrega,s.nombre,e.fecha_hora_entrega,
       a.fecha_alerta,a.peso_detectado_kg,a.peso_maximo_kg,e.peso_total_kg AS peso_actual,a.activo AS alerta_vigente
FROM alerta_entrega a JOIN entrega e USING(id_entrega) JOIN socio s USING(id_socio)
ORDER BY a.id_alerta_entrega;
-- Q06. Reporte complementario diario en toda la red: no bloquea ni sanciona.
SELECT s.id_socio,s.nombre,DATE(e.fecha_hora_entrega) AS dia,COUNT(*) AS entregas,
       COUNT(DISTINCT e.id_punto_acopio) AS puntos_visitados,SUM(e.peso_total_kg) AS total_kg
FROM entrega e JOIN socio s USING(id_socio)
WHERE e.activo=1 AND e.peso_total_kg>0
GROUP BY s.id_socio,s.nombre,DATE(e.fecha_hora_entrega)
HAVING SUM(e.peso_total_kg)>50 ORDER BY dia,s.id_socio;
-- Q07. Impacto: kilogramos recibidos por categoria; no afirmar kg valorizados.
SELECT c.nombre AS categoria,COUNT(DISTINCT e.id_entrega) AS entregas,
       SUM(d.peso_kg) AS kg_recibidos,AVG(d.peso_kg) AS media_kg_por_detalle,
       MAX(d.peso_kg) AS max_kg_por_detalle,MIN(d.peso_kg) AS min_kg_por_detalle
FROM detalle_entrega d JOIN entrega e USING(id_entrega) JOIN material m USING(id_material)
JOIN categoria_material c USING(id_categoria_material)
WHERE d.activo=1 AND e.activo=1 GROUP BY c.id_categoria_material,c.nombre ORDER BY kg_recibidos DESC;
-- Q08. Ventas: montos por planta, sin repetir el total de una orden al unir detalles.
SELECT p.id_planta_recicladora,p.nombre,COUNT(o.id_orden_despacho) AS ordenes,
       COALESCE(SUM(o.monto_total),0) AS ingresos_registrados
FROM planta_recicladora p LEFT JOIN orden_despacho o ON o.id_planta_recicladora=p.id_planta_recicladora AND o.activo=1
GROUP BY p.id_planta_recicladora,p.nombre ORDER BY ingresos_registrados DESC;
-- Q09. Detalle de ventas y precio historico aplicado.
SELECT o.id_orden_despacho,p.nombre AS planta,o.fecha_retiro,m.nombre AS material,d.peso_kg,
       d.precio_kg_aplicado,ROUND(d.peso_kg*d.precio_kg_aplicado,2) AS subtotal
FROM orden_despacho o JOIN planta_recicladora p USING(id_planta_recicladora)
JOIN detalle_despacho d USING(id_orden_despacho) JOIN material m USING(id_material)
WHERE o.activo=1 AND d.activo=1 ORDER BY o.id_orden_despacho,d.id_detalle_despacho;
-- Q10. Campanas: participantes y kilos, incluso campanas sin aportes.
SELECT c.id_campana,c.nombre,c.activo,COUNT(e.id_entrega) AS entregas,
       COUNT(DISTINCT e.id_socio) AS socios,COUNT(DISTINCT e.id_punto_acopio) AS puntos,
       COALESCE(SUM(e.peso_total_kg),0) AS kg_recibidos
FROM campana c LEFT JOIN entrega e ON e.id_campana=c.id_campana AND e.activo=1 AND e.peso_total_kg>0
GROUP BY c.id_campana,c.nombre,c.activo ORDER BY c.id_campana;
-- Q11. Conciliacion de puntos. Diferencia esperada 0 para todos los socios.
SELECT s.id_socio,s.nombre,s.saldo_puntos,COALESCE(x.calculado,0) AS puntos_por_detalles,
       s.saldo_puntos-COALESCE(x.calculado,0) AS diferencia
FROM socio s LEFT JOIN (
    SELECT e.id_socio,SUM(d.peso_kg*d.puntos_kg_aplicados) AS calculado
    FROM entrega e JOIN detalle_entrega d USING(id_entrega)
    WHERE e.activo=1 AND d.activo=1 GROUP BY e.id_socio
) x ON x.id_socio=s.id_socio ORDER BY s.id_socio;
-- Q12. Conciliacion de peso: deben aparecer cero filas.
SELECT e.id_entrega,e.peso_total_kg,COALESCE(SUM(CASE WHEN d.activo=1 THEN d.peso_kg ELSE 0 END),0) AS calculado
FROM entrega e LEFT JOIN detalle_entrega d USING(id_entrega)
GROUP BY e.id_entrega,e.peso_total_kg HAVING e.peso_total_kg<>calculado;
-- Q13. Conciliacion de monto: deben aparecer cero filas.
SELECT o.id_orden_despacho,o.monto_total,COALESCE(SUM(CASE WHEN d.activo=1 THEN ROUND(d.peso_kg*d.precio_kg_aplicado,2) ELSE 0 END),0) AS calculado
FROM orden_despacho o LEFT JOIN detalle_despacho d USING(id_orden_despacho)
GROUP BY o.id_orden_despacho,o.monto_total HAVING o.monto_total<>calculado;
