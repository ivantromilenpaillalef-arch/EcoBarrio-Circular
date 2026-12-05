-- Pruebas automaticas de integridad. Ejecutar SOLO despues de instalar el conjunto inicial sin cambios.
-- No ejecutado en el entorno de generacion. Los resultados se producen en tu servidor MySQL.
-- Las mutaciones se revierten con ROLLBACK; los contadores AUTO_INCREMENT pueden dejar saltos.
USE ecobarrio_circular;
DROP PROCEDURE IF EXISTS eco_pruebas_temporal;
DROP PROCEDURE IF EXISTS eco_assert_temporal;
DELIMITER $$
CREATE PROCEDURE eco_assert_temporal(IN p_ok BOOLEAN, IN p_msg VARCHAR(128))
BEGIN
 IF p_ok IS NULL OR p_ok=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=p_msg; END IF;
 SELECT p_msg AS prueba, 'OK' AS resultado;
END$$
CREATE PROCEDURE eco_pruebas_temporal()
BEGIN
 DECLARE v_error INT DEFAULT 0;
 DECLARE v_msg VARCHAR(128);
 DECLARE v_nivel INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 CALL eco_assert_temporal((SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='ecobarrio_circular' AND table_type='BASE TABLE')=14,'14 tablas');
 CALL eco_assert_temporal((SELECT COUNT(*) FROM information_schema.referential_constraints WHERE constraint_schema='ecobarrio_circular')=14,'14 claves foraneas');
 CALL eco_assert_temporal((SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='ecobarrio_circular')=22,'22 triggers');
 CALL eco_assert_temporal((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema='ecobarrio_circular' AND extra LIKE '%auto_increment%')=14,'14 identificadores autoincrementales');
 CALL eco_assert_temporal((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema='ecobarrio_circular' AND column_name='activo' AND column_default='1')=14,'14 atributos activo');
 CALL eco_assert_temporal((SELECT GROUP_CONCAT(saldo_puntos ORDER BY id_socio) FROM socio)='655.00000,705.00000,190.00000,0.00000','Saldos historicos iniciales');
 CALL eco_assert_temporal((SELECT GROUP_CONCAT(peso_total_kg ORDER BY id_entrega) FROM entrega)='45.000,10.000,55.000,75.000,50.000,60.000','Pesos iniciales');
 CALL eco_assert_temporal((SELECT GROUP_CONCAT(id_entrega ORDER BY id_entrega) FROM alerta_entrega WHERE activo=1)='3,4,6','Alertas: solo 3,4,6; 50 kg no alerta');
 CALL eco_assert_temporal((SELECT peso_detectado_kg=70 AND peso_maximo_kg=75 FROM alerta_entrega WHERE id_entrega=4),'Alerta unica conserva primer peso y maximo');
 CALL eco_assert_temporal((SELECT SUM(peso_total_kg) FROM entrega WHERE activo=1)=295,'295 kg recibidos');
 CALL eco_assert_temporal((SELECT SUM(peso_total_kg) FROM entrega WHERE id_socio=1 AND DATE(fecha_hora_entrega)='2026-12-03')=55,'Reporte diario Pedro: 55 kg');
 CALL eco_assert_temporal((SELECT COUNT(DISTINCT id_punto_acopio) FROM entrega WHERE id_socio=1 AND DATE(fecha_hora_entrega)='2026-12-03')=2,'Pedro en dos puntos limpios');
 CALL eco_assert_temporal((SELECT SUM(peso_total_kg) FROM entrega WHERE id_campana=1)=130,'Campana: 130 kg');
 CALL eco_assert_temporal((SELECT COUNT(DISTINCT id_socio) FROM entrega WHERE id_campana=1)=2,'Campana: dos socios');
 CALL eco_assert_temporal((SELECT JSON_UNQUOTE(JSON_EXTRACT(ficha_tecnica,'$.polimero')) FROM material WHERE id_material=1)='PET','JSON de PET');
 CALL eco_assert_temporal((SELECT GROUP_CONCAT(monto_total ORDER BY id_orden_despacho) FROM orden_despacho)='21000.00,41000.00,23500.00','Montos de despacho');
 CALL eco_assert_temporal((SELECT SUM(monto_total) FROM orden_despacho)=85500,'Total ventas: 85500');
 WITH RECURSIVE red AS (SELECT id_punto_acopio,1 AS nivel FROM punto_acopio WHERE id_punto_padre IS NULL UNION ALL SELECT p.id_punto_acopio,r.nivel+1 FROM punto_acopio p JOIN red r ON p.id_punto_padre=r.id_punto_acopio) SELECT COUNT(*) INTO v_nivel FROM red;
 CALL eco_assert_temporal(v_nivel=6,'CTE alcanza los seis nodos');
 UPDATE material SET puntos_kg=8,precio_referencia_kg=500 WHERE id_material=1;
 CALL eco_assert_temporal((SELECT saldo_puntos FROM socio WHERE id_socio=1)=655 AND (SELECT puntos_kg_aplicados FROM detalle_entrega WHERE id_entrega=1 AND id_material=1)=5 AND (SELECT precio_kg_aplicado FROM detalle_despacho WHERE id_orden_despacho=1 AND id_material=1)=300,'Cambio catalogo no altera historial');
 UPDATE detalle_entrega SET peso_kg=10 WHERE id_entrega=3 AND id_material=1;
 CALL eco_assert_temporal((SELECT peso_total_kg FROM entrega WHERE id_entrega=3)=35 AND (SELECT saldo_puntos FROM socio WHERE id_socio=2)=605 AND (SELECT activo FROM alerta_entrega WHERE id_entrega=3)=0,'Correccion peso y saldo; alerta inactiva');
 UPDATE detalle_entrega SET peso_kg=30 WHERE id_entrega=3 AND id_material=1;
 CALL eco_assert_temporal((SELECT saldo_puntos FROM socio WHERE id_socio=2)=705 AND (SELECT COUNT(*) FROM alerta_entrega WHERE id_entrega=3 AND activo=1)=1,'Reactivacion de alerta sin duplicado');
 UPDATE detalle_entrega SET activo=0 WHERE id_entrega=1 AND id_material=1;
 CALL eco_assert_temporal((SELECT peso_total_kg FROM entrega WHERE id_entrega=1)=0 AND (SELECT saldo_puntos FROM socio WHERE id_socio=1)=430 AND (SELECT COUNT(*) FROM detalle_entrega WHERE id_entrega=1 AND activo=0)=1,'Borrado logico conserva registro y ajusta saldo');
 UPDATE detalle_entrega SET activo=1 WHERE id_entrega=1 AND id_material=1;
 CALL eco_assert_temporal((SELECT saldo_puntos FROM socio WHERE id_socio=1)=655,'Reactivar detalle mantiene tasa original');
 UPDATE detalle_despacho SET peso_kg=10 WHERE id_orden_despacho=1 AND id_material=4;
 CALL eco_assert_temporal((SELECT monto_total FROM orden_despacho WHERE id_orden_despacho=1)=19500,'Correccion recalcula monto');
 SET v_error=0;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION GET DIAGNOSTICS CONDITION 1 v_error = MYSQL_ERRNO;
  INSERT INTO socio(id_tipo_socio,rut,nombre,telefono,direccion) VALUES(1,'12.345.678-5','Duplicado','000','Ejemplo');
 END;
 CALL eco_assert_temporal(v_error=1062,'RUT duplicado rechazado');
 SET v_error=0;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION GET DIAGNOSTICS CONDITION 1 v_error = MYSQL_ERRNO;
  INSERT INTO punto_acopio(id_tipo_acopio,id_punto_padre,codigo,nombre,direccion) VALUES(3,1,'INVALIDO','Nodo incorrecto','Ejemplo');
 END;
 CALL eco_assert_temporal(v_error=1644,'Jerarquia invalida rechazada');
 SET v_error=0;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION GET DIAGNOSTICS CONDITION 1 v_error = MYSQL_ERRNO;
  INSERT INTO entrega(id_socio,id_monitor,id_punto_acopio,id_campana,fecha_hora_entrega) VALUES(1,1,4,1,'2027-01-01 09:00:00');
 END;
 CALL eco_assert_temporal(v_error=1644,'Campana fuera de vigencia rechazada');
 SET v_error=0;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION GET DIAGNOSTICS CONDITION 1 v_error = MYSQL_ERRNO;
  UPDATE detalle_entrega SET peso_kg=-1 WHERE id_entrega=1 AND id_material=1;
 END;
 CALL eco_assert_temporal(v_error=3819,'Peso negativo rechazado');
 SET v_error=0;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION GET DIAGNOSTICS CONDITION 1 v_error = MYSQL_ERRNO;
  DELETE FROM detalle_entrega WHERE id_entrega=1;
 END;
 CALL eco_assert_temporal(v_error=1644,'Borrado fisico rechazado');
 ROLLBACK;
 SELECT 'TODAS LAS PRUEBAS AUTOMATICAS SUPERADAS' AS resultado;
END$$
DELIMITER ;
CALL eco_pruebas_temporal();
DROP PROCEDURE eco_pruebas_temporal;
DROP PROCEDURE eco_assert_temporal;
