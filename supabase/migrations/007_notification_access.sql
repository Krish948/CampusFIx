-- Historical notifications must not expose ticket contents to former assignees.
alter policy notification_read on public.notifications
using (user_id=auth.uid() and member_role_at(institution_id) is not null and (ticket_id is null or can_ticket(institution_id,ticket_id)));
alter policy notification_update on public.notifications
using (user_id=auth.uid() and member_role_at(institution_id) is not null and (ticket_id is null or can_ticket(institution_id,ticket_id)))
with check (user_id=auth.uid() and member_role_at(institution_id) is not null and (ticket_id is null or can_ticket(institution_id,ticket_id)));
