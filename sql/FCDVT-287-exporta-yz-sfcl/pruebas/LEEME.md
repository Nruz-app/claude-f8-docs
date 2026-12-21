# FCDVT-287 · sesión de prueba: exportar Y/Z de Tottus Chile y recargar

Prueba de punta a punta del botón **Exportar** de `Form176` con SFCL y del
paquete `PKG_F8_EXPORTA_MASIVA_YZ_SFCL`. Requiere `sql/FCDVT-287-exporta-yz-sfcl` instalado
(`INSTALAR.sql`), el permiso 461 (junto con el exe) y el exe compilado con
`Form176` y `MDIForm1` de este ticket.

Los `.sql` se ejecutan conectado como el dueño de las tablas (test:
`INTRANETTS`). Los pasos 1 y 3 de este LEEME **modifican datos de test**;
el paso 4 los restaura.

## Datos disponibles en test

Creados por las pruebas de FCDVT-10 (Borrar o no recargar: no son de
producción):

| Fecha | Local | Terminales | Contenido |
|---|---|---|---|
| 21-11-2026 | 116, 117, 118 | 1 a 6 | 1 Z + 1 Y por terminal (36 filas) |
| 24-11-2026 | 116 | 1 y 2 | Z + 4 Y (T1) y Z + 2 Y (T2) |

Elegir uno de esos días: la exportación no necesita datos propios.

## Pasos

### 1. Verificar los datos (solo lectura)

`p0_verifica_datos.sql`: cierres por fecha/local/terminal y grupos de la carga
masiva ya grabados. Ajustar las fechas si el ambiente cambió.

### 2. Exportar desde la pantalla

1. Entrar con un perfil con el permiso 461 (9, 10 o 12) y abrir
   **Y ▸ Exportar Cierres Y y Z**.
2. Local **116**, Terminal **0**, Fecha Inicio y Fecha Fin **24-11-2026** →
   **Exportar** → guardar como `carga_Y_compensa_24112026_24112026.csv`.

Esperado:

- Aviso «Archivo generado: …» y en el recuadro
  **"Cierres exportados: 10 filas (2 terminales · 6 Y y 2 Z)"**.
- Línea 1 = encabezado de 74 columnas (idéntico a
  `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado`).
- Por terminal primero la Z (`NRO_Y` vacío) y después las Y 1..4 / 1..2.
- Fechas `24-11-2026`, `HORA` `HH:MM`, montos enteros sin separador de miles,
  separador `;`.

Repetir con **local 0 y 21-11-2026** (36 filas, 18 terminales) y con
**local 116, terminal 1** (Z + 1 Y).

### 3. Simular un terminal con Y y sin Z (opcional, modifica test)

`p1_simula_y_sin_z.sql` apaga (`vta_estado = 'I'`) la Z del **24-11-2026,
local 116, terminal 1**, dejando sus 4 Y vigentes. Exportar de nuevo el local
116: ese terminal debe salir con una **Z armada** (suma de las 4 Y) y sus 4 Y,
o sea **11 filas (2 terminales · 6 Y y 3 Z)**.

Restaurar con `p2_restaura_z.sql` al terminar.

### 4. Recargar el CSV exportado

En **Y ▸ Ingreso de cierre de terminal Y masivo** (`Form174`, permiso 460):
**Buscar** el CSV exportado **sin abrirlo ni cambiarlo** → los grupos deben
quedar **CARGADO** → **Cargar** → **GRABADO**. Es la validación del escenario 3
de la HU (mismo formato).

Si se exportó con la Z apagada (paso 3), la recarga crea la Z que faltaba.

### 5. Verificar la recarga (solo lectura)

`p3_verifica_recarga.sql`: últimas cargas de `VTA_SFCLCARGA_YZ_RES/LOG` y
conteo de Y/Z por terminal-día.

### 6. Casos negativos (pantalla)

| Caso | Esperado |
|---|---|
| Día sin cierres (elegir un día sin datos) | «No existen cierres Y/Z para los filtros seleccionados», sin archivo |
| Fecha Fin anterior a Fecha Inicio | «La Fecha Fin no puede ser anterior a la Fecha Inicio.», sin archivo |
| Fecha Fin = hoy | «La Fecha Fin debe ser anterior a hoy (…)», sin archivo |
| Rango de 4 días | «El rango entre Fecha Inicio y Fecha Fin no puede superar 3 dias…», sin archivo |
| Cancelar en el diálogo de guardar | No genera archivo ni avisa error |
| Usuario de grupo con local 0 | Solo locales de su `vta_grupo` |
| Terminal sin cierres | 0 filas y el aviso de sin cierres |

### 7. Regresión FACO

Con un usuario FACO, repetir el paso 2 en su ambiente: debe exportar exactamente
igual que antes de FCDVT-287 (el package de FACO no se toca).

## Limpieza

- El CSV exportado no toca la base.
- Si se usó el paso 3, ejecutar `p2_restaura_z.sql`.
- Las cargas de la recarga del paso 4 quedan registradas en
  `VTA_SFCLCARGA_YZ_*`; usar los scripts de limpieza de FCDVT-10 si hay que
  dejar el test como estaba.
