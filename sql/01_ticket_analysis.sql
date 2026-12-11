-- ============================================================================
-- IT Support Ticket Analysis
-- Database: SQLite (data/tickets.db) | Table: tickets
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. Timestamp Quality Audit (check before trusting any resolution-time metric)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_tickets,
    SUM(CASE WHEN created_at IS NULL THEN 1 ELSE 0 END) AS missing_created_at,
    SUM(CASE WHEN resolved_at IS NULL THEN 1 ELSE 0 END) AS missing_resolved_at,
    SUM(CASE WHEN resolved_at IS NOT NULL AND resolved_at < created_at THEN 1 ELSE 0 END) AS resolved_before_created,
    ROUND(MIN((julianday(resolved_at) - julianday(created_at)) * 24), 2) AS min_wallclock_hours,
    ROUND(MAX((julianday(resolved_at) - julianday(created_at)) * 24), 2) AS max_wallclock_hours,
    ROUND(MIN(resolution_time_hours), 2) AS min_active_hours,
    ROUND(MAX(resolution_time_hours), 2) AS max_active_hours
FROM tickets;


-- ----------------------------------------------------------------------
-- 2. Ticket Volume by Category, Department (assigned_team), and Priority
-- ----------------------------------------------------------------------
SELECT
    category,
    assigned_team,
    priority,
    COUNT(*) AS ticket_count
FROM tickets
GROUP BY category, assigned_team, priority
ORDER BY ticket_count DESC;


-- ---------------------------------------------------
-- 3. Monthly Ticket Volume with Month-on-Month Change 
-- ---------------------------------------------------
WITH monthly_volume AS (
    SELECT
        strftime('%Y-%m', created_at) AS month,
        COUNT(*) AS tickets
    FROM tickets
    WHERE created_at IS NOT NULL
    GROUP BY 1
)
SELECT
    month,
    tickets,
    tickets - LAG(tickets) OVER (ORDER BY month) AS change_vs_prev_month
FROM monthly_volume
ORDER BY month;


-- ----------------------------------------------------------------------------
-- 4. Resolution Time by Priority (Valid Timestamps Only)
-- ----------------------------------------------------------------------------
SELECT
    priority,
    COUNT(*) AS resolved_tickets,
    ROUND(AVG((julianday(resolved_at) - julianday(created_at)) * 24), 2) AS avg_wallclock_hours,
    ROUND(AVG(resolution_time_hours), 2) AS avg_active_resolution_hours
FROM tickets
WHERE created_at IS NOT NULL
  AND resolved_at IS NOT NULL
  AND resolved_at >= created_at
GROUP BY priority
ORDER BY avg_wallclock_hours ASC;


-- ------------------------------------------
-- 5. Department Ranking Within Each Priority
-- ------------------------------------------
CREATE TABLE IF NOT EXISTS priority_lookup (
    priority TEXT PRIMARY KEY,
    sort_order INTEGER NOT NULL
);

INSERT OR REPLACE INTO priority_lookup (priority, sort_order) VALUES
    ('Critical', 1),
    ('High', 2),
    ('Medium', 3),
    ('Low', 4);

SELECT
    t.priority,
    t.assigned_team,
    COUNT(*) AS ticket_count,
    RANK() OVER (
        PARTITION BY t.priority
        ORDER BY COUNT(*) DESC
    ) AS rank_in_priority
FROM tickets AS t
LEFT JOIN priority_lookup AS p
    ON p.priority = t.priority
GROUP BY t.priority, t.assigned_team
ORDER BY COALESCE(p.sort_order, 99), rank_in_priority;