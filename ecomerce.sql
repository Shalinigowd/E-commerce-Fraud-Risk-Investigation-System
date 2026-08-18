CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm NUMERIC
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value NUMERIC(12,2)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat NUMERIC,
    geolocation_lng NUMERIC,
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);

SELECT COUNT(*) FROM customers;

SELECT COUNT(*) FROM orders;

SELECT COUNT(*) FROM sellers;

SELECT COUNT(*) FROM products;

SELECT COUNT(*) FROM order_items;

SELECT COUNT(*) FROM order_payments;

SELECT COUNT(*) FROM order_reviews;


SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


SELECT
    COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'canceled';

SELECT
    COUNT(*) AS delayed_orders
FROM orders
WHERE order_delivered_customer_date >
      order_estimated_delivery_date;

SELECT
    order_id,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    EXTRACT(
        DAY FROM
        (order_delivered_customer_date -
         order_estimated_delivery_date)
    ) AS delay_days
FROM orders
WHERE order_delivered_customer_date >
      order_estimated_delivery_date
ORDER BY delay_days DESC;


SELECT
    order_id,
    SUM(price + freight_value) AS order_value
FROM order_items
GROUP BY order_id
ORDER BY order_value DESC
LIMIT 20;


SELECT
    customer_id,
    COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
ORDER BY order_count DESC
LIMIT 20;


SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews;



SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_timestamp,
    oi.product_id,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    p.payment_type,
    p.payment_value,
    s.seller_city,
    s.seller_state
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN order_payments p
    ON o.order_id = p.order_id
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
LIMIT 20;



CREATE OR REPLACE VIEW order_investigation AS

WITH order_value AS (
    SELECT
        order_id,
        SUM(price) AS product_value,
        SUM(freight_value) AS freight_value,
        SUM(price + freight_value) AS order_value
    FROM order_items
    GROUP BY order_id
),

payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value,
        COUNT(*) AS payment_count,
        STRING_AGG(DISTINCT payment_type, ', ') AS payment_types
    FROM order_payments
    GROUP BY order_id
),

customer_behavior AS (
    SELECT
        customer_id,
        COUNT(*) AS customer_order_count
    FROM orders
    GROUP BY customer_id
),

review_summary AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM order_reviews
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,

    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    ov.product_value,
    ov.freight_value,
    ov.order_value,

    CASE
        WHEN ov.order_value > 0
        THEN ROUND(
            (ov.freight_value / ov.order_value) * 100,
            2
        )
        ELSE 0
    END AS freight_percentage,

    ps.total_payment_value,
    ps.payment_count,
    ps.payment_types,

    cb.customer_order_count,

    rs.average_review_score,

    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
        THEN TRUE
        ELSE FALSE
    END AS is_delayed,

    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
        THEN EXTRACT(
            DAY FROM
            o.order_delivered_customer_date -
            o.order_estimated_delivery_date
        )
        ELSE 0
    END AS delay_days

FROM orders o

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN order_value ov
    ON o.order_id = ov.order_id

LEFT JOIN payment_summary ps
    ON o.order_id = ps.order_id

LEFT JOIN customer_behavior cb
    ON o.customer_id = cb.customer_id

LEFT JOIN review_summary rs
    ON o.order_id = rs.order_id;


SELECT *
FROM order_investigation
LIMIT 20;


SELECT
    order_id,
    customer_id,
    order_value,
    freight_percentage,
    customer_order_count,
    average_review_score,
    delay_days
FROM order_investigation
WHERE
       freight_percentage > 30
    OR delay_days > 7
    OR customer_order_count > 10
    OR average_review_score <= 2
ORDER BY order_value DESC
LIMIT 50;


CREATE OR REPLACE VIEW risk_investigation AS

SELECT
    oi.*,

    -- Individual risk indicators

    CASE
        WHEN oi.freight_percentage > 30 THEN 15
        ELSE 0
    END AS freight_risk,

    CASE
        WHEN oi.delay_days > 7 THEN 20
        ELSE 0
    END AS delivery_risk,

    CASE
        WHEN oi.customer_order_count > 10 THEN 15
        ELSE 0
    END AS customer_frequency_risk,

    CASE
        WHEN oi.average_review_score <= 2 THEN 15
        ELSE 0
    END AS review_risk,

    CASE
        WHEN oi.payment_count > 2 THEN 15
        ELSE 0
    END AS payment_risk,

    -- Total risk score

    (
        CASE
            WHEN oi.freight_percentage > 30 THEN 15
            ELSE 0
        END

        +

        CASE
            WHEN oi.delay_days > 7 THEN 20
            ELSE 0
        END

        +

        CASE
            WHEN oi.customer_order_count > 10 THEN 15
            ELSE 0
        END

        +

        CASE
            WHEN oi.average_review_score <= 2 THEN 15
            ELSE 0
        END

        +

        CASE
            WHEN oi.payment_count > 2 THEN 15
            ELSE 0
        END
    ) AS risk_score

FROM order_investigation oi;


SELECT
    order_id,
    order_value,
    freight_percentage,
    delay_days,
    customer_order_count,
    average_review_score,
    payment_count,
    risk_score
