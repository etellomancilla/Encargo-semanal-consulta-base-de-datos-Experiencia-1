
/* =
   CASO 1: ANÁLISIS DE FACTURAS, TABLA FACTURA
  = */
 
SELECT
    
    LPAD(rutcliente, 10, '0')                   AS "RUT CLIENTE",
    numfactura                                  AS "N° FACTURA",
    TO_CHAR(fecha, 'DD/MM/YYYY')                AS "FECHA FACTURA",
    TO_CHAR(f_vencimiento, 'DD/MM/YYYY')        AS "FECHA VENCIMIENTO",
    TO_CHAR(neto, 'FM$999,999,999')             AS "MONTO NETO",
    TO_CHAR(iva, 'FM$999,999,999')              AS "IVA",
    TO_CHAR(total, 'FM$999,999,999')            AS "TOTAL",
 
    CASE
        WHEN total <= 50000                     THEN 'Bajo'
        WHEN total BETWEEN 50001 AND 100000     THEN 'Medio'
        ELSE       'Alto'
    END                                         AS "CLASIFICACION MONTO",
 
    CASE codpago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE        'CHEQUE'
    END       AS "FORMA DE PAGO",
 
    estado    AS "ESTADO"
 
FROM factura
 
WHERE EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
 
ORDER BY fecha DESC, neto DESC;


/* =
   CASO 2: CLASIFICACIÓN DE CLIENTES, TABLA CLIENTE
   Tabla: CLIENTE
= */
 
SELECT

    LPAD(rutcliente, 10, '*')                            AS "RUT CLIENTE",
    UPPER(nombre)                                        AS "NOMBRE CLIENTE",
    NVL(TO_CHAR(telefono), 'Sin teléfono')              AS "TELEFONO",
    NVL(TO_CHAR(codcomuna), 'Sin comuna')               AS "COMUNA",
    NVL(mail, 'Correo no registrado')                   AS "CORREO",
 
    CASE
        WHEN mail IS NOT NULL
        THEN SUBSTR(mail, INSTR(mail, '@') + 1)
        ELSE 'Sin dominio'
    END                                                  AS "DOMINIO",
 
    TO_CHAR(credito, 'FM$999,999,999')                  AS "CREDITO",
    TO_CHAR(saldo, 'FM$999,999,999')                    AS "SALDO",
 
    CASE
        WHEN (saldo / credito) < 0.50
        THEN 'Bueno: ' || TO_CHAR(credito - saldo, 'FM$999,999,999')
        WHEN (saldo / credito) BETWEEN 0.50 AND 0.80
        THEN 'Regular: ' || TO_CHAR(saldo, 'FM$999,999,999')
        ELSE 'Crítico'
    END                                                  AS "CATEGORIA CREDITO"
 
FROM cliente
 
WHERE estado = 'A'
  AND credito > 0
 
ORDER BY nombre ASC;


/* =
   CASO 3: STOCK DE PRODUCTOS, TABLA:PRODUCTO
 = */
 
SELECT
    codproducto                                          AS "COD PRODUCTO",
    descripcion                                          AS "DESCRIPCION",
    TO_CHAR(vunitario, 'FM$999,999,999')                 AS "VALOR UNITARIO",
    NVL(TO_CHAR(valorcompradolar, 'FM$999,999,990.00'), 'Sin registro')
                                                         AS "VALOR COMPRA USD",
 
    NVL(
        TO_CHAR(ROUND(valorcompradolar * &TIPOCAMBIO_DOLAR), 'FM$999,999,999'),
        'Sin registro'
    )                                                    AS "VALOR COMPRA CLP",
    NVL(TO_CHAR(totalstock), 'Sin datos')                AS "TOTAL STOCK",
 
    CASE
        WHEN totalstock IS NULL
        THEN 'Sin datos'
        WHEN totalstock < &UMBRAL_BAJO
        THEN '¡ALERTA stock muy bajo!'
        WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO
        THEN '¡Reabastecer pronto!'
        ELSE 'OK'
    END                                                  AS "ALERTA STOCK",
 
    CASE
        WHEN totalstock > 80
        THEN TO_CHAR(ROUND(vunitario * 0.10), 'FM$999,999,999')
        ELSE '$0'
    END                                                  AS "DESCUENTO"
 
FROM producto
 
WHERE UPPER(descripcion) LIKE '%ZAPATO%'
  AND procedencia = 'I'

ORDER BY codproducto DESC;