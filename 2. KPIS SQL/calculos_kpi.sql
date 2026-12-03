-- ------------------------------------------------------------------------------
-- 1: Calcular la media diaria de la cuantía de las distribuciones
-- ------------------------------------------------------------------------------
SELECT 
    ROUND(AVG(cuantia_diaria), 2) AS media_diaria
FROM (
    SELECT 
        DATE(tiempo_venta) AS fecha_venta,
        SUM(precio_venta) AS cuantia_diaria
    FROM venta
    WHERE tiempo_venta IS NOT NULL
    GROUP BY DATE(tiempo_venta)
) AS subquery;

/*
RESULTADO OBTENIDO:
+--------------------------+
|             media_diaria |
+--------------------------+
|                  7613,81 |
+--------------------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 2: Calcular la cuantía total de las distribuciones
-- ------------------------------------------------------------------------------
SELECT ROUND(SUM(precio_venta), 2)
FROM venta;

/*
RESULTADO OBTENIDO:
+-------------------+
| cuantia_total_eur |
+-------------------+
|         244416.12 |
+-------------------+
Explicación: El importe total facturado por distribuciones durante septiembre es de 244.416,12 €.
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 3: ¿Qué días del mes se han producido más distribuciones y cuántas?
-- ------------------------------------------------------------------------------
SELECT DATE(tiempo_venta) as dia_venta, COUNT(precio_venta) as num_distribuciones
FROM venta
GROUP BY DATE(tiempo_venta)
ORDER BY num_distribuciones DESC
LIMIT 5;

/*
RESULTADO OBTENIDO:
+------------+--------------------+
| dia_venta  | num_distribuciones |
+------------+--------------------+
| 2025-09-14 | 2359               |
| 2025-09-03 | 2357               |
| 2025-09-13 | 2352               |
| 2025-09-18 | 2349               |
| 2025-09-22 | 2347               |
+------------+--------------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 4: ¿A qué horas del día se producen más recogidas de alimentos y cuántas?
-- ------------------------------------------------------------------------------
SELECT HOUR(tiempo_recogida) as hora_del_dia, COUNT(*) as total_recogidas
FROM producto
GROUP BY hora_del_dia
HAVING total_recogidas = (SELECT MAX(cont_recogida) 
        FROM (
            SELECT COUNT(*) AS cont_recogida 
            FROM producto 
            WHERE tiempo_recogida IS NOT NULL
            GROUP BY HOUR(tiempo_recogida)
        ) AS subquery
);
/*
RESULTADO OBTENIDO:
+---------------+------------+
| Hora_recogida | N_recogida |
+---------------+------------+
| 3             | 3074       |
+---------------+------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 5: ¿Cuáles son los 5 clientes que más dinero han gastado comprando la fruta y cuánto?
-- ------------------------------------------------------------------------------
SELECT  c.id_cliente, c.nombre AS cliente, CONCAT(FORMAT(SUM(v.precio_venta * v.peso / 1000),2),' €')  AS total_gastado
FROM  venta v
INNER JOIN  cliente c ON v.id_cliente = c.id_cliente
GROUP BY  c.id_cliente, c.nombre
ORDER BY  total_gastado DESC
LIMIT 5;

/*
RESULTADO OBTENIDO:
 +------------+-----------------------+---------------+
| id_cliente | cliente               | total_gastado |
+------------+-----------------------+---------------+
| 28         | SuperEconómico        | 2,254.74 €    |
| 29         | SuperMercado Ideal    | 2,246.73 €    |
| 24         | MegaCompra            | 2,229.42 €    |
| 8          | Cosecha Fresca        | 2,215.87 €    |
| 10         | Distribuciones del Sol| 2,208.74 €    |
+------------+-----------------------+---------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 6: ¿Cuáles son los 5 clientes que menos dinero han gastado comprando la fruta y cuánto?
-- ------------------------------------------------------------------------------
SELECT  c.id_cliente, c.nombre AS cliente, CONCAT(FORMAT(SUM(v.precio_venta * v.peso / 1000),2),' €')  AS total_gastado
FROM  venta v
INNER JOIN  cliente c ON v.id_cliente = c.id_cliente
GROUP BY  c.id_cliente, c.nombre
ORDER BY  total_gastado ASC
LIMIT 5;
/*
+------------+-----------------------+---------------+
| id_cliente | cliente               | total_gastado |
+------------+-----------------------+---------------+
| 12         | Distribuidora Gourmet | 2,047.28 €    |
| 3          | Almacén Estrella      | 2,073.26 €    |
| 6          | CompraMaestra         | 2,103.45 €    |
| 18         | La Gran Cosecha       | 2,106.49 €    |
| 13         | Distribuidora Nacional| 2,107.64 €    |
+------------+-----------------------+---------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 7: ¿Cuáles son los 10 proveedores que han recibido más dinero y cuánto?
-- ------------------------------------------------------------------------------
SELECT  p.id_proveedor, p.nombre AS proveedor, CONCAT(FORMAT(SUM(prod.coste_inicial * v.peso / 1000),2),' €') AS dinero_recibido
FROM  venta v
INNER JOIN  producto prod ON v.id_producto = prod.id_producto
INNER JOIN  proveedor p ON prod.id_proveedor = p.id_proveedor
GROUP BY  p.id_proveedor, p.nombre
ORDER BY  dinero_recibido DESC
LIMIT 10;

/*
RESULTADO OBTENIDO:
+--------------+---------------------------------------+-----------------+
| id_proveedor | proveedor                             | dinero_recibido |
+--------------+---------------------------------------+-----------------+
| 23           | Maquinaria Agrícola Avanzada          | 1,211.86 €      |
| 14           | EcoFungicidas Morales                 | 1,205.44 €      |
| 33           | Tractores Eficientes Delgado          | 1,203.96 €      |
| 21           | Insecticidas Ecológicos Reyes         | 1,201.74 €      |
| 1            | Agricultura Inteligente TechCultivos  | 1,197.68 €      |
| 16           | Energía Renovable AgroSol             | 1,193.12 €      |
| 6            | Agronutrientes del Futuro             | 1,190.52 €      |
| 28           | RiegoSmart Innovación                 | 1,189.19 €      |
| 31           | Silos y Almacenes AgroVault           | 1,188.29 €      |
| 17           | Fertilizantes Naturales del Valle     | 1,187.77 €      |
+--------------+---------------------------------------+-----------------+

*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 8: ¿Cuáles son los 3 productos (tipos de fruta) con mayor beneficio a lo largo del mes y su balance?
-- ------------------------------------------------------------------------------
SELECT  t.nombre, CONCAT(ROUND(SUM(v.precio_venta * v.peso / 1000),2)," €") AS coste_venta,
 CONCAT(ROUND(SUM(p.coste_inicial * v.peso / 1000),2)," €") AS coste_compra, 
 CONCAT(ROUND(SUM((v.precio_venta - p.coste_inicial) * v.peso / 1000),2)," €") AS beneficio
FROM venta v
INNER JOIN producto p ON v.id_producto = p.id_producto
INNER JOIN tipo t ON p.id_tipo = t.id_tipo
GROUP BY t.nombre
ORDER BY beneficio DESC
LIMIT 3;
/*
RESULTADO OBTENIDO:
+-------------+-------------+--------------+-----------+
| nombre      | coste_venta | coste_compra | beneficio |
+-------------+-------------+--------------+-----------+
| Plum        | 2376.05 €   | 1341.74 €    | 978.36 €  |
| Pomegranate | 2282.32 €   | 1269.38 €    | 964.20 €  |
| Persimmon   | 2172.79 €   | 1205.17 €    | 914.62 €  |
+-------------+-------------+--------------+-----------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 9: ¿Cuáles son los 3 productos (tipos de fruta) con peor beneficio a lo largo de todo el mes y su balance?
-- ------------------------------------------------------------------------------
SELECT  t.nombre, CONCAT(ROUND(SUM(v.precio_venta * v.peso / 1000),2)," €") AS coste_venta,
 CONCAT(ROUND(SUM(p.coste_inicial * v.peso / 1000),2)," €") AS coste_compra, 
 CONCAT(ROUND(SUM((v.precio_venta - p.coste_inicial) * v.peso / 1000),2)," €") AS beneficio
FROM venta v
INNER JOIN producto p ON v.id_producto = p.id_producto
INNER JOIN tipo t ON p.id_tipo = t.id_tipo
GROUP BY t.nombre
ORDER BY beneficio ASC
LIMIT 3;


/*
RESULTADO OBTENIDO:
+--------+-------------+--------------+-----------+
| nombre | coste_venta | coste_compra | beneficio |
+--------+-------------+--------------+-----------+
| Pitaya | 2614.19 €   | 1449.12 €    | 1096.05 € |
| Peach  | 2750.28 €   | 1535.10 €    | 1152.65 € |
| Pear   | 3106.38 €   | 1732.50 €    | 1298.36 € |
+--------+-------------+--------------+-----------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 10: ¿Cuál es el precio de venta medio de cada fruta?
-- ------------------------------------------------------------------------------
SELECT t.id_tipo, t.nombre AS tipo_producto, AVG(v.precio_venta) AS precio_venta_medio
FROM venta v
INNER JOIN producto p ON v.id_producto = p.id_producto
INNER JOIN tipo t ON p.id_tipo = t.id_tipo
GROUP BY t.id_tipo, t.nombre;
/*
RESULTADO OBTENIDO:
+---------+---------------+--------------------+
| id_tipo | tipo_producto | precio_venta_medio |
+---------+---------------+--------------------+
| 1       | Apple         | 3.48743169         |
| 2       | Banana        | 3.49359408         |
| 3       | Carambola     | 3.48288222         |
| 4       | Guava         | 3.50120210         |
| 5       | Kiwi          | 3.50984951         |
| 6       | Mango         | 3.49732386         |
| 7       | Orange        | 3.51543925         |
| 8       | Peach         | 3.51537860         |
| 9       | Pear          | 3.51421417         |
| 10      | Persimmon     | 3.50557048         |
| 11      | Pitaya        | 3.51798675         |
| 12      | Plum          | 3.48351735         |
| 13      | Pomegranate   | 3.50410886         |
| 14      | Tomatoes      | 3.45075283         |
| 15      | muskmelon     | 3.48666709         |
+---------+---------------+--------------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 11: Suponiendo  que  si  no  se  dispone  de  información  de  venta se trata  de  una  fruta  que  no  ha 
-- podido venderse por haber sido dañada durante la distribución, ¿cuánta fruta de cada tipo ha sido dañada? 
-- ------------------------------------------------------------------------------
SELECT t.id_tipo, t.nombre AS tipo, COUNT(DISTINCT p.id_producto) AS productos_estropeados
FROM producto AS p
INNER JOIN tipo AS t ON p.id_tipo = t.id_tipo
INNER JOIN venta AS v ON p.id_producto = v.id_producto
WHERE v.tiempo_venta IS NULL OR v.precio_venta IS NULL OR v.peso IS NULL
GROUP BY t.id_tipo, t.nombre
ORDER BY productos_estropeados DESC;
/*
RESULTADO OBTENIDO:
+---------+-------------+----------------------+
| id_tipo | tipo        | productos_estropeados|
+---------+-------------+----------------------+
| 4       | Guava       | 263                  |
| 1       | Apple       | 151                  |
| 5       | Kiwi        | 110                  |
| 6       | Mango       | 56                   |
| 9       | Pear        | 49                   |
| 2       | Banana      | 47                   |
| 11      | Pitaya      | 33                   |
| 13      | Pomegranate | 33                   |
| 3       | Carambola   | 28                   |
| 8       | Peach       | 26                   |
| 12      | Plum        | 26                   |
| 15      | muskmelon   | 26                   |
| 10      | Persimmon   | 23                   |
| 7       | Orange      | 22                   |
| 14      | Tomatoes    | 22                   |
+---------+-------------+----------------------+
*/
-- Resuelto por Jaime




-- ------------------------------------------------------------------------------
-- 12: ¿Cuál ha sido la pérdida total de la fruta dañada?
-- ------------------------------------------------------------------------------
SELECT CONCAT(FORMAT(SUM(peso) / 1000, 2), ' kg') AS fruta_danada
FROM venta
WHERE tiempo_venta IS NULL OR precio_venta IS NULL OR peso IS NULL
ORDER BY fruta_danada DESC;

/*
RESULTADO OBTENIDO:
+----------------------+
| fruta_danada         |
+----------------------+
| 274,29 kg            |
+----------------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 13: ¿Cuál es la cuantía total de cada tipo de fruta que han comprado los 5 clientes que más dinero han gastado?
-- ------------------------------------------------------------------------------
SELECT c.id_cliente, c.nombre, t.id_tipo, t.nombre AS tipo_producto, SUM(v.precio_venta * v.peso / 1000) AS cuantia_total_gastada
FROM venta v
INNER JOIN producto p ON v.id_producto = p.id_producto
INNER JOIN tipo t ON p.id_tipo = t.id_tipo
INNER JOIN cliente c ON v.id_cliente = c.id_cliente
WHERE v.id_cliente IN (
        SELECT id_cliente
        FROM (
            SELECT id_cliente
            FROM venta
            GROUP BY id_cliente
            ORDER BY SUM(precio_venta) DESC
            LIMIT 5
        ) AS subquery
    )
GROUP BY c.id_cliente, c.nombre, t.id_tipo, t.nombre
ORDER BY c.id_cliente, cuantia_total_gastada DESC;

/*
RESULTADO OBTENIDO:
+------------+--------------------+---------+---------------+-------------------------------+
| id_cliente | nombre             | id_tipo | tipo_producto | cuantia_total_gastada         |
+------------+--------------------+---------+---------------+-------------------------------+
| 8          | Cosecha Fresca     | 4       | Guava         | 654.912276277730              |
| 8          | Cosecha Fresca     | 1       | Apple         | 360.548559434610              |
| 8          | Cosecha Fresca     | 5       | Kiwi          | 247.689844870090              |
| 8          | Cosecha Fresca     | 6       | Mango         | 139.731318947730              |
| 8          | Cosecha Fresca     | 2       | Banana        | 80.430158053920               |
| 8          | Cosecha Fresca     | 9       | Pear          | 80.360166332600               |
| 8          | Cosecha Fresca     | 7       | Orange        | 78.248384928980               |
| 8          | Cosecha Fresca     | 12      | Plum          | 76.399248690700               |
| 8          | Cosecha Fresca     | 8       | Peach         | 76.018769092140               |
| 8          | Cosecha Fresca     | 3       | Carambola     | 75.563958268300               |
| 8          | Cosecha Fresca     | 13      | Pomegranate   | 72.781978707860               |
| 8          | Cosecha Fresca     | 11      | Pitaya        | 71.321340045540               |
| 8          | Cosecha Fresca     | 10      | Persimmon     | 68.572976974310               |
| 8          | Cosecha Fresca     | 15      | muskmelon     | 67.645759318880               |
| 8          | Cosecha Fresca     | 14      | Tomatoes      | 65.650050356770               |
| 24         | MegaCompra         | 4       | Guava         | 634.544492651850              |
| 24         | MegaCompra         | 1       | Apple         | 407.233910364380              |
| 24         | MegaCompra         | 5       | Kiwi          | 242.085287799690              |
| 24         | MegaCompra         | 6       | Mango         | 129.891425422210              |
| 24         | MegaCompra         | 2       | Banana        | 99.184765734970               |
| 24         | MegaCompra         | 7       | Orange        | 87.607334302100               |
| 24         | MegaCompra         | 8       | Peach         | 87.155958385080               |
| 24         | MegaCompra         | 12      | Plum          | 82.703627986590               |
| 24         | MegaCompra         | 9       | Pear          | 78.053207829050               |
| 24         | MegaCompra         | 11      | Pitaya        | 77.940436585060               |
| 24         | MegaCompra         | 13      | Pomegranate   | 74.642551696690               |
| 24         | MegaCompra         | 3       | Carambola     | 67.797996997660               |
| 24         | MegaCompra         | 14      | Tomatoes      | 59.685892023450               |
| 24         | MegaCompra         | 15      | muskmelon     | 50.926336313600               |
| 24         | MegaCompra         | 10      | Persimmon     | 49.967901479260               |
| 26         | Mercado del Barrio | 4       | Guava         | 585.202946655820              |
| 26         | Mercado del Barrio | 1       | Apple         | 338.789978803700              |
| 26         | Mercado del Barrio | 5       | Kiwi          | 279.828005308190              |
| 26         | Mercado del Barrio | 6       | Mango         | 133.818982168460              |
| 26         | Mercado del Barrio | 2       | Banana        | 97.262744466760               |
| 26         | Mercado del Barrio | 9       | Pear          | 95.260683479840               |
| 26         | Mercado del Barrio | 7       | Orange        | 89.688265603530               |
| 26         | Mercado del Barrio | 11      | Pitaya        | 84.253501952420               |
| 26         | Mercado del Barrio | 8       | Peach         | 77.857957637850               |
| 26         | Mercado del Barrio | 13      | Pomegranate   | 76.932091690670               |
| 26         | Mercado del Barrio | 12      | Plum          | 71.379614475430               |
| 26         | Mercado del Barrio | 15      | muskmelon     | 71.250265205180               |
| 26         | Mercado del Barrio | 10      | Persimmon     | 67.770962974460               |
| 26         | Mercado del Barrio | 14      | Tomatoes      | 61.662919621160               |
| 26         | Mercado del Barrio | 3       | Carambola     | 51.373889250510               |
| 28         | SuperEconómico     | 4       | Guava         | 636.040377424490              |
| 28         | SuperEconómico     | 1       | Apple         | 368.930761584260              |
| 28         | SuperEconómico     | 5       | Kiwi          | 260.072664917900              |
| 28         | SuperEconómico     | 6       | Mango         | 138.678272196810              |
| 28         | SuperEconómico     | 7       | Orange        | 104.203948157790              |
| 28         | SuperEconómico     | 2       | Banana        | 93.991814029380               |
| 28         | SuperEconómico     | 9       | Pear          | 88.079978942710               |
| 28         | SuperEconómico     | 10      | Persimmon     | 80.708454328940               |
| 28         | SuperEconómico     | 11      | Pitaya        | 77.990732561690               |
| 28         | SuperEconómico     | 13      | Pomegranate   | 77.931035892860               |
| 28         | SuperEconómico     | 3       | Carambola     | 67.853503437120               |
| 28         | SuperEconómico     | 12      | Plum          | 67.206473172950               |
| 28         | SuperEconómico     | 8       | Peach         | 66.939153376280               |
| 28         | SuperEconómico     | 14      | Tomatoes      | 63.944284306660               |
| 28         | SuperEconómico     | 15      | muskmelon     | 62.166965607570               |
| 29         | SuperMercado Ideal | 4       | Guava         | 621.560310801790              |
| 29         | SuperMercado Ideal | 1       | Apple         | 341.004630924540              |
| 29         | SuperMercado Ideal | 5       | Kiwi          | 292.590295978250              |
| 29         | SuperMercado Ideal | 6       | Mango         | 120.620282413610              |
| 29         | SuperMercado Ideal | 8       | Peach         | 100.275168942990              |
| 29         | SuperMercado Ideal | 2       | Banana        | 99.190639479380               |
| 29         | SuperMercado Ideal | 7       | Orange        | 95.607430718080               |
| 29         | SuperMercado Ideal | 12      | Plum          | 84.741961649390               |
| 29         | SuperMercado Ideal | 9       | Pear          | 81.784851806140               |
| 29         | SuperMercado Ideal | 3       | Carambola     | 76.300247452640               |
| 29         | SuperMercado Ideal | 14      | Tomatoes      | 71.033204609870               |
| 29         | SuperMercado Ideal | 11      | Pitaya        | 69.655827812310               |
| 29         | SuperMercado Ideal | 13      | Pomegranate   | 65.004027631940               |
| 29         | SuperMercado Ideal | 10      | Persimmon     | 64.578369190220               |
| 29         | SuperMercado Ideal | 15      | muskmelon     | 62.781128805430               |
+------------+--------------------+---------+---------------+-------------------------------+
*/
-- Resuelto por Jaime