FROM risk_investigation
ORDER BY risk_score DESC
LIMIT 20;


CREATE OR REPLACE VIEW risk_cases AS

SELECT
    *,
    
    CASE
        WHEN risk_score >= 61 THEN 'HIGH'
        WHEN risk_score >= 31 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_level,

    CASE
        WHEN risk_score >= 61 THEN 'Detailed Investigation'
        WHEN risk_score >= 31 THEN 'Manual Review'
        ELSE 'Monitor'
    END AS recommended_action

FROM risk_investigation;


SELECT
    order_id,
    customer_id,
    order_value,
    risk_score,
    risk_level,
    recommended_action
FROM risk_cases
WHERE risk_level = 'HIGH'
ORDER BY risk_score DESC;


SELECT
    order_id,
    risk_score,

    CONCAT_WS(
        ', ',

        CASE
            WHEN freight_risk > 0
            THEN 'High Freight'
        END,

        CASE
            WHEN delivery_risk > 0
            THEN 'Delivery Delay'
        END,

        CASE
            WHEN customer_frequency_risk > 0
            THEN 'High Customer Order Frequency'
        END,

        CASE
            WHEN review_risk > 0
            THEN 'Poor Review Pattern'
        END,

        CASE
            WHEN payment_risk > 0
            THEN 'Multiple Payment Records'
        END

    ) AS risk_reason

FROM risk_investigation
ORDER BY risk_score DESC
LIMIT 50;

CREATE TABLE investigation_cases (
    case_id SERIAL PRIMARY KEY,
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    risk_score INT,
    risk_level VARCHAR(20),
    risk_reason TEXT,
    recommended_action TEXT,
    investigation_status VARCHAR(30) DEFAULT 'OPEN',
    priority VARCHAR(20),
    assigned_investigator VARCHAR(100),
    escalation_flag BOOLEAN DEFAULT FALSE,
    investigation_start TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    investigation_end TIMESTAMP,
    resolution TEXT,
    root_cause TEXT
);


SELECT *
FROM investigation_cases
ORDER BY risk_score DESC;


ALTER TABLE investigation_cases
ADD COLUMN root_cause_category VARCHAR(50);


UPDATE investigation_cases
SET root_cause_category =
    CASE
        WHEN risk_reason ILIKE '%High Freight%'
            THEN 'Logistics / Freight'

        WHEN risk_reason ILIKE '%Delivery Delay%'
            THEN 'Delivery / Operations'

        WHEN risk_reason ILIKE '%High Customer Order Frequency%'
            THEN 'Customer Behaviour'

        WHEN risk_reason ILIKE '%Poor Review%'
            THEN 'Customer Experience'

        WHEN risk_reason ILIKE '%Payment%'
            THEN 'Payment Behaviour'

        ELSE 'Other'
    END;

SELECT
    root_cause_category,
    COUNT(*) AS case_count
FROM investigation_cases
GROUP BY root_cause_category
ORDER BY case_count DESC;


SELECT
    root_cause_category,
    COUNT(*) AS total_cases,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_cases
FROM investigation_cases
GROUP BY root_cause_category
ORDER BY total_cases DESC;


SELECT
    i.seller_id,
    COUNT(DISTINCT oi.order_id) AS delayed_orders,
    ROUND(AVG(oi.delay_days), 2) AS avg_delay_days
FROM order_investigation oi
JOIN order_items i
    ON oi.order_id = i.order_id
WHERE oi.delay_days > 0
GROUP BY i.seller_id
ORDER BY delayed_orders DESC
LIMIT 20;


SELECT
    i.seller_id,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(AVG(oi.freight_percentage), 2) AS avg_freight_percentage
FROM order_investigation oi
JOIN order_items i
    ON oi.order_id = i.order_id
GROUP BY i.seller_id
HAVING AVG(oi.freight_percentage) > 20
ORDER BY avg_freight_percentage DESC;



ALTER TABLE investigation_cases
ADD COLUMN sla_hours INT DEFAULT 24;

ALTER TABLE investigation_cases
ADD COLUMN sla_deadline TIMESTAMP;

ALTER TABLE investigation_cases
ADD COLUMN tat_hours NUMERIC(10,2);

ALTER TABLE investigation_cases
ADD COLUMN sla_status VARCHAR(30);


UPDATE investigation_cases
SET sla_deadline =
    investigation_start +
    (sla_hours * INTERVAL '1 hour');

UPDATE investigation_cases
SET tat_hours =
    EXTRACT(
        EPOCH FROM
        (investigation_end - investigation_start)
    ) / 3600
WHERE investigation_end IS NOT NULL;


UPDATE investigation_cases
SET sla_status =
    CASE
        WHEN investigation_end IS NULL
             AND CURRENT_TIMESTAMP > sla_deadline
            THEN 'SLA BREACHED'

        WHEN investigation_end IS NOT NULL
             AND investigation_end <= sla_deadline
            THEN 'WITHIN SLA'

        WHEN investigation_end IS NOT NULL
             AND investigation_end > sla_deadline
            THEN 'SLA BREACHED'

        ELSE 'OPEN'
    END;


SELECT
    sla_status,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY sla_status;

SELECT
    ROUND(
        COUNT(*) FILTER (
            WHERE sla_status = 'WITHIN SLA'
        ) * 100.0 /
        NULLIF(
            COUNT(*) FILTER (
                WHERE investigation_end IS NOT NULL
            ), 0
        ),
        2
    ) AS sla_compliance_percentage
FROM investigation_cases;


UPDATE investigation_cases
SET escalation_flag = TRUE
WHERE risk_score >= 75;


SELECT
    risk_level,
    escalation_flag,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY risk_level, escalation_flag
ORDER BY risk_level;

UPDATE investigation_cases
SET investigation_status = 'UNDER REVIEW'
WHERE risk_score >= 61;


UPDATE investigation_cases
SET
    investigation_status = 'RESOLVED',
    investigation_end = CURRENT_TIMESTAMP,
    resolution = 'Investigation completed',
    root_cause = 'Operational process variance'
WHERE case_id = 1;


SELECT COUNT(*)
FROM order_investigation;

SELECT COUNT(*)
FROM risk_cases;

SELECT COUNT(*)
FROM investigation_cases;

SELECT
    risk_level,
    COUNT(*) AS cases
FROM risk_cases
GROUP BY risk_level
ORDER BY risk_level;

SELECT COUNT(*) AS total_cases
FROM investigation_cases WHERE risk_score >= 31;

INSERT INTO investigation_cases (
    order_id,
    customer_id,
    risk_score,
    risk_level,
    risk_reason,
    recommended_action,
    priority
)

SELECT
    order_id,
    customer_id,
    risk_score,
    risk_level,

    CONCAT_WS(
        ', ',
        CASE WHEN freight_risk > 0 THEN 'High Freight' END,
        CASE WHEN delivery_risk > 0 THEN 'Delivery Delay' END,
        CASE WHEN customer_frequency_risk > 0
             THEN 'High Customer Order Frequency' END,
        CASE WHEN review_risk > 0
             THEN 'Poor Review Pattern' END,
        CASE WHEN payment_risk > 0
             THEN 'Multiple Payment Records' END
    ),

    recommended_action,

    CASE
        WHEN risk_score >= 61 THEN 'HIGH'
        WHEN risk_score >= 31 THEN 'MEDIUM'
        ELSE 'LOW'
    END

FROM risk_cases
WHERE risk_score >= 31;

SELECT
    risk_level,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY risk_level
ORDER BY risk_level;


UPDATE investigation_cases
SET root_cause_category =
    CASE
        WHEN risk_reason ILIKE '%High Freight%'
            THEN 'Logistics / Freight'

        WHEN risk_reason ILIKE '%Delivery Delay%'
            THEN 'Delivery / Operations'

        WHEN risk_reason ILIKE '%High Customer Order Frequency%'
            THEN 'Customer Behaviour'

        WHEN risk_reason ILIKE '%Poor Review%'
            THEN 'Customer Experience'

        WHEN risk_reason ILIKE '%Payment%'
            THEN 'Payment Behaviour'

        ELSE 'Other'
    END;

SELECT
    root_cause_category,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY root_cause_category
ORDER BY cases DESC;


UPDATE investigation_cases
SET escalation_flag = TRUE,
    investigation_status = 'ESCALATED'
WHERE risk_score >= 75;

SELECT
    escalation_flag,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY escalation_flag;


SELECT
    escalation_flag,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY escalation_flag;

SELECT
    case_id,
    risk_score,
    risk_level,
    escalation_flag
FROM investigation_cases
ORDER BY risk_score DESC
LIMIT 10;


UPDATE investigation_cases
SET
    escalation_flag = TRUE,
    investigation_status = 'ESCALATED'
WHERE risk_level = 'HIGH';

SELECT
    risk_level,
    escalation_flag,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY risk_level, escalation_flag
ORDER BY risk_level;


SELECT
    case_id,
    order_id,
    risk_score,
    risk_level,
    escalation_flag,
    investigation_status
FROM investigation_cases
WHERE risk_level = 'HIGH';


SELECT
    case_id,
    risk_score,
    risk_level,
    investigation_start,
    investigation_end,
    sla_deadline,
    sla_status
FROM investigation_cases
WHERE risk_level = 'HIGH'
ORDER BY risk_score DESC;

UPDATE investigation_cases
SET
    investigation_start = CURRENT_TIMESTAMP - INTERVAL '5 hours',
    investigation_end = CURRENT_TIMESTAMP - INTERVAL '2 hours',
    sla_hours = 24
WHERE risk_level = 'HIGH';

UPDATE investigation_cases
SET
    sla_deadline = investigation_start + (sla_hours * INTERVAL '1 hour');

	UPDATE investigation_cases
SET
    sla_status =
        CASE
            WHEN investigation_end <= sla_deadline
                THEN 'WITHIN SLA'
            ELSE 'SLA BREACHED'
        END,
    investigation_status = 'RESOLVED'
WHERE risk_level = 'HIGH';


SELECT
    investigation_status,
    sla_status,
    COUNT(*) AS cases
FROM investigation_cases
GROUP BY investigation_status, sla_status;