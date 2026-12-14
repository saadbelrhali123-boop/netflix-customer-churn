-- ============================================================================
-- Projet : Analyse du Churn Abonnés & Qualité des Données (Netflix)
-- SGBD   : MySQL Workbench
-- Tables : netflix_churn_enhanced, jupyter_dataset_raw_updated
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Étape A - Audit de qualité et contrôle d'intégrité
-- ----------------------------------------------------------------------------

-- 1. Contrôle du volume total et des identifiants uniques
SELECT
    COUNT(*) AS total_lignes,
    COUNT(DISTINCT customer_id) AS clients_uniques,
    COUNT(*) - COUNT(DISTINCT customer_id) AS ecart_id
FROM netflix_churn_enhanced;

-- 2. Détection des valeurs manquantes sur les variables critiques
SELECT
    SUM(CASE WHEN subscription_type IS NULL OR TRIM(subscription_type) = '' THEN 1 ELSE 0 END) AS null_formule,
    SUM(CASE WHEN churn_date IS NULL OR TRIM(churn_date) = '' THEN 1 ELSE 0 END) AS null_churn_date,
    SUM(CASE WHEN churn_reason IS NULL OR TRIM(churn_reason) = '' THEN 1 ELSE 0 END) AS null_churn_reason,
    SUM(CASE WHEN satisfaction_score IS NULL THEN 1 ELSE 0 END) AS null_satisfaction,
    SUM(CASE WHEN watch_hours IS NULL THEN 1 ELSE 0 END) AS null_watch_hours
FROM netflix_churn_enhanced;

-- ----------------------------------------------------------------------------
-- Étape B - Comparaison inter-tables et taux de churn par formule
-- ----------------------------------------------------------------------------

-- 1. Couverture et chevauchement des identifiants entre les deux sources
SELECT
    (SELECT COUNT(DISTINCT customer_id) FROM netflix_churn_enhanced) AS clients_netflix,
    (SELECT COUNT(DISTINCT customer_id) FROM jupyter_dataset_raw_updated) AS clients_jupyter,
    (
        SELECT COUNT(DISTINCT n.customer_id)
        FROM netflix_churn_enhanced n
        INNER JOIN jupyter_dataset_raw_updated j
            ON n.customer_id = j.customer_id
    ) AS clients_communs;

-- 2. Comparaison des taux de résiliation par formule d'abonnement
SELECT
    'netflix_enhanced' AS source_table,
    LOWER(TRIM(subscription_type)) AS formule,
    COUNT(*) AS nb_clients,
    ROUND(AVG(churned) * 100.0, 2) AS taux_churn_pct
FROM netflix_churn_enhanced
GROUP BY LOWER(TRIM(subscription_type))
UNION ALL
SELECT
    'jupyter_raw_updated' AS source_table,
    LOWER(TRIM(subscription_type)) AS formule,
    COUNT(*) AS nb_clients,
    ROUND(AVG(churned) * 100.0, 2) AS taux_churn_pct
FROM jupyter_dataset_raw_updated
GROUP BY LOWER(TRIM(subscription_type));

-- ----------------------------------------------------------------------------
-- Étape C - Analyse de l'ancienneté, de l'inactivité et des frictions
-- ----------------------------------------------------------------------------

-- 1. Churn et engagement selon les tranches d'ancienneté
SELECT
    CASE
        WHEN tenure_months < 6 THEN '01. < 6 mois'
        WHEN tenure_months < 12 THEN '02. 6-11 mois'
        WHEN tenure_months < 24 THEN '03. 12-23 mois'
        ELSE '04. 24+ mois'
    END AS tranche_anciennete,
    COUNT(*) AS nb_clients,
    ROUND(AVG(churned) * 100.0, 2) AS taux_churn_pct,
    ROUND(AVG(watch_hours), 2) AS heures_visionnage_moy,
    ROUND(AVG(last_login_days), 1) AS jours_inactivite_moy
FROM netflix_churn_enhanced
GROUP BY 1
ORDER BY 1;

-- 2. Impact des incidents de paiement et des sollicitations support
SELECT
    CASE
        WHEN payment_failures > 0 THEN 'Avec échec paiement'
        ELSE 'Aucun échec'
    END AS statut_paiement,
    CASE
        WHEN support_tickets >= 2 THEN '2+ tickets support'
        ELSE '< 2 tickets'
    END AS niveau_tickets,
    COUNT(*) AS nb_clients,
    ROUND(AVG(churned) * 100.0, 2) AS taux_churn_pct
FROM netflix_churn_enhanced
GROUP BY 1, 2
ORDER BY taux_churn_pct DESC;

-- ----------------------------------------------------------------------------
-- Étape D - Vue analytique normalisée (prête pour Power BI / Python)
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW v_netflix_churn_clean AS
SELECT
    customer_id,
    age,
    TRIM(gender) AS gender,
    TRIM(country) AS country,
    TRIM(region) AS region,
    signup_date,
    tenure_months,
    COALESCE(NULLIF(LOWER(TRIM(subscription_type)), ''), 'unknown') AS subscription_type_clean,
    monthly_fee,
    promo_used,
    discount_percent,
    TRIM(acquisition_channel) AS acquisition_channel,
    TRIM(payment_method) AS payment_method,
    auto_renew,
    payment_failures,
    device,
    number_of_profiles,
    favorite_genre,
    watch_hours,
    avg_watch_time_per_day,
    avg_session_minutes,
    sessions_per_month,
    last_login_days,
    support_tickets,
    satisfaction_score,
    lifetime_revenue,
    churned,
    churn_date,
    COALESCE(NULLIF(TRIM(churn_reason), ''), 'Not churned / Not specified') AS churn_reason_clean
FROM netflix_churn_enhanced;