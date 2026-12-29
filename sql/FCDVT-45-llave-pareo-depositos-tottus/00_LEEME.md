# FCDVT-45 · Llave de pareo de depósitos banco contra tienda (Tottus CL)

Cambia el pareo automático de Tottus Chile (`Form85`, `PKG_VTA_F8LV.proc_pareobancorecauda`). Análisis, decisiones y pendientes en `docs/README_FCDVT-45.md`. **Nada se ha ejecutado en ninguna base.**

## Orden

| Paso | Archivo | Qué hace | Cuándo |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura. Q1 compara el body completo con el clon (huella); Q3 clasifica los pareos ya hechos según la llave que cumplirían; Q4 simula la regla nueva; Q5 cuenta los recuentos por tipo; Q6 busca ids repetidos y Q7 depósitos en cero o negativos | En cada ambiente, antes de instalar. Editar las fechas de Q3 y Q4 |
| 0b | `00b_respaldo_body.sql` | Guarda el body vigente: es el rollback real | Antes de instalar |
| 1 | `INSTALAR.sql` | Ejecuta `01_pkg_vta_f8lv_body.sql` y comprueba el resultado | Solo si Q1 = IGUAL, **fuera de horario** |
| 1 alt. | `01_parche_pareo.diff` | El mismo cambio, para aplicarlo a mano | Si Q1 = DISTINTO |
| 2 | `prueba_s1/` | 16 casos ficticios de enero de 2001: `ps1_carga`, `ps2_verifica`, `ps9_limpia` | **Solo desa/test** |
| — | `prueba_datos/` | Excel con los mismos casos: escenarios, simulador con fórmulas y espacio para anotar lo obtenido. No carga datos | Para entender la regla y registrar la prueba |
| 3 | `10_pruebas.sql` | Solo lectura: pares por llave, pares que no cumplen y duplicados pendientes | Después de procesar en `Form85` |
| 99 | `99_rollback.sql` | Vuelve al body anterior | Si hay que volver atrás |
| — | `anterior/` | Body del clon, sin el cambio | Rollback solo de un ambiente igual al clon |

## Antes de instalar

- **El login depende de este package.** `PKG_VTA_F8LV` contiene `proc_cmp_acceso`: si el body queda inválido, nadie entra a F8. Instalar sin usuarios conectados, tener el respaldo a mano y probar el login al terminar.
- **Codificación.** `01`, `01_parche_pareo.diff` y `anterior/` van en **ISO-8859-1**, porque `prc_vta_users_lectura` usa la columna `per_descripción`. En SQL*Plus, usar `NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1`; en DBeaver, abrirlos con esa codificación. `sql-lint` los marca como no ASCII: es a propósito.
- **Body de producción.** El clon solo trae el de desa. Aunque Q1 dé IGUAL, comparar el archivo de `00b` con el de `anterior/` antes de instalar: `INSTALAR.sql` reemplaza el package entero. Si Q1 da DISTINTO, comparar primero el procedimiento del ambiente con las líneas `-- antes:` del parche: si también es distinto, avisar antes de reemplazarlo.

## Prueba en test

1. `prueba_s1/ps1_carga.sql`, con `v_es_test := 'S'`.
2. En F8, con un usuario de Tottus: Pantalla de proceso de pareo, fecha **20-01-2001**, Procesar. Debe mostrar 6 pareados: 4 por llave 1, 2 por llave 2, y 3 pendientes por coincidencia duplicada.
3. `prueba_s1/ps2_verifica.sql`: 17 filas en `OK`.
4. Procesar otra vez: 0, 0 y 3.
5. En Pareo Manual (`Form83`) y Despareo Manual (`Form86`), con fechas de enero de 2001: los 6 pares aparecen y se puede desparear uno.
6. `prueba_s1/ps9_limpia.sql`.

`Form85` procesa **todos** los depósitos pendientes hasta la fecha elegida. Con una fecha actual, parea también los datos reales de test.
