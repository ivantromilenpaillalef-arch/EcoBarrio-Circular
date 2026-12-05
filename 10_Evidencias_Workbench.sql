-- Ejecutar por bloques (seleccion + rayo) para capturas reales.
USE ecobarrio_circular;
-- E01 Motor y estructura
SELECT VERSION() AS version_mysql, DATABASE() AS esquema;
SELECT table_name AS tabla FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE' ORDER BY table_name;
-- E02 PK autoincremental y activo
SELECT table_name,column_name,column_key,extra,column_default FROM information_schema.columns WHERE table_schema=DATABASE() AND (extra LIKE '%auto_increment%' OR column_name='activo') ORDER BY table_name,ordinal_position;
-- E03 Trigger puntos verdes
SELECT s.id_socio,s.nombre,s.saldo_puntos FROM socio s ORDER BY id_socio;
-- E04 Alertas y caso exacto de 50 kg
SELECT e.id_entrega,e.peso_total_kg,a.id_alerta_entrega,a.peso_detectado_kg,a.peso_maximo_kg FROM entrega e LEFT JOIN alerta_entrega a USING(id_entrega) ORDER BY e.id_entrega;
-- E05 JSON
SELECT nombre,JSON_PRETTY(ficha_tecnica) AS ficha FROM material ORDER BY id_material;
-- E06 Jerarquia recursiva
WITH RECURSIVE red AS (SELECT id_punto_acopio,nombre,1 AS nivel,CAST(nombre AS CHAR(600)) AS ruta FROM punto_acopio WHERE id_punto_padre IS NULL UNION ALL SELECT p.id_punto_acopio,p.nombre,r.nivel+1,CONCAT(r.ruta,' > ',p.nombre) FROM punto_acopio p JOIN red r ON p.id_punto_padre=r.id_punto_acopio) SELECT nivel,ruta FROM red ORDER BY ruta;
-- E07 Reporte diario de kilos por socio
SELECT s.nombre,DATE(e.fecha_hora_entrega) AS dia,COUNT(*) AS entregas,COUNT(DISTINCT e.id_punto_acopio) AS puntos_visitados,SUM(e.peso_total_kg) AS total_kg FROM entrega e JOIN socio s USING(id_socio) WHERE e.activo=1 AND e.peso_total_kg>0 GROUP BY s.id_socio,s.nombre,DATE(e.fecha_hora_entrega) HAVING SUM(e.peso_total_kg)>50;
-- E08 Ventas y montos
SELECT o.id_orden_despacho,p.nombre AS planta,o.fecha_retiro,o.monto_total FROM orden_despacho o JOIN planta_recicladora p USING(id_planta_recicladora) ORDER BY o.id_orden_despacho;
-- E09 Campanas
SELECT c.nombre,COUNT(e.id_entrega) AS entregas,COUNT(DISTINCT e.id_socio) AS socios,COALESCE(SUM(e.peso_total_kg),0) AS kilos FROM campana c LEFT JOIN entrega e ON c.id_campana=e.id_campana AND e.activo=1 AND e.peso_total_kg>0 GROUP BY c.id_campana,c.nombre ORDER BY c.id_campana;
-- E10 Triggers creados
SELECT trigger_name,event_manipulation,event_object_table,action_timing FROM information_schema.triggers WHERE trigger_schema=DATABASE() ORDER BY event_object_table,trigger_name;
-- E11 Roles y permisos
SHOW GRANTS FOR 'administrador_cooperativa';
SHOW GRANTS FOR 'monitor_terreno';
-- E12 Consultas Q11-Q13 de conciliacion: ejecutar desde 05_Consultas.sql.
