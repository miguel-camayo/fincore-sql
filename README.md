# Proyecto Avanzado SQL — FinCore S.A.

Proyecto final del curso de SQL/MySQL (IPS Datax). Modela la cartera de créditos de una entidad financiera ficticia, **FinCore S.A.**, y construye sobre ella funciones, vistas, un trigger, procedimientos almacenados, índices y consultas analíticas.

- **Motor:** MySQL 8.4 (Workbench)
- **Base de datos:** `fincore_sa`
- **Autor:** Miguel Camayo

## Contexto y caso de negocio

**FinCore S.A.** es una fintech latinoamericana que ofrece préstamos personales y empresariales. Sus datos (clientes, productos, préstamos y pagos) ya estaban cargados en MySQL, pero no existía ningún objeto de negocio construido sobre ellos: cada pregunta de la empresa había que resolverla a mano.

### Problema

La empresa necesita **controlar su cartera crediticia con seguridad y sin trabajo manual**. Sin una capa de lógica en la base de datos:

- No hay una forma estándar de saber qué clientes están en mora ni qué tan grave es.
- Registrar un pago puede dejar los datos a medias (el pago guardado pero el saldo sin actualizar) si algo falla en el camino.
- Los cambios en los préstamos no dejan rastro, por lo que no se puede auditar quién cambió qué y cuándo.
- Los reportes mensuales se arman a mano y pueden salir distintos cada vez.
- Las consultas de los reportes pueden volverse lentas a medida que crece el volumen de datos.

### Qué busca resolver el proyecto

| Necesidad del negocio | Solución construida |
|---|---|
| Medir la gravedad de la mora con una política única | Función `fn_clasificar_mora` |
| Consultar la cartera y los clientes sin repetir consultas largas | Vistas `vw_estado_cartera` y `vw_resumen_clientes` |
| Auditar cambios en los préstamos | Trigger `trg_auditoria_estado` |
| Registrar pagos de forma segura (todo o nada) | `sp_registrar_pago`, con transacción y manejo de errores |
| Automatizar el reporte mensual | `sp_generar_resumen_mensual` |
| Refinanciar un préstamo sin dejar datos inconsistentes | `sp_refinanciar_prestamo`, con transacción |
| Apoyar decisiones de riesgo | Consultas analíticas: aging, top 5 de exposición, historial de pagos y reporte ejecutivo |
| Mantener las consultas rápidas | Índices y análisis con `EXPLAIN` |

### Desafíos encontrados

- **Punto de partida:** este proyecto lo desarrollé al iniciar mi formación en SQL, así que conceptos como transacciones, triggers, manejo de errores y optimización eran nuevos para mí. Trabajé pieza por pieza: proponía cada solución, la revisaba con apoyo de IA y probaba el resultado en MySQL Workbench hasta entenderlo.
- **Transacciones y errores:** asegurar que un pago o una refinanciación se guarden completos o no se guarden. Probé las fallas a propósito (préstamo inexistente, monto mayor al saldo, mes inválido) para comprobar que los datos no quedaran a medias.
- **Detalles de la lógica:** por ejemplo, calcular el nuevo saldo antes del `UPDATE`, porque MySQL actualiza las columnas en el orden en que se escriben y el estado no se cancelaba al llegar el saldo a cero.
- **Decisiones del negocio:** el enunciado no define algunas reglas (cómo medir la morosidad, qué cuota usar al refinanciar). Tomé una decisión razonable para cada una y la dejé escrita en la sección de supuestos.
- **Optimización:** entender que un índice no siempre se usa. Con solo 47 pagos, MySQL prefiere ordenar a usar el índice, y la mejora real vino de que cambió la tabla que lidera la consulta.

### Qué aprendí

A diseñar lógica de negocio dentro de la base de datos, a probar cada objeto antes de darlo por bueno (incluyendo los casos de error) y a leer un plan de ejecución con `EXPLAIN`.

## Contenido del repositorio

| Archivo | Descripción |
|---|---|
| `Solucion_FinCore_Miguel_Camayo.sql` | Script único con los datos originales y toda la solución |
| `README.md` | Este documento |

## Estructura del script

El script sigue el orden pedido en el enunciado:

1. **Parte 1 — Función** `fn_clasificar_mora`: clasifica los días de mora en Al día, Mora Temprana (1-30d), Mora Media (31-60d), Mora Grave (61-90d) y Mora Crítica (+90d).
2. **Parte 2 — Vistas**
   - `vw_estado_cartera`: cada préstamo con su cliente, producto, porcentaje de saldo restante y clasificación de mora.
   - `vw_resumen_clientes`: por cliente, total de préstamos, monto otorgado, saldo consolidado, días de mora máximos y si tiene mora activa.
