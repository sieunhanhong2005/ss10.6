USE rikkei_clinic_db;
CREATE INDEX idx_patient_vitals_time ON vitals_logs(patient_id, record_time);
CREATE VIEW er_dashboard_view AS
SELECT 
    p.patient_id,
    p.full_name,
    p.room_number,
    IFNULL(CAST(v.heart_rate AS CHAR), 'Pending') AS hr_display,
    CASE 
        WHEN v.heart_rate IS NULL THEN 'UNKNOWN'
        WHEN v.heart_rate > 120 OR v.heart_rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS urgency_level,
    v.record_time AS last_update
FROM patients p
LEFT JOIN (
    SELECT vl.patient_id, vl.heart_rate, vl.record_time
    FROM vitals_logs vl
    INNER JOIN (
        SELECT patient_id, MAX(record_time) AS max_time
        FROM vitals_logs
        GROUP BY patient_id
    ) latest ON vl.patient_id = latest.patient_id AND vl.record_time = latest.max_time
) v ON p.patient_id = v.patient_id;
SELECT patient_id, full_name, room_number, hr_display, urgency_level, last_update 
FROM er_dashboard_view;
UPDATE er_dashboard_view 
SET hr_display = '90' 
WHERE patient_id = 1;