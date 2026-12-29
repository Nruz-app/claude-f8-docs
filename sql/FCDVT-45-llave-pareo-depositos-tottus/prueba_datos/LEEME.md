# FCDVT-45 · Datos de prueba (Excel)

`FCDVT-45_Datos_Prueba.xlsx` reúne los mismos 16 casos ficticios de `../prueba_s1/`: 17 depósitos del banco y 16 recuentos. Sirve para entender la regla y para anotar lo que salga en test. **No carga nada en la base**: eso lo hace `prueba_s1/ps1_carga.sql`.

| Hoja | Contenido |
|---|---|
| `LEEME` | Las llaves, los pasos en test y el índice |
| `Escenarios` | Qué se prueba, lo esperado, por qué y qué hacía la regla anterior |
| `Resumen` | Totales que debe mostrar `Form85`, con espacio para anotar lo obtenido |
| `Resultados` | Esperado, simulado y obtenido por depósito, con veredicto |
| `Depositos_Banco`, `Recuentos`, `Sucursales` | Datos de entrada |
| `Simulador` | La regla nueva en fórmulas: cada depósito contra cada recuento |

## Resultado esperado

`Form85` con fecha 20-01-2001: total 6, llave 1: 4, llave 2: 2, coincidencia duplicada: 3. Otros 8 depósitos quedan para pareo manual. Con los mismos datos, la regla anterior habría pareado 14, y 9 de esos pares la regla nueva no los hace.

## Notas

- La sucursal y los locales (223 y 302; 140 y 502) son de ejemplo. `ps1_carga.sql` elige los de la base e informa cuáles usó.
- El generador lee los datos de `ps1_carga.sql` y lo esperado de `ps2_verifica.sql`. Si cambia un caso ahí, volver a generar: `python generar_excel_fcdvt45.py` (requiere `openpyxl`). **Al regenerar se pierde lo anotado a mano.**
- Después de regenerar, abrir el libro en Excel y guardarlo, para que las fórmulas queden calculadas en los visores que no las recalculan.
