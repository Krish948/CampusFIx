-- Resume escalated assigned work, reject no-op changes, avoid repeat escalation, and recheck email authorization.
create or replace function transition_ticket(i uuid,t uuid,s ticket_status,n text default '') returns void language plpgsql security definer set search_path=public as $$
declare x tickets; ok boolean:=false; manager boolean;
begin
 select * into x from tickets where institution_id=i and id=t for update;
 if x.id is null or not can_ticket(i,t) then raise exception 'Forbidden'; end if;
 manager:=manages(i,x.department_id);
 if manager then ok:= (x.status='SUBMITTED' and s in ('UNDER_REVIEW','REJECTED','DUPLICATE','CANCELLED')) or (x.status in ('ASSIGNED','IN_PROGRESS','REOPENED') and s in ('ESCALATED','ON_HOLD') or (x.status='ON_HOLD' and s='ESCALATED')) or (x.status='VERIFIED' and s='CLOSED'); end if;
 if x.assigned_staff=auth.uid() and member_role_at(i)='staff' then ok:=ok or (x.status in ('ASSIGNED','ON_HOLD','REOPENED','ESCALATED') and s='IN_PROGRESS') or (x.status='IN_PROGRESS' and s in ('RESOLVED','ON_HOLD')); end if;
 if x.reporter_id=auth.uid() then ok:=ok or (x.status='RESOLVED' and s in ('VERIFIED','REOPENED')) or (x.status='SUBMITTED' and s='CANCELLED'); end if;
 if not ok or s=x.status then raise exception 'Invalid status transition'; end if;
 if s in ('RESOLVED','REOPENED','REJECTED','ON_HOLD') and coalesce(length(trim(n)),0)<3 then raise exception 'Notes required'; end if;
 update tickets set status=s,updated_at=now(),resolved_at=case when s='RESOLVED' then now() when s='REOPENED' then null else resolved_at end,resolution_notes=case when s='RESOLVED' then n when s='REOPENED' then null else resolution_notes end where id=t;
 insert into ticket_history(institution_id,ticket_id,previous_status,new_status,actor_id,notes) values(i,t,x.status,s,auth.uid(),n);
 perform notify_ticket(i,t,x.title||': '||s::text);
end$$;
create or replace function escalate_overdue() returns int language plpgsql security definer set search_path=public as $$
declare x tickets; n int:=0;
begin
 for x in select t.* from tickets t join institutions i on i.id=t.institution_id where i.active and t.sla_deadline<now() and t.status in ('SUBMITTED','UNDER_REVIEW','ASSIGNED','IN_PROGRESS','ON_HOLD','REOPENED') and not exists(select 1 from ticket_history h where h.institution_id=t.institution_id and h.ticket_id=t.id and h.new_status='ESCALATED' and h.created_at>=t.sla_deadline) and not exists(select 1 from escalation_rules r where r.institution_id=t.institution_id and r.priority=t.priority and not r.enabled) for update of t skip locked loop
 update tickets set status='ESCALATED',updated_at=now() where id=x.id;
 insert into ticket_history(institution_id,ticket_id,previous_status,new_status,notes) values(x.institution_id,x.id,x.status,'ESCALATED','SLA deadline exceeded');
 perform notify_ticket(x.institution_id,x.id,'Overdue: '||x.title);
 n:=n+1;
 end loop; return n;
end$$;
create or replace function claim_email_batch() returns table(notification_id uuid,email text,message text) language plpgsql security definer set search_path=public as $$
begin
 -- Recheck authorization, membership, preferences and entitlement even for retries.
 update notifications n set email_state='skipped'
 where (n.email_state='pending' or (n.email_state='sending' and n.email_claimed_at<now()-interval '15 minutes'))
 and not exists(
 select 1 from institutions i
 join institution_members m on m.institution_id=i.id and m.user_id=n.user_id and m.active
 join auth.users a on a.id=m.user_id and a.email_confirmed_at is not null
 join subscriptions s on s.institution_id=i.id
 join subscription_plans p on p.id=s.plan_id
 where i.id=n.institution_id and i.active
 and (s.status='active' or (s.status='trial' and s.trial_until>now()))
 and coalesce((p.entitlements->>'email')::boolean,false)
 and not exists(select 1 from notification_preferences np where np.institution_id=i.id and np.user_id=m.user_id and not np.email_enabled)
 and (n.ticket_id is null or exists(select 1 from tickets t where t.id=n.ticket_id and t.institution_id=i.id and (m.role='admin' or (m.role='coordinator' and m.department_id=t.department_id) or t.reporter_id=m.user_id or t.assigned_staff=m.user_id or exists(select 1 from ticket_followers f where f.institution_id=i.id and f.ticket_id=t.id and f.user_id=m.user_id))))
 );
 return query with chosen as (select n.id from notifications n where n.email_state='pending' or (n.email_state='sending' and n.email_claimed_at<now()-interval '15 minutes') order by n.created_at limit 25 for update skip locked),
 updated as (update notifications n set email_state='sending',email_claimed_at=now() from chosen where n.id=chosen.id returning n.id,n.user_id,n.message)
 select u.id,a.email::text,u.message from updated u join auth.users a on a.id=u.user_id where a.email_confirmed_at is not null;
end$$;
