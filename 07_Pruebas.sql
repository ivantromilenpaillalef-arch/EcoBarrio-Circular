-- Pruebas no destructivas (ROLLBACK). Ejecutar luego de datos y consultas.
-- Los resultados son esperados, no capturas de ejecucion real.
USE ecobarrio_circular;
SELECT id_socio,nombre,saldo_puntos FROM socio ORDER BY id_socio;
-- Esperado: Pedro 655; Comercio 705; Junta 190; Ana 0.
SELECT id_entrega,peso_total_kg FROM entrega ORDER BY id_entrega;
-- Esperado: 45,10,55,75,50,60 kg.
SELECT id_entrega,peso_detectado_kg,peso_maximo_kg,activo FROM alerta_entrega ORDER BY id_entrega;
-- Esperado: entrega 3 (55,55,1), 4 (70,75,1), 6 (60,60,1).
SELECT id_orden_despacho,monto_total FROM orden_despacho ORDER BY id_orden_despacho;
-- Esperado: 21000,41000,23500.
-- T01. Cambiar catalogo no afecta puntos ni precios historicos.
START TRANSACTION;
UPDATE material SET puntos_kg=8,precio_referencia_kg=500 WHERE id_material=1;
SELECT puntos_kg_aplicados FROM detalle_entrega WHERE id_entrega=1 AND id_material=1;
SELECT saldo_puntos FROM socio WHERE id_socio=1; -- 655
SELECT precio_kg_aplicado FROM detalle_despacho WHERE id_orden_despacho=1 AND id_material=1; -- 300
ROLLBACK;
-- T02. Correccion administrativa de peso: entrega 3 de 55 a 35, alerta queda historica.
START TRANSACTION;
UPDATE detalle_entrega SET peso_kg=10 WHERE id_entrega=3 AND id_material=1;
SELECT peso_total_kg FROM entrega WHERE id_entrega=3; -- 35
SELECT saldo_puntos FROM socio WHERE id_socio=2; -- 605
SELECT activo,peso_detectado_kg,peso_maximo_kg FROM alerta_entrega WHERE id_entrega=3; -- 0,55,55
ROLLBACK;
-- T03. Borrado logico de detalle: conservar fila y ajustar saldo y peso.
START TRANSACTION;
UPDATE detalle_entrega SET activo=0 WHERE id_entrega=1 AND id_material=1;
SELECT peso_total_kg FROM entrega WHERE id_entrega=1; -- 0
SELECT saldo_puntos FROM socio WHERE id_socio=1; -- 430
UPDATE detalle_entrega SET activo=1 WHERE id_entrega=1 AND id_material=1;
SELECT saldo_puntos FROM socio WHERE id_socio=1; -- 655
ROLLBACK;
-- T04. Corregir despacho: recalcular monto sin cambiar precio aplicado.
START TRANSACTION;
UPDATE detalle_despacho SET peso_kg=10 WHERE id_orden_despacho=1 AND id_material=4;
SELECT monto_total FROM orden_despacho WHERE id_orden_despacho=1; -- 19500
ROLLBACK;
-- T05. Pruebas de rechazo: ejecutar UNA linea por vez, no el bloque entero.
-- INSERT INTO socio(id_tipo_socio,rut,nombre,telefono,direccion) VALUES(1,'123456785','Duplicado','000','Ejemplo'); -- UNIQUE
-- INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES(3,1,'INVALIDO','Nodo incorrecto','Ejemplo'); -- barrial no puede depender de central
-- INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES(1,NULL,'CENTRAL','Otra central','Ejemplo'); -- UNIQUE
-- INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio) VALUES(1,1,1); -- debe ser barrial
-- INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,id_campana,fecha_hora_entrega) VALUES(1,1,4,1,'2027-01-01 09:00:00'); -- fuera de campana
-- UPDATE detalle_entrega SET peso_kg=-1 WHERE id_entrega=1 AND id_material=1; -- CHECK
-- DELETE FROM detalle_entrega WHERE id_entrega=1; -- borrado fisico prohibido
-- UPDATE entrega SET activo=0 WHERE id_entrega=1; -- desactivar detalles primero
-- T06. Probar procedimientos de anulacion solo sobre un registro adicional de prueba:
-- CALL sp_anular_entrega(id); -- confirma internamente (COMMIT)
-- CALL sp_anular_despacho(id); -- confirma internamente (COMMIT)