3. **Parte 3 — Trigger** `trg_auditoria_estado`: registra en `auditoria_prestamos` cada cambio de `estado` o `dias_mora`, con el valor anterior y el nuevo.
4. **Parte 4 — Procedimientos almacenados**
   - `sp_registrar_pago`: valida el préstamo, registra el pago, descuenta el saldo y cancela el préstamo si llega a cero. Usa transacción y manejo de errores.
   - `sp_generar_resumen_mensual`: calcula los indicadores de un año y mes, y los inserta o actualiza en `resumen_mensual`.
   - `sp_refinanciar_prestamo`: marca el préstamo como Refinanciado y crea uno nuevo con el saldo pendiente, todo en una transacción.
5. **Parte 6 — Optimización:** `EXPLAIN` antes y después de crear tres índices (`idx_pagos_fecha`, `idx_prestamos_estado`, `idx_prestamos_dias_mora`).
6. **Parte 5 — Consultas analíticas:** aging de cartera, top 5 de exposición crediticia, historial de los últimos 20 pagos y reporte ejecutivo por segmento y categoría de riesgo.

## Cómo ejecutarlo

1. Abre el script en MySQL Workbench.
2. Ejecútalo completo con el rayo (no con Ctrl+Enter, que ejecuta una sola sentencia y no maneja bien los bloques con `DELIMITER`).
3. Revisa que el panel *Output* no muestre errores.

El script empieza con `DROP DATABASE IF EXISTS fincore_sa`, así que se puede ejecutar desde cero las veces que se necesite. Las pruebas de procedimientos y trigger devuelven los datos a su estado original al terminar.

## Decisiones y supuestos

- **Morosidad mensual:** porcentaje de los préstamos otorgados en el período que están hoy en estado Vencido.
- **Cuota al refinanciar:** se calcula con la fórmula de cuota fija (sistema francés). No es una fórmula oficial de la entidad.
- **Refinanciación:** el préstamo original conserva su saldo y queda como Refinanciado, igual que los registros ya refinanciados de los datos de práctica.
- **Pagos:** se rechaza un pago mayor al saldo pendiente, y los pagos de tipo Mora también reducen el saldo.
- **Estado de los préstamos:** solo los préstamos Activos o Vencidos admiten pagos y refinanciación. Los Cancelados y Refinanciados se rechazan.
- **Top 5 de exposición:** el promedio de la cartera se calcula sobre los 17 clientes que tienen préstamos (3 clientes no tienen ninguno).
- **Cartera en riesgo:** saldo de los créditos Vencidos dividido entre el saldo total del grupo. Las consultas de aging y del reporte ejecutivo consideran solo Activos y Vencidos.
- **Parte 5:** el enunciado habla de cinco consultas pero describe cuatro; se resolvieron las cuatro.

## Resultados de validación

| Indicador | Resultado |
|---|---|
| `fn_clasificar_mora(180)` | Mora Crítica (+90d) |
| Filas de `vw_estado_cartera` | 21 (todos los préstamos) |
| Registros en `auditoria_prestamos` tras la prueba del trigger | 4 (mínimo pedido: 2) |
| `sp_registrar_pago` con préstamos Cancelado y Refinanciado | Rechaza el pago |
| Filas en `resumen_mensual` | 3 (2022-08, 2023-01, 2023-07) |
| `EXPLAIN` posterior a los índices | `prestamos`, `productos_credito` y `clientes` con `type=eq_ref` y `rows=1` |

### Aging de cartera

| Tramo de mora | Préstamos | Saldo en riesgo | % del total |
|---|---|---|---|
| Al día | 13 | 743,000.00 | 93.03 |
| Mora Grave (61-90d) | 1 | 40,000.00 | 5.01 |
| Mora Crítica (+90d) | 2 | 15,700.00 | 1.97 |

### Optimización

Antes de los índices, la tabla conductora del historial de pagos era `productos_credito` (recorrido completo, `key=NULL`) y el plan mostraba `Using temporary; Using filesort`. Después de los índices, la conductora es `pagos` y las otras tres tablas se resuelven por llave primaria. Desaparece `Using temporary`. Queda `Using filesort` en `pagos` porque, con solo 47 filas, el optimizador prefiere leer y ordenar a usar `idx_pagos_fecha`. Con un volumen mayor, el índice evitaría ese ordenamiento.

## Nota sobre el uso de IA

Este ejercicio se desarrolló con apoyo de una herramienta de IA (Claude), con el visto bueno del profesor. La dinámica fue: yo proponía cada pieza, la IA revisaba, corregía y explicaba, y las pruebas se ejecutaron y validaron en MySQL Workbench.
