alter table notifications add column email_state text not null default 'pending' check(email_state in ('pending','sending','sent','skipped','failed'));
alter table notifications add column email_claimed_at timestamptz;
create index notification_email_queue on notifications(email_state,created_at);
create function claim_email_batch() returns table(notification_id uuid,email text,message text) language plpgsql security definer set search_path=public as $$
begin
 update notifications n set email_state='skipped' where n.email_state='pending' and not exists(select 1 from subscriptions s join subscription_plans p on p.id=s.plan_id where s.institution_id=n.institution_id and s.status='active' and coalesce((p.entitlements->>'email')::boolean,false) and not exists(select 1 from notification_preferences np where np.institution_id=n.institution_id and np.user_id=n.user_id and not np.email_enabled));
 return query with chosen as (select n.id from notifications n where n.email_state='pending' or (n.email_state='sending' and n.email_claimed_at<now()-interval '15 minutes') order by n.created_at limit 25 for update skip locked), updated as (update notifications n set email_state='sending',email_claimed_at=now() from chosen where n.id=chosen.id returning n.id,n.user_id,n.message) select u.id,a.email::text,u.message from updated u join auth.users a on a.id=u.user_id where a.email_confirmed_at is not null;
end$$;
revoke execute on function claim_email_batch() from public,anon,authenticated;
grant execute on function claim_email_batch() to service_role;
create function set_plan(i uuid,p text) returns void language plpgsql security definer set search_path=public as $$
begin
 if not is_platform_admin() then raise exception 'Forbidden'; end if;
 update subscriptions set plan_id=p where institution_id=i;
 if not found then raise exception 'Institution subscription missing'; end if;
 insert into subscription_history(institution_id,plan_id,notes) values(i,p,'Pilot operator change; no payment collected');
 insert into audit_logs(institution_id,actor_id,action,details) values(i,auth.uid(),'plan_change',jsonb_build_object('plan',p));
end$$;
revoke execute on function set_plan(uuid,text) from public,anon;
grant execute on function set_plan(uuid,text) to authenticated;
create function create_schedule(i uuid,a uuid,ttl text,days int,due date) returns uuid language plpgsql security definer set search_path=public as $$
declare v uuid;
begin
 if member_role_at(i) is distinct from 'admin'::member_role or not exists(select 1 from subscriptions s join subscription_plans p on p.id=s.plan_id where s.institution_id=i and s.status='active' and (p.entitlements->>'preventive')::boolean) then raise exception 'Professional entitlement required'; end if;
 if length(trim(ttl)) not between 3 and 150 then raise exception 'Invalid title'; end if;
 insert into maintenance_schedules(institution_id,asset_id,title,interval_days,next_due) values(i,a,ttl,days,due) returning id into v;
 return v;
end$$;
revoke execute on function create_schedule(uuid,uuid,text,int,date) from public,anon;
grant execute on function create_schedule(uuid,uuid,text,int,date) to authenticated;
-- System-generated tickets use a real active admin as accountable reporter; log occurrence atomically.
create function generate_due_maintenance() returns int language plpgsql security definer set search_path=public as $$
declare x record; v uuid; r uuid; cat uuid; d uuid; rm uuid; lim int; used int; mon date:=date_trunc('month',now())::date; n int:=0;
begin
 for x in select ms.* from maintenance_schedules ms join subscriptions s on s.institution_id=ms.institution_id join subscription_plans p on p.id=s.plan_id join institutions i on i.id=ms.institution_id where ms.active and ms.next_due<=current_date and i.active and s.status='active' and (p.entitlements->>'preventive')::boolean for update of ms skip locked loop
 select user_id into r from institution_members where institution_id=x.institution_id and role='admin' and active order by created_at limit 1;
 select id,department_id into cat,d from categories where institution_id=x.institution_id and name='Other' limit 1;
 select room_id into rm from assets where id=x.asset_id and institution_id=x.institution_id;
 if r is null or cat is null or rm is null then continue; end if;
 select p.ticket_limit into lim from subscriptions s join subscription_plans p on p.id=s.plan_id where s.institution_id=x.institution_id and s.status='active';
 insert into usage_records(institution_id,month) values(x.institution_id,mon) on conflict do nothing;
 select ticket_count into used from usage_records where institution_id=x.institution_id and month=mon for update;
 if used>=lim then continue; end if;
 if exists(select 1 from maintenance_logs where schedule_id=x.id and scheduled_for=x.next_due) then update maintenance_schedules set next_due=next_due+interval_days where id=x.id;continue;end if;
 insert into tickets(institution_id,ticket_code,reporter_id,title,description,category_id,room_id,asset_id,department_id,priority,sla_deadline) values(x.institution_id,'CF-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)),r,x.title,'Scheduled preventive maintenance',cat,rm,x.asset_id,d,'MEDIUM',now()+make_interval(hours=>coalesce((select hours from sla_policies where institution_id=x.institution_id and priority='MEDIUM'),24))) returning id into v;
 insert into maintenance_logs(institution_id,schedule_id,ticket_id,asset_id,scheduled_for,notes) values(x.institution_id,x.id,v,x.asset_id,x.next_due,'Generated scheduled ticket');
 insert into ticket_history(institution_id,ticket_id,new_status,notes) values(x.institution_id,v,'SUBMITTED','Scheduled preventive maintenance');
 update usage_records set ticket_count=ticket_count+1 where institution_id=x.institution_id and month=mon;
 update maintenance_schedules set next_due=next_due+interval_days where id=x.id;
 perform notify_ticket(x.institution_id,v,'Scheduled maintenance: '||x.title);n:=n+1;
 end loop;return n;
end$$;
revoke execute on function generate_due_maintenance() from public,anon,authenticated;
grant execute on function generate_due_maintenance() to service_role;
create function recommend_staff(i uuid,t uuid) returns table(user_id uuid,workload bigint) language sql stable security definer set search_path=public as $$
select m.user_id,(select count(*) from tickets z where z.institution_id=i and z.assigned_staff=m.user_id and z.status not in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED')) from institution_members m join tickets x on x.institution_id=m.institution_id and x.department_id=m.department_id where x.id=t and m.institution_id=i and manages(i,x.department_id) and m.role='staff' and m.active and m.available order by 2,m.user_id
$$;
revoke execute on function recommend_staff(uuid,uuid) from public,anon;
grant execute on function recommend_staff(uuid,uuid) to authenticated;
