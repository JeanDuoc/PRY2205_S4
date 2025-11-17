-- CASO 1: Listado de Trabajadores

SELECT
    UPPER(e.NOMBRES || ' ' || e.APELLIDO_PATERNO || ' ' || e.APELLIDO_MATERNO)
        AS "Nombre Completo",
    e.RUT AS "RUT Trabajador",
    e.CARGO AS "Cargo",
    r.NOMBRE_REGION AS "Región",
    '$' || TO_CHAR(e.SUELDO_BASE, 'FM999G999G999') AS "Sueldo Base"
FROM EMPLEADO e
JOIN REGION r ON e.ID_REGION = r.ID_REGION
WHERE e.SUELDO_BASE BETWEEN 650000 AND 3000000
ORDER BY r.NOMBRE_REGION DESC, e.SUELDO_BASE ASC;
-- CASO 2: Listado de Cajeros

SELECT
    e.RUT AS "RUT Trabajador",
    INITCAP(e.NOMBRES || ' ' || e.APELLIDO_PATERNO) AS "Nombre Trabajador",
    COUNT(t.NRO_TICKET) AS "Total Tickets",
    '$' || TO_CHAR(SUM(t.MONTO_TICKET), 'FM999G999G999') AS "Total Vendido",
    '$' || TO_CHAR(SUM(NVL(c.VALOR_COMISION,0)), 'FM999G999G999') AS "Comisión Total",
    e.CARGO AS "Cargo",
    r.NOMBRE_REGION AS "Región"
FROM EMPLEADO e
JOIN TICKETS_CONCIERTO t ON e.RUT = t.NUMRUT_T
LEFT JOIN COMISIONES_TICKET c ON t.NRO_TICKET = c.NRO_TICKET
JOIN REGION r ON e.ID_REGION = r.ID_REGION
WHERE e.CARGO LIKE '%Vendedor%'
GROUP BY
    e.RUT, e.NOMBRES, e.APELLIDO_PATERNO,
    e.CARGO, r.NOMBRE_REGION
HAVING SUM(t.MONTO_TICKET) > 50000
ORDER BY SUM(t.MONTO_TICKET) DESC;
-- CASO 3: Listado de Bonificaciones

SELECT
    e.RUT AS "RUT Trabajad",
    INITCAP(e.NOMBRES || ' ' || e.APELLIDO_PATERNO || ' ' || e.APELLIDO_MATERNO)
        AS "Nombre Trabajador",
    EXTRACT(YEAR FROM e.FECHA_CONTRATO) AS "Año Ingreso",
    (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM e.FECHA_CONTRATO))
        AS "Antigüedad (Años)",
    s.NOMBRE AS "Isapre",
    a.NOMBRE AS "AFP",
    '$' || TO_CHAR(e.SUELDO_BASE, 'FM999G999G999') AS "Sueldo",
    CASE 
        WHEN UPPER(s.NOMBRE) = 'FONASA'
            THEN '$' || TO_CHAR(ROUND(e.SUELDO_BASE * 0.01, 0), 'FM999G999G999')
        ELSE '$0'
    END AS "Bono Fonasa",
    CASE
        WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM e.FECHA_CONTRATO)) <= 40
            THEN '$' || TO_CHAR(ROUND(e.SUELDO_BASE * 0.10, 0), 'FM999G999G999')
        ELSE
            '$' || TO_CHAR(ROUND(e.SUELDO_BASE * 0.15, 0), 'FM999G999G999')
    END AS "Bono Antigüedad"
FROM EMPLEADO e
LEFT JOIN PREVISION_SALUD s ON e.ID_SALUD = s.ID_SALUD
LEFT JOIN AFP a ON e.ID_AFP = a.ID_AFP
ORDER BY e.RUT ASC;


