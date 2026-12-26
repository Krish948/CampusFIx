-- Supabase-hosted Postgres: scheduling needs pg_cron and a privileged migration role.
-- Named jobs are idempotently updated by cron.schedule. Email delivery remains a separate worker.
create extension if not exists pg_cron with schema pg_catalog;
select cron.schedule('campusfix-sla-escalations','*/5 * * * *','select public.escalate_overdue();');
select cron.schedule('campusfix-preventive-maintenance','7,22,37,52 * * * *','select public.generate_due_maintenance();');
