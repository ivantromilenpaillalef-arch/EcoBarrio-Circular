# EcoBarrio Circular

Proyecto académico de base de datos relacional. MySQL 8.4; 14 tablas, 14 FK, 22 triggers, 5 procedimientos y 13 consultas. Datos ficticios.

## Reproducir
En una instancia MySQL nueva, ejecutar `EcoBarrio_Circular_Completo.sql` como administrador. No ejecutarlo sobre una base ya instalada. Luego ejecutar `09_Verificacion_Automatica.sql` para comprobar el conjunto inicial (no ejecutar si se cambiaron los datos de demostración). `10_Evidencias_Workbench.sql` reúne consultas de captura.

El DDL Oracle es exclusivamente para Data Modeler. Para importar un modelo nativo de Workbench usar `02_Estructura_MySQL.sql`.

## Pruebas online
El workflow `.github/workflows/mysql.yml` instala MySQL 8.4 aislado, ejecuta el SQL, verifica integridad y prueba permisos del monitor. En Actions consultar el resultado y descargar evidencias-mysql. Las claves del workflow son ficticias y solo pertenecen al contenedor descartable de CI, no deben reutilizarse.

Estado al preparar el paquete: revisión estática realizada; ejecución MySQL y workflow aún no comprobados. Las capturas de Workbench deben obtenerse de la ejecución real.
