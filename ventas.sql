/* =====================================================================
   LINEA de documento (SQL Server)
   ===================================================================== */

WITH cat AS (
    /* Catalogo deduplicado: 1 fila por ItemCode, prefiriendo el segmento real */
    SELECT
        ItemCode,
        InvntryUom AS SKU,
        ItmsGrpCod,
        ROW_NUMBER() OVER (
            PARTITION BY ItemCode
            ORDER BY CASE WHEN U_Segmento = 'SIN SEGMENTO' THEN 1 ELSE 0 END
        ) AS rn
    FROM oitm
),
lineas AS (
    /* Facturas y notas de debito (OINV) en positivo, convertidas a GTQ.
       Las notas de debito estan en OINV con DocSubType = 'DN' se incluyen
       igual que las facturas.  */
    SELECT
        'FACTURA'                 AS tipo_doc,
        d.ItemCode,
        d.WhsCode,
        d.U_Ubicacion,
        d.LineTotal * h.DocRate   AS venta_gtq,
        1                         AS base_en_agosto
    FROM inv1 d
    INNER JOIN oinv h ON h.DocEntry = d.DocEntry
    WHERE h.Canceled = 'N'
      AND h.DocDate >= '2026-08-01'
      AND h.DocDate <  '2026-08-22'

    UNION ALL

    /* Notas de credito (ORIN) en negativo. Sin moneda especifica, se asume GTQ.
       base_en_agosto = 1 si su factura origen (BaseEntry) esta en OINV. */
    SELECT
        'NOTA_CREDITO'            AS tipo_doc,
        d.ItemCode,
        d.WhsCode,
        d.U_Ubicacion,
        -d.LineTotal              AS venta_gtq,
        CASE WHEN EXISTS (SELECT 1 FROM oinv o WHERE o.DocEntry = d.BaseEntry)
             THEN 1 ELSE 0 END    AS base_en_agosto
    FROM rin1 d
    INNER JOIN orin h ON h.DocEntry = d.DocEntry
    WHERE h.Canceled = 'N'
      AND h.DocDate >= '2026-08-01'
      AND h.DocDate <  '2026-08-22'
)
SELECT
    l.tipo_doc,
    l.base_en_agosto,
    COALESCE(c.SKU, 'SIN SKU')              AS SKU,
    COALESCE(g.GrupoArticulo, 'Sin grupo')  AS grupo_articulo,
    l.WhsCode,
    w.WhsName                               AS bodega,
    COALESCE(b.Canal, 'No asignado')        AS canal,
    b.Ubicacion                             AS ubicacion,
    l.venta_gtq
FROM lineas l
LEFT JOIN cat  c ON c.ItemCode  = l.ItemCode AND c.rn = 1
LEFT JOIN oitb g ON g.ItmsGrpCod = c.ItmsGrpCod
LEFT JOIN owhs w ON w.WhsCode    = l.WhsCode
LEFT JOIN obin b ON b.AbsEntry   = l.U_Ubicacion
ORDER BY l.tipo_doc, canal, SKU;
