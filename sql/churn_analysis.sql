CREATE DATABASE IF NOT EXISTS churn_project;
USE churn_project;

DROP TABLE IF EXISTS telco_churn;

CREATE TABLE telco_churn (
    customerID VARCHAR(20) NOT NULL,
    gender VARCHAR(10),
    SeniorCitizen TINYINT UNSIGNED,
    Partner VARCHAR(3),
    Dependents VARCHAR(3),
    tenure INT,
    PhoneService VARCHAR(3),
    MultipleLines VARCHAR(20),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(20),
    OnlineBackup VARCHAR(20),
    DeviceProtection VARCHAR(20),
    TechSupport VARCHAR(20),
    StreamingTV VARCHAR(20),
    StreamingMovies VARCHAR(20),
    Contract VARCHAR(20),
    PaperlessBilling VARCHAR(3),
    PaymentMethod VARCHAR(40),
    MonthlyCharges DECIMAL(10, 2),
    TotalCharges DECIMAL(10, 2) NULL,
    Churn VARCHAR(3),
    PRIMARY KEY (customerID)
);

/* ------------------------------------------------------------------
   1) Import the CSV file
   ------------------------------------------------------------------
   The path below is relative to the sql/ folder.
   If your SQL client uses a different working directory, adjust it.
   In MySQL / SQLyog, LOCAL INFILE must be enabled on the client side.
*/
LOAD DATA LOCAL INFILE '../data/Telco-Customer-Churn.csv'
INTO TABLE telco_churn
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    customerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents,
    tenure,
    PhoneService,
    MultipleLines,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,
    @TotalCharges,
    Churn
)
SET TotalCharges = NULLIF(TRIM(@TotalCharges), '');

/* ------------------------------------------------------------------
   2) Quick validation checks after import
   ------------------------------------------------------------------ */
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_rows,
    ROUND(AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100, 2) AS churn_rate
FROM telco_churn;

SELECT * FROM telco_churn LIMIT 5;

/* ------------------------------------------------------------------
   3) Business queries
   ------------------------------------------------------------------ */

-- Churn rate by contract type
SELECT
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100, 2) AS churn_rate
FROM telco_churn
GROUP BY Contract
ORDER BY churn_rate DESC;

-- Churn rate by tenure segment
SELECT
    CASE
        WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
        WHEN tenure BETWEEN 13 AND 48 THEN '13-48 months'
        ELSE '49+ months'
    END AS tenure_segment,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100, 2) AS churn_rate
FROM telco_churn
GROUP BY tenure_segment
ORDER BY churn_rate DESC;

-- Churn rate by monthly charge quartile
WITH monthly_charge_segments AS (
    SELECT
        customerID,
        MonthlyCharges,
        Churn,
        NTILE(4) OVER (ORDER BY MonthlyCharges) AS monthly_charge_quartile
    FROM telco_churn
)
SELECT
    monthly_charge_quartile,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100, 2) AS churn_rate
FROM monthly_charge_segments
GROUP BY monthly_charge_quartile
ORDER BY monthly_charge_quartile;

-- Optional extra query: churn rate by Internet service type
SELECT
    InternetService,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100, 2) AS churn_rate
FROM telco_churn
GROUP BY InternetService
ORDER BY churn_rate DESC;
