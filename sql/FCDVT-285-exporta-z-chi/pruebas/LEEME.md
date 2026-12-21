# FCDVT-285 · sesión de prueba: exportar Z de Falabella Chile y recargar

Prueba de punta a punta del botón **Exportar** de `Form176` con CHI y del
paquete `PKG_F8_EXPORTA_MASIVA_Z`. Requiere `sql/FCDVT-285-exporta-z-chi` instalado
(`INSTALAR.sql`), `sql/FCDVT-1-carga-masiva-z-chi` instalado (carga masiva de Z), el permiso 463
(junto con el exe) y el exe compilado con `Form176` y `MDIForm1` de este ticket.

Los `.sql` se ejecutan conectado como el dueño de las tablas (test:
`INTRANETTS`).

## Datos disponibles en test

Creados por las pruebas de FCDVT-1. Elegir un día/local con Z de la consulta 7
de `00_prechecks.sql` (o el `p0`). La exportación no necesita datos propios.

## Pasos

### 1. Verificar los datos (solo lectura)

`p0_verifica_datos.sql`: Z por fecha/local/terminal, encabezado de 93 columnas
y lo que devuelve el package. Ajustar la fecha/local si el ambiente cambió.

### 2. Exportar desde la pantalla

1. Entrar con un perfil con el permiso 463 (los mismos del 462) y abrir
   **Z ▸ Exportar Cierres Z**.
2. Local **9001**, Terminal **0**, Fecha Inicio y Fecha Fin **12-11-2026** →
   **Exportar** → guardar como `carga_Z_compensa_12112026_12112026.csv`.

Esperado:

- Aviso «Archivo generado: …» y en el recuadro
  **"Cierres exportados: N filas (T terminales · N Z)"**.
- Línea 1 = encabezado de 93 columnas (idéntico a
  `PKG_F8_CARGA_MASIVA_Z.c_encabezado`).
- Una fila por Z, con `FECHA` `dd-mm-yyyy`, `HORA` `HH:MM`, montos enteros sin
  separador de miles, separador `;`, `TIPO_CARGA = INGRESAR`.

Repetir con **local 0** (todos los locales del día) y con **un terminal** fijo.

### 3. Recargar el CSV exportado

En **Z ▸ Ingreso Z Masivo** (`Form174`, permiso 462): **Buscar** el CSV
exportado **sin abrirlo ni cambiarlo** → los grupos deben quedar **CARGADO** →
**Cargar** → **GRABADO**. Es la validación del escenario 3 de la HU (mismo
formato).

### 4. Verificar la recarga (solo lectura)

`p1_verifica_recarga.sql`: últimas cargas de `VTA_CARGA_Z_RES/LOG` y Z vigentes
por terminal-día.

### 5. Casos negativos (pantalla)

| Caso | Esperado |
|---|---|
| Día sin cierres (elegir un día sin datos) | «No existen cierres Z para los filtros seleccionados», sin archivo |
| Fecha Fin anterior a Fecha Inicio | «La Fecha Fin no puede ser anterior a la Fecha Inicio.», sin archivo |
| Fecha Fin = hoy | «La Fecha Fin debe ser anterior a hoy (…)», sin archivo |
| Rango de 4 días | «El rango entre Fecha Inicio y Fecha Fin no puede superar 3 dias…», sin archivo |
| Cancelar en el diálogo de guardar | No genera archivo ni avisa error |
| Usuario de grupo con local 0 | Solo locales de su `vta_grupo` |
| Terminal sin cierres | 0 filas y el aviso de sin cierres |

### 6. Regresión FACO / SFCL

Con un usuario FACO (o SFCL), repetir el paso 2 en su ambiente: debe exportar
exactamente igual que antes de FCDVT-285 (los packages de FACO/SFCL no se tocan,
y `Form176` sigue eligiendo `PKG_F8_EXPORTA_MASIVA_YZ` / `_YZ_SFCL` por país).

## Limpieza

- El CSV exportado no toca la base.
- Las cargas de la recarga del paso 3 quedan registradas en `VTA_CARGA_Z_*`;
  usar los scripts de limpieza de FCDVT-1 (`98_limpia_prueba.sql`) si hay que
  dejar el test como estaba.