-- ------------------------------------------------------------------------------
-- 14: Para cada producto, calcular el porcentaje de beneficio
-- ------------------------------------------------------------------------------
SELECT  t.nombre,
    ROUND(SUM(v.precio_venta * v.peso / 1000),2) AS ingresos,
    ROUND(SUM(p.coste_inicial * v.peso / 1000),2) AS costes,
    ROUND(SUM((v.precio_venta - p.coste_inicial) * v.peso / 1000),2) AS beneficio,
    CONCAT(FORMAT(SUM((v.precio_venta - p.coste_inicial) * v.peso / 1000)
            /NULLIF(SUM(v.precio_venta * v.peso / 1000), 0)* 100,2),
        ' %') AS porcentaje_beneficio
FROM venta v
INNER JOIN producto p ON v.id_producto = p.id_producto
INNER JOIN tipo t ON p.id_tipo = t.id_tipo
GROUP BY t.nombre
ORDER BY porcentaje_beneficio DESC;
/*
RESULTADO OBTENIDO:
+-------------+----------+----------+-----------+----------------------+
| nombre      | ingresos | costes   | beneficio | porcentaje_beneficio |
+-------------+----------+----------+-----------+----------------------+
| Pomegranate | 2282.32  | 1269.38  | 964.20    | 42.25 %              |
| Persimmon   | 2172.79  | 1205.17  | 914.62    | 42.09 %              |
| Pitaya      | 2614.19  | 1449.12  | 1096.05   | 41.93 %              |
| Banana      | 3128.84  | 1755.54  | 1311.51   | 41.92 %              |
| Peach       | 2750.28  | 1535.10  | 1152.65   | 41.91 %              |
| Orange      | 3169.46  | 1760.30  | 1326.04   | 41.84 %              |
| Pear        | 3106.38  | 1732.50  | 1298.36   | 41.80 %              |
| Kiwi        | 8807.47  | 4951.65  | 3678.60   | 41.77 %              |
| Guava       | 20510.64 | 11521.38 | 8533.75   | 41.61 %              |
| muskmelon   | 2170.57  | 1215.65  | 902.97    | 41.60 %              |
| Mango       | 4320.26  | 2435.09  | 1793.64   | 41.52 %              |
| Apple       | 11641.33 | 6538.80  | 4827.41   | 41.47 %              |
| Carambola   | 2144.14  | 1207.80  | 888.47    | 41.44 %              |
| Plum        | 2376.05  | 1341.74  | 978.36    | 41.18 %              |
| Tomatoes    | 2216.88  | 1254.14  | 912.34    | 41.15 %              |
+-------------+----------+----------+-----------+----------------------+
*/
-- Resuelto por Jaime