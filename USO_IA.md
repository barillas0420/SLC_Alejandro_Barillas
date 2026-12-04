# Uso de IA

Herramienta: **Claude**.

## Para qué la usé

- Para entender el contexto de **distribución y ventas**, que no es un sector en el que tenga experiencia.
- Para **validar algunas rutinas** del código que fui armando.
- Para las **consultas SQL**, que es un lenguaje en el que no tengo la misma soltura.
- Para que me **explicara términos** del negocio, como qué es un SKU.
- Me **recomendó usar un análisis de Pareto (ABC)** en lugar de clasificar por terciles. Es una
  adaptación de una idea parecida, pero encaja mejor para priorizar los productos importantes.
- Trabajar con archivos .parquet que no los habia usado.

## Qué corregí de lo que me propuso

Corregí **pasos lógicos que al inicio estaba entendiendo mal** y **procesos que no me parecían
los mejores**, revisándolos con Claude hasta que me cuadraran. Algunos ejemplos:

- El modelo de quiebre (Parte C) al principio, lo valide con claude y proponia usar másvariables. Por experiencia preferi un modelo simple 3 porque varias variables pueden ser redudantes.
- En el inventario, la forma de detectar filas duplicadas daba falsos positivos por los nulos en
  la clave (los SKU vacíos se emparejaban entre sí). Lo cambié para deduplicar solo con SKU válido.
- En el riesgo de quiebre (B1), separé las ventas que no tienen registro de inventario para no
  inflar la alerta, en lugar de tratarlas como stock en cero.