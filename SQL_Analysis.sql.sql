#Which transformer has the highest total energy loss (kWh)?
#What are the total input energy and output energy for each transformer?
#Which location has the highest total energy loss (kWh)?
SELECT
    transformer_id,
    location,
    SUM(input_energy_kwh) AS total_input_kwh,
    SUM(output_energy_kwh) AS total_output_kwh,
    SUM(energy_loss_kwh) AS total_energy_loss_kwh
FROM energy_distribution
GROUP BY
    transformer_id,
    location
ORDER BY
    total_energy_loss_kwh DESC;

#Which transformer has the highest overall energy loss percentage?

SELECT
    transformer_id,
    location,
    ROUND(
        SUM(energy_loss_kwh) /
        NULLIF(SUM(input_energy_kwh), 0) * 100,
        2
    ) AS overall_loss_percentage
FROM energy_distribution
GROUP BY
    transformer_id,
    location
ORDER BY
    overall_loss_percentage DESC;

SELECT
    location,
    SUM(input_energy_kwh) AS total_input_kwh,
    SUM(output_energy_kwh) AS total_output_kwh,
    SUM(energy_loss_kwh) AS total_loss_kwh
FROM energy_distribution
GROUP BY location
ORDER BY total_loss_kwh DESC;

# Which location has the highest energy loss percentage?

SELECT
    location,
    ROUND(
        SUM(energy_loss_kwh) /
        NULLIF(SUM(input_energy_kwh), 0) * 100,
        2
    ) AS loss_percentage
FROM energy_distribution
GROUP BY location
ORDER BY loss_percentage DESC;


# How does energy loss change month by month?
# Which month has the highest total energy loss?
# Which month has the highest energy loss percentage?


SELECT
    month,
    SUM(input_energy_kwh) AS total_input_kwh,
    SUM(energy_loss_kwh) AS total_loss_kwh,
    ROUND(
        SUM(energy_loss_kwh) /
        NULLIF(SUM(input_energy_kwh), 0) * 100,
        2
    ) AS loss_percentage
FROM energy_distribution
GROUP BY month
ORDER BY month;

# What is the average loading percentage of each transformer?
# What is the maximum loading percentage recorded for each transformer?
# Which transformers have readings above 100% loading?
 
SELECT
    transformer_id,
    location,
    ROUND(AVG(loading_percentage), 2) AS avg_loading_percentage,
    ROUND(MAX(loading_percentage), 2) AS max_loading_percentage,
    COUNT(*) FILTER (
        WHERE loading_percentage > 100
    ) AS overload_readings
FROM electrical_readings
GROUP BY
    transformer_id,
    location
ORDER BY
    max_loading_percentage DESC;

# Which outage cause category has the highest number of outages?
# Which outage cause category affects the most customers?
# Which outage cause category has the highest average outage duration?
# Which outage cause category has the highest total outage duration?

SELECT
    cause_category,
    COUNT(*) AS total_outages,
    SUM(customers_affected) AS total_customers_affected,
    ROUND(AVG(duration_hours), 2) AS avg_duration_hours,
    ROUND(SUM(duration_hours), 2) AS total_duration_hours
FROM outage_records
WHERE duration_hours > 0
GROUP BY cause_category
ORDER BY total_outages DESC;

# Which maintenance activity is performed most frequently?
# Which maintenance activity has the highest total cost?

SELECT
    maintenance_type,
    COUNT(*) AS total_maintenance,
    SUM(cost_inr) AS total_cost_inr,
    ROUND(AVG(cost_inr), 2) AS average_cost_inr
FROM maintenance_records
GROUP BY maintenance_type
ORDER BY total_cost_inr DESC;

#Which transformers have the highest maintenance expenditure?

SELECT
    transformer_id,
    COUNT(*) AS maintenance_count,
    SUM(cost_inr) AS total_maintenance_cost
FROM maintenance_records
GROUP BY transformer_id
ORDER BY total_maintenance_cost DESC;

#How many overload readings does each transformer have?
# Which transformer has the most overload readings?
# Which transformer has the highest outage duration?
# Which transformer has the highest maintenance cost?
# Which transformers show warning signs across multiple performance indicators?
# Which transformers have the highest number of outages?


WITH loading AS (
    SELECT
        transformer_id,
        ROUND(AVG(loading_percentage), 2) AS avg_loading_pct,
        ROUND(MAX(loading_percentage), 2) AS max_loading_pct,
        COUNT(*) FILTER (
            WHERE loading_percentage > 100
        ) AS overload_readings
    FROM electrical_readings
    GROUP BY transformer_id
),

energy AS (
    SELECT
        transformer_id,
        ROUND(SUM(energy_loss_kwh), 2) AS total_loss_kwh,
        ROUND(
            SUM(energy_loss_kwh) /
            NULLIF(SUM(input_energy_kwh), 0) * 100,
            2
        ) AS loss_pct
    FROM energy_distribution
    GROUP BY transformer_id
),

outages AS (
    SELECT
        transformer_id,
        COUNT(*) AS outage_count,
        ROUND(SUM(duration_hours), 2) AS outage_hours
    FROM outage_records
    WHERE duration_hours > 0
    GROUP BY transformer_id
),

maintenance AS (
    SELECT
        transformer_id,
        COUNT(*) AS maintenance_count,
        SUM(cost_inr) AS maintenance_cost
    FROM maintenance_records
    GROUP BY transformer_id
)

SELECT
    tm.transformer_id,
    tm.location,
    tm.capacity_kva,
    l.avg_loading_pct,
    l.max_loading_pct,
    l.overload_readings,
    e.total_loss_kwh,
    e.loss_pct,
    o.outage_count,
    o.outage_hours,
    m.maintenance_count,
    m.maintenance_cost

FROM transformer_master tm

LEFT JOIN loading l
    ON tm.transformer_id = l.transformer_id

LEFT JOIN energy e
    ON tm.transformer_id = e.transformer_id

LEFT JOIN outages o
    ON tm.transformer_id = o.transformer_id

LEFT JOIN maintenance m
    ON tm.transformer_id = m.transformer_id

ORDER BY e.loss_pct DESC;