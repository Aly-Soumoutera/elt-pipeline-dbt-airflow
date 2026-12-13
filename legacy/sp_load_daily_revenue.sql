/* ==================================================================
   EXEMPLE ILLUSTRATIF (données et noms synthétiques)
   Procédure stockée de type "legacy", telle qu'on en rencontre avant
   une migration vers dbt. Elle sert de point de comparaison avec le
   modèle dbt fct_daily_revenue (voir docs/refactoring.md).
   Aucun code ni aucune donnée client n'est repris ici.
   ================================================================== */
CREATE OR ALTER PROCEDURE dbo.sp_load_daily_revenue
AS
BEGIN
    SET NOCOUNT ON;

    -- Rechargement complet, sans contrôle préalable
    TRUNCATE TABLE dbo.daily_revenue;

    -- Nettoyage et agrégation mélangés dans une seule requête
    INSERT INTO dbo.daily_revenue (order_date, revenue, nb_orders)
    SELECT
        CAST(o.order_date AS DATE)     AS order_date,
        SUM(CAST(o.amount AS DECIMAL(18, 2))) AS revenue,
        COUNT(*)                       AS nb_orders
    FROM dbo.orders AS o
    WHERE LOWER(LTRIM(RTRIM(o.status))) = 'completed'
    GROUP BY CAST(o.order_date AS DATE);

    -- Pas de test d'unicité, pas de contrôle des valeurs nulles,
    -- pas de documentation, pas de lignage : les erreurs sont
    -- découvertes par les utilisateurs en aval.
END;
GO
