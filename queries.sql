-- Product analytics case study: Google Merchandise Store (GA4 obfuscated sample, BigQuery public data)
-- Data: bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*  (1 Nov 2020 - 31 Jan 2021)
-- Run in the BigQuery console (free Sandbox mode is enough). Author: Ayush Singh

-- 1. How big is the data?
SELECT
  COUNT(*) AS total_events,
  COUNT(DISTINCT user_pseudo_id) AS unique_users,
  COUNT(DISTINCT event_date) AS days
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;

-- 2. Purchase funnel: how many users reached each step?
SELECT
  COUNT(DISTINCT user_pseudo_id) AS step1_all_visitors,
  COUNT(DISTINCT IF(event_name = 'view_item', user_pseudo_id, NULL)) AS step2_viewed_product,
  COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS step3_added_to_cart,
  COUNT(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS step4_started_checkout,
  COUNT(DISTINCT IF(event_name = 'add_shipping_info', user_pseudo_id, NULL)) AS step5_added_shipping,
  COUNT(DISTINCT IF(event_name = 'add_payment_info', user_pseudo_id, NULL)) AS step6_added_payment,
  COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS step7_purchased
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;

-- 3. Funnel by device: is the payment drop worse on mobile?
SELECT
  device.category AS device,
  COUNT(DISTINCT user_pseudo_id) AS visitors,
  COUNT(DISTINCT IF(event_name = 'view_item', user_pseudo_id, NULL)) AS viewed_product,
  COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS added_to_cart,
  COUNT(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS started_checkout,
  COUNT(DISTINCT IF(event_name = 'add_shipping_info', user_pseudo_id, NULL)) AS added_shipping,
  COUNT(DISTINCT IF(event_name = 'add_payment_info', user_pseudo_id, NULL)) AS added_payment,
  COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS purchased
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY device
ORDER BY visitors DESC;

-- 4. Weekly cohort retention: what % of new users came back 1, 2 and 4 weeks later?
WITH user_weeks AS (
  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), WEEK(MONDAY)) AS week
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
),
first_week AS (
  SELECT user_pseudo_id, MIN(week) AS cohort_week
  FROM user_weeks
  GROUP BY user_pseudo_id
)
SELECT
  f.cohort_week,
  COUNT(DISTINCT f.user_pseudo_id) AS new_users,
  ROUND(100 * COUNT(DISTINCT IF(DATE_DIFF(u.week, f.cohort_week, DAY) = 7, u.user_pseudo_id, NULL)) / COUNT(DISTINCT f.user_pseudo_id), 1) AS back_week1_pct,
  ROUND(100 * COUNT(DISTINCT IF(DATE_DIFF(u.week, f.cohort_week, DAY) = 14, u.user_pseudo_id, NULL)) / COUNT(DISTINCT f.user_pseudo_id), 1) AS back_week2_pct,
  ROUND(100 * COUNT(DISTINCT IF(DATE_DIFF(u.week, f.cohort_week, DAY) = 28, u.user_pseudo_id, NULL)) / COUNT(DISTINCT f.user_pseudo_id), 1) AS back_week4_pct
FROM first_week f
JOIN user_weeks u USING (user_pseudo_id)
GROUP BY f.cohort_week
ORDER BY f.cohort_week;

-- 5. Which traffic sources bring visitors who buy? (source that first brought the user)
SELECT
  traffic_source.medium AS source_type,
  COUNT(DISTINCT user_pseudo_id) AS visitors,
  COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS buyers,
  ROUND(100 * COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) / COUNT(DISTINCT user_pseudo_id), 2) AS buy_rate_pct
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY source_type
ORDER BY visitors DESC;
