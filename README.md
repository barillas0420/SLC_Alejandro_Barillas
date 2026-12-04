# Prueba técnica — Científico de Datos Junior (SLC)

Análisis de ventas e inventario de agosto 2026. Todos los montos en GTQ.

## Instalación

```bash
source /home/alejandro/main/bin/activate   # o tu propio entorno
pip install -r requirements.txt
```

## Cómo correr

Los notebooks están en `notebooks/` y se corren en orden (01 a 04).

## Entregables

- `ventas.sql` — consulta de la Parte A
- `respuestas_A.csv` — respuestas de la Parte A
- `notebooks/` — análisis de las Partes A, B y C
- `resumen_ejecutivo.pdf` — resumen de la Parte B
- `predicciones.csv` — resultado de la Parte C

El detalle de cada punto está en `02_calidad.ipynb`.

## Supuestos

- **Moneda:** las facturas en USD traen `LineTotal` en dólares; se convierten a GTQ con
  `LineTotal × DocRate` (7.66).
- **Notas de crédito:** no traen moneda, así que se asumen en GTQ.
- **Canal:** es el de la ubicación (`obin.Canal`), no el de la bodega. Las ventas sin ubicación
  válida quedan como `No asignado`, pero se cuentan en el total.
- **Sin SKU / sin familia:** se marcan `SIN SKU` y `Sin clasificar` no los descarto.
- **`Canceled`:** solo cuentan los documentos con `N`.
- **`DocSubType`:** (notas de débito) todo viene como `'--'`.
- **Notas de crédito de facturas anteriores a agosto:** no se restan de la venta del mes.
- **Inventario duplicado:** se deduplica solo entre filas con SKU válido, conservando la de
  mayor costo.
- **Bodegas no confiables** (GT2COMER, GT1CEDI): se excluyen de los análisis en el tiempo.

## Problemas de calidad encontrados

- **Documentos cancelados** (`Canceled` Y/C): 50 documentos que no deben contarse.
- **Facturas en USD sin convertir:** datos en dos monedas.
- **`ItemCode` duplicados en el catálogo:** 10 con un join sin limpiar infla la venta ~Q71.7M.
- **Ventas sin canal:** 82 líneas con valor, del centro de servicio (sin ubicación) no se entendio que pasaba o como se manejaba.
- **Ventas sin SKU:** 126 líneas siempre en Servicios que no esta bien definido.
- **Ventas sin clasificación** (`U_Familia` vacía) con 486 líneas.
- **Notas de crédito con producto/bodega nulos:**.
- **Notas de crédito de facturas pre-agosto:** 70 líneas se asume que se reportara aparte.
- **Inventario con SKU duplicado** (grupo promocional de costo 0.01)
- **Bodegas con días de inventario faltantes:** GT2COMER (1 de 21 días) y GT1CEDI (18 de 21) y consecutivos.