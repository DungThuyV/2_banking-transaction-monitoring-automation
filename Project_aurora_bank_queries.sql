-- This file belongs to Dung V -> https://github.com/DungThuyV
-- CREATE DATABASE aurora_bank;
-- USE aurora_bank;
-- SELECT COUNT(*) FROM aurora_bank.banking_transactional_dataset

-- QUERY 1
SELECT DATE_FORMAT(TransactionDate, '%Y-%m') AS Month,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(Amount), 2) AS Total_Amount,
    ROUND(
        (SUM(Amount) - LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m'))) 
        / LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m')) * 100, 2
    ) AS MoM_Growth_Rate_Pct
FROM aurora_bank.banking_transactional_dataset
GROUP BY DATE_FORMAT(TransactionDate, '%Y-%m')
ORDER BY Month;


-- QUERY 2
-- Note: Tìm tháng có MoM Growth Rate thấp hơn -10% (drop bất thường)
SELECT * FROM (
    SELECT 
        DATE_FORMAT(TransactionDate, '%Y-%m') AS Month,
        COUNT(*) AS Total_Transactions,
        ROUND(SUM(Amount), 2) AS Total_Amount,
        ROUND(
            (SUM(Amount) - LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m'))) 
            / LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m')) * 100, 2
        ) AS MoM_Growth_Rate_Pct
    FROM aurora_bank.banking_transactional_dataset
    GROUP BY DATE_FORMAT(TransactionDate, '%Y-%m')
) AS monthly_data
WHERE MoM_Growth_Rate_Pct < -10
ORDER BY MoM_Growth_Rate_Pct ASC;


-- QUERY 3
SELECT 
    CustomerSegment,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(Amount), 2) AS Total_Amount,
    ROUND(AVG(Amount), 2) AS Avg_Transaction_Amount,
    ROUND(SUM(CreditCardFees + InsuranceFees + LatePaymentAmount), 2) AS Total_Revenue_Fees
FROM aurora_bank.banking_transactional_dataset
GROUP BY CustomerSegment
ORDER BY Total_Revenue_Fees DESC;


-- QUERY 4 : Transaction Volume theo Channel (ATM/Mobile/Branch)
SELECT 
    Channel,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(Amount), 2) AS Total_Amount,
    ROUND(AVG(Amount), 2) AS Avg_Amount,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS Volume_Pct
FROM aurora_bank.banking_transactional_dataset
GROUP BY Channel
ORDER BY Total_Transactions DESC;


-- QUERY 5 : Fee Revenue Analysis
SELECT 
    TransactionType,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(CreditCardFees), 2) AS Total_CreditCard_Fees,
    ROUND(SUM(InsuranceFees), 2) AS Total_Insurance_Fees,
    ROUND(SUM(LatePaymentAmount), 2) AS Total_Late_Payment,
    ROUND(SUM(CreditCardFees + InsuranceFees + LatePaymentAmount), 2) AS Total_Revenue
FROM aurora_bank.banking_transactional_dataset
GROUP BY TransactionType
ORDER BY Total_Revenue DESC;


-- QUERY 6: Automation: CREATE VIEW
-- VIEW 1: Tự động flag giao dịch có Late Payment
CREATE VIEW aurora_bank.vw_late_payment_alerts AS
SELECT 
    TransactionID,
    CustomerID,
    TransactionDate,
    TransactionType,
    Amount,
    LatePaymentAmount,
    CustomerSegment
FROM aurora_bank.banking_transactional_dataset
WHERE LatePaymentAmount > 0
ORDER BY LatePaymentAmount DESC;
-- RUN VIEW 1:
SELECT COUNT(*) FROM aurora_bank.vw_late_payment_alerts;

-- View 2
CREATE VIEW aurora_bank.vw_monthly_revenue_anomaly AS
SELECT * FROM (
    SELECT 
        DATE_FORMAT(TransactionDate, '%Y-%m') AS Month,
        COUNT(*) AS Total_Transactions,
        ROUND(SUM(Amount), 2) AS Total_Amount,
        ROUND(
            (SUM(Amount) - LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m'))) 
            / LAG(SUM(Amount)) OVER (ORDER BY DATE_FORMAT(TransactionDate, '%Y-%m')) * 100, 2
        ) AS MoM_Growth_Rate_Pct
    FROM aurora_bank.banking_transactional_dataset
    GROUP BY DATE_FORMAT(TransactionDate, '%Y-%m')
) AS monthly_data
WHERE MoM_Growth_Rate_Pct < -10;
-- RUN VIEW 2:
SELECT * FROM aurora_bank.vw_monthly_revenue_anomaly;
-- This file belongs to Dung V -> https://github.com/DungThuyV