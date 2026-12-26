-- Security-definer helpers are pinned to public and use the verified JWT subject.
create function member_role_at(i uuid) returns member_role language sql stable security definer set search_path=public as $$select m.role from institution_members m join institutions t on t.id=m.institution_id where m.institution_id=i and m.user_id=auth.uid() and m.active and t.active$$;
create function is_platform_admin() returns boolean language sql stable security definer set search_path=public as $$select exists(select 1 from platform_admins where user_id=auth.uid())$$;
create function manages(i uuid,d uuid) returns boolean language sql stable security definer set search_path=public as $$select coalesce(member_role_at(i)='admin' or (member_role_at(i)='coordinator' and exists(select 1 from institution_members where institution_id=i and user_id=auth.uid() and department_id=d)),false)$$;
create function can_ticket(i uuid,t uuid) returns boolean language sql stable security definer set search_path=public as $$select exists(select 1 from tickets x where x.institution_id=i and x.id=t and member_role_at(i) is not null and (manages(i,x.department_id) or x.reporter_id=auth.uid() or x.assigned_staff=auth.uid() or exists(select 1 from ticket_followers f where f.ticket_id=t and f.user_id=auth.uid())))$$;
create policy profile_self on profiles for select to authenticated using(id=auth.uid());
create policy profile_edit on profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy profile_create on profiles for insert to authenticated with check(id=auth.uid());
create policy institution_read on institutions for select to authenticated using(member_role_at(id) is not null or is_platform_admin());
create policy plans_read on subscription_plans for select to authenticated using(true);
create policy member_read on institution_members for select to authenticated using(member_role_at(institution_id) is not null and (user_id=auth.uid() or manages(institution_id,department_id)));
create policy ticket_read on tickets for select to authenticated using(can_ticket(institution_id,id));
create policy notification_read on notifications for select to authenticated using(user_id=auth.uid() and member_role_at(institution_id) is not null);
create policy notification_update on notifications for update to authenticated using(user_id=auth.uid() and member_role_at(institution_id) is not null) with check(user_id=auth.uid() and member_role_at(institution_id) is not null);
revoke update on notifications from authenticated;
grant update(read_at) on notifications to authenticated;
create policy inquiries_admin on demo_requests for select to authenticated using(is_platform_admin());
create policy contact_admin on contact_messages for select to authenticated using(is_platform_admin());
create policy departments_read on departments for select to authenticated using(member_role_at(institution_id) is not null);
create policy departments_write on departments for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy campuses_read on campuses for select to authenticated using(member_role_at(institution_id) is not null);
create policy campuses_write on campuses for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy buildings_read on buildings for select to authenticated using(member_role_at(institution_id) is not null);
create policy buildings_write on buildings for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy floors_read on floors for select to authenticated using(member_role_at(institution_id) is not null);
create policy floors_write on floors for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy rooms_read on rooms for select to authenticated using(member_role_at(institution_id) is not null);
create policy rooms_write on rooms for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy categories_read on categories for select to authenticated using(member_role_at(institution_id) is not null);
create policy categories_write on categories for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy assets_read on assets for select to authenticated using(member_role_at(institution_id) is not null);
create policy assets_write on assets for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy sla_policies_read on sla_policies for select to authenticated using(member_role_at(institution_id) is not null);
create policy sla_policies_write on sla_policies for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy qr_codes_read on qr_codes for select to authenticated using(member_role_at(institution_id) is not null);
create policy qr_codes_write on qr_codes for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy institution_settings_read on institution_settings for select to authenticated using(member_role_at(institution_id) is not null);
create policy institution_settings_write on institution_settings for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy ticket_history_read on ticket_history for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy ticket_comments_read on ticket_comments for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy ticket_assignments_read on ticket_assignments for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy attachments_read on attachments for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy ticket_followers_read on ticket_followers for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy ticket_feedback_read on ticket_feedback for select to authenticated using(can_ticket(institution_id,ticket_id));
create policy subscriptions_admin_read on subscriptions for select to authenticated using(member_role_at(institution_id)='admin');
create policy subscription_history_admin_read on subscription_history for select to authenticated using(member_role_at(institution_id)='admin');
create policy usage_records_admin_read on usage_records for select to authenticated using(member_role_at(institution_id)='admin');
create policy payment_records_admin_read on payment_records for select to authenticated using(member_role_at(institution_id)='admin');
create policy ai_usage_logs_admin_read on ai_usage_logs for select to authenticated using(member_role_at(institution_id)='admin');
create policy audit_logs_admin_read on audit_logs for select to authenticated using(member_role_at(institution_id)='admin');
create policy maintenance_schedules_admin_read on maintenance_schedules for select to authenticated using(member_role_at(institution_id)='admin');
create policy maintenance_logs_admin_read on maintenance_logs for select to authenticated using(member_role_at(institution_id)='admin');
create policy escalation_rules_admin_read on escalation_rules for select to authenticated using(member_role_at(institution_id)='admin');
create policy staff_skills_admin_read on staff_skills for select to authenticated using(member_role_at(institution_id)='admin');
create policy invitations_admin_read on invitations for select to authenticated using(member_role_at(institution_id)='admin');
create policy escalation_rules_admin_write on escalation_rules for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy staff_skills_admin_write on staff_skills for all to authenticated using(member_role_at(institution_id)='admin') with check(member_role_at(institution_id)='admin');
create policy preferences_self on notification_preferences for all to authenticated using(user_id=auth.uid() and member_role_at(institution_id) is not null) with check(user_id=auth.uid() and member_role_at(institution_id) is not null);
create function register_institution(n text) returns uuid language plpgsql security definer set search_path=public as $$
declare i uuid; d uuid; c uuid; b uuid; f uuid;
begin
 if auth.uid() is null or not exists(select 1 from auth.users where id=auth.uid() and email_confirmed_at is not null) then raise exception 'Verified email required'; end if;
 perform pg_advisory_xact_lock(hashtext(auth.uid()::text));
 if exists(select 1 from institution_members where user_id=auth.uid()) then raise exception 'Already a member'; end if;
 insert into institutions(name) values(trim(n)) returning id into i;
 insert into departments(institution_id,name) values(i,'Facilities') returning id into d;
 insert into institution_members(institution_id,user_id,role) values(i,auth.uid(),'admin');
 insert into institution_settings(institution_id) values(i);
 insert into subscriptions(institution_id,plan_id) values(i,'pilot');
 insert into subscription_history(institution_id,plan_id,notes) values(i,'pilot','Institution registered');
 insert into campuses(institution_id,name) values(i,'Main campus') returning id into c;
 insert into buildings(institution_id,campus_id,name) values(i,c,'Main building') returning id into b;
 insert into floors(institution_id,building_id,name) values(i,b,'Ground floor') returning id into f;
 insert into rooms(institution_id,floor_id,name) values(i,f,'Common area');
 insert into categories(institution_id,department_id,name) select i,d,unnest(array['Electrical','Plumbing','Furniture','Classroom infrastructure','Laboratory equipment','IT and networking','Cleanliness','Washroom maintenance','Water supply','Safety','Security','Civil maintenance','Other']);
 insert into sla_policies(institution_id,priority,hours) values(i,'CRITICAL',2),(i,'HIGH',8),(i,'MEDIUM',24),(i,'LOW',72);
 return i;
end$$;
create function invite_member(i uuid,e text,r member_role,d uuid default null) returns uuid language plpgsql security definer set search_path=public as $$
declare tok uuid;
begin
 if member_role_at(i) is distinct from 'admin'::member_role then raise exception 'Forbidden'; end if;
 if r in ('coordinator','staff') and d is null then raise exception 'Department required'; end if;
 if length(e)>254 or e !~* '^[^@ ]+@[^@ ]+\.[^@ ]+$' then raise exception 'Invalid email'; end if;
 insert into invitations(institution_id,email,role,department_id) values(i,lower(trim(e)),r,d) returning token into tok;
 insert into audit_logs(institution_id,actor_id,action) values(i,auth.uid(),'invite_member');
 return tok;
end$$;
create function accept_invitation(tok uuid) returns uuid language plpgsql security definer set search_path=public as $$
declare v invitations; e text;
begin
 select * into v from invitations where token=tok and accepted_at is null and expires_at>now() for update;
 select lower(email) into e from auth.users where id=auth.uid() and email_confirmed_at is not null;
 if v.id is null or e is null or e<>v.email or not exists(select 1 from institutions where id=v.institution_id and active) then raise exception 'Invalid invitation'; end if;
 insert into institution_members(institution_id,user_id,role,department_id) values(v.institution_id,auth.uid(),v.role,v.department_id);
 update invitations set accepted_at=now() where id=v.id;
 return v.institution_id;
end$$;
create function set_member_active(i uuid,u uuid,a boolean) returns void language plpgsql security definer set search_path=public as $$
begin
 if member_role_at(i) is distinct from 'admin'::member_role or u=auth.uid() then raise exception 'Forbidden'; end if;
 update institution_members set active=a where institution_id=i and user_id=u and role<>'admin';
 insert into audit_logs(institution_id,actor_id,action,details) values(i,auth.uid(),'member_activation',jsonb_build_object('user',u,'active',a));
end$$;
create function notify_ticket(i uuid,t uuid,msg text) returns void language sql security definer set search_path=public as $$
 insert into notifications(institution_id,user_id,ticket_id,message)
 select distinct i,m.user_id,t,msg from institution_members m join tickets x on x.institution_id=m.institution_id
 where x.id=t and m.active and (m.role='admin' or (m.role='coordinator' and m.department_id=x.department_id) or m.user_id=x.reporter_id or m.user_id=x.assigned_staff or exists(select 1 from ticket_followers f where f.ticket_id=t and f.user_id=m.user_id));
$$;
create function create_ticket(i uuid,ttl text,descr text,cat uuid,room uuid,p priority,asset uuid default null) returns uuid language plpgsql security definer set search_path=public as $$
declare t uuid; dep uuid; lim int; used int; h int; mon date:=date_trunc('month',now())::date;
begin
 if member_role_at(i) is null then raise exception 'Forbidden'; end if;
 select department_id into dep from categories where institution_id=i and id=cat;
 if not found or not exists(select 1 from rooms where institution_id=i and id=room) then raise exception 'Invalid location/category'; end if;
 if asset is not null and not exists(select 1 from assets where institution_id=i and id=asset and room_id=room) then raise exception 'Invalid asset'; end if;
 select sp.ticket_limit into lim from subscriptions s join subscription_plans sp on sp.id=s.plan_id where s.institution_id=i and s.status in ('active','trial') and (s.status<>'trial' or s.trial_until>now());
 if lim is null then raise exception 'Subscription inactive'; end if;
 insert into usage_records(institution_id,month) values(i,mon) on conflict(institution_id,month) do nothing;
 select ticket_count into used from usage_records where institution_id=i and month=mon for update;
 if used>=lim then raise exception 'Monthly ticket limit reached'; end if;
 select hours into h from sla_policies where institution_id=i and priority=p;
 insert into tickets(institution_id,ticket_code,reporter_id,title,description,category_id,room_id,asset_id,department_id,priority,sla_deadline)
 values(i,'CF-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)),auth.uid(),trim(ttl),trim(descr),cat,room,asset,dep,p,now()+make_interval(hours=>coalesce(h,24))) returning id into t;
 update usage_records set ticket_count=ticket_count+1 where institution_id=i and month=mon;
 insert into ticket_history(institution_id,ticket_id,new_status,actor_id) values(i,t,'SUBMITTED',auth.uid());
 perform notify_ticket(i,t,'New complaint: '||ttl);
 return t;
end$$;
create function assign_ticket(i uuid,t uuid,u uuid) returns void language plpgsql security definer set search_path=public as $$
declare x tickets;
begin
 select * into x from tickets where institution_id=i and id=t for update;
 if x.id is null or not manages(i,x.department_id) or x.status not in ('SUBMITTED','UNDER_REVIEW','ASSIGNED','REOPENED','ESCALATED','ON_HOLD') then raise exception 'Assignment forbidden'; end if;
 if not exists(select 1 from institution_members where institution_id=i and user_id=u and role='staff' and active and available and department_id=x.department_id) then raise exception 'Invalid staff assignment'; end if;
 update tickets set assigned_staff=u,status='ASSIGNED',updated_at=now() where id=t;
 insert into ticket_assignments(institution_id,ticket_id,staff_id,assigned_by) values(i,t,u,auth.uid());
 insert into ticket_history(institution_id,ticket_id,previous_status,new_status,actor_id) values(i,t,x.status,'ASSIGNED',auth.uid());
 perform notify_ticket(i,t,'Assigned: '||x.title);
end$$;
create function transition_ticket(i uuid,t uuid,s ticket_status,n text default '') returns void language plpgsql security definer set search_path=public as $$
declare x tickets; ok boolean:=false; manager boolean;
begin
 select * into x from tickets where institution_id=i and id=t for update;
 if x.id is null or not can_ticket(i,t) then raise exception 'Forbidden'; end if;
 manager:=manages(i,x.department_id);
 if manager then ok:= (x.status='SUBMITTED' and s in ('UNDER_REVIEW','REJECTED','DUPLICATE','CANCELLED')) or (x.status in ('ASSIGNED','IN_PROGRESS','ON_HOLD','REOPENED') and s in ('ESCALATED','ON_HOLD')) or (x.status='VERIFIED' and s='CLOSED'); end if;
 if x.assigned_staff=auth.uid() and member_role_at(i)='staff' then ok:=ok or (x.status in ('ASSIGNED','ON_HOLD','REOPENED') and s='IN_PROGRESS') or (x.status='IN_PROGRESS' and s in ('RESOLVED','ON_HOLD')); end if;
 if x.reporter_id=auth.uid() then ok:=ok or (x.status='RESOLVED' and s in ('VERIFIED','REOPENED')) or (x.status='SUBMITTED' and s='CANCELLED'); end if;
 if not ok then raise exception 'Invalid status transition'; end if;
 if s in ('RESOLVED','REOPENED','REJECTED','ON_HOLD') and length(trim(n))<3 then raise exception 'Notes required'; end if;
 update tickets set status=s,updated_at=now(),resolved_at=case when s='RESOLVED' then now() when s='REOPENED' then null else resolved_at end,resolution_notes=case when s='RESOLVED' then n when s='REOPENED' then null else resolution_notes end where id=t;
 insert into ticket_history(institution_id,ticket_id,previous_status,new_status,actor_id,notes) values(i,t,x.status,s,auth.uid(),n);
 perform notify_ticket(i,t,x.title||': '||s::text);
end$$;
create function add_comment(i uuid,t uuid,b text) returns void language plpgsql security definer set search_path=public as $$
begin
 if not can_ticket(i,t) then raise exception 'Forbidden'; end if;
 insert into ticket_comments(institution_id,ticket_id,author_id,body) values(i,t,auth.uid(),trim(b));
 perform notify_ticket(i,t,'New ticket comment');
end$$;
create function submit_feedback(i uuid,t uuid,r int,b text) returns void language plpgsql security definer set search_path=public as $$
begin
 if member_role_at(i) is null or not exists(select 1 from tickets where institution_id=i and id=t and reporter_id=auth.uid() and status in ('RESOLVED','VERIFIED','CLOSED')) then raise exception 'Forbidden'; end if;
 insert into ticket_feedback(institution_id,ticket_id,reporter_id,rating,feedback) values(i,t,auth.uid(),r,b);
end$$;
create function possible_duplicates(i uuid,cat uuid,room uuid,q text) returns table(id uuid,ticket_code text,title text,status ticket_status) language sql stable security definer set search_path=public as $$
 select t.id,t.ticket_code,t.title,t.status from tickets t where member_role_at(i) is not null and t.institution_id=i and t.category_id=cat and t.room_id=room and t.status in ('SUBMITTED','UNDER_REVIEW','ASSIGNED','IN_PROGRESS','ON_HOLD','ESCALATED','REOPENED') and t.created_at>now()-interval '30 days' and can_ticket(i,t.id) and to_tsvector('simple',t.title||' '||t.description) @@ plainto_tsquery('simple',q) limit 10
$$;
create function follow_ticket(i uuid,t uuid) returns void language plpgsql security definer set search_path=public as $$begin if not can_ticket(i,t) then raise exception 'Forbidden'; end if; insert into ticket_followers(institution_id,ticket_id,user_id) values(i,t,auth.uid()) on conflict do nothing; end$$;
create function resolve_qr(tok uuid) returns table(institution_id uuid,room_id uuid,asset_id uuid) language sql stable security definer set search_path=public as $$select q.institution_id,coalesce(q.room_id,a.room_id),q.asset_id from qr_codes q left join assets a on a.id=q.asset_id where q.token=tok and q.active and member_role_at(q.institution_id) is not null$$;
create function public_inquiry(kind text,n text,e text,m text,org text default '') returns void language plpgsql security definer set search_path=public as $$
begin
 if length(n) not between 2 and 120 or length(e)>254 or e !~* '^[^@ ]+@[^@ ]+\.[^@ ]+$' or length(m) not between 5 and 2000 or length(org)>120 then raise exception 'Invalid inquiry'; end if;
 perform pg_advisory_xact_lock(hashtext(lower(e)));
 if (select count(*) from contact_messages where lower(email)=lower(e) and created_at>now()-interval '1 hour')+(select count(*) from demo_requests where lower(email)=lower(e) and created_at>now()-interval '1 hour')>=3 then raise exception 'Please try later'; end if;
 if kind='demo' then insert into demo_requests(name,email,institution,message) values(n,e,org,m); elsif kind='contact' then insert into contact_messages(name,email,message) values(n,e,m); else raise exception 'Invalid type'; end if;
end$$;
create function platform_set_active(i uuid,a boolean) returns void language plpgsql security definer set search_path=public as $$begin if not is_platform_admin() then raise exception 'Forbidden'; end if; update institutions set active=a where id=i; insert into audit_logs(institution_id,actor_id,action,details) values(i,auth.uid(),'platform_activation',jsonb_build_object('active',a)); end$$;
create function platform_stats() returns jsonb language plpgsql security definer set search_path=public as $$begin if not is_platform_admin() then raise exception 'Forbidden'; end if; return jsonb_build_object('institutions',(select count(*) from institutions),'active',(select count(*) from institutions where active),'users',(select count(*) from institution_members),'tickets',(select count(*) from tickets)); end$$;
-- Restrict direct access to privileged functions, including internal notification helper.
revoke execute on all functions in schema public from public,anon,authenticated;
grant execute on function member_role_at(uuid),is_platform_admin(),manages(uuid,uuid),can_ticket(uuid,uuid),register_institution(text),invite_member(uuid,text,member_role,uuid),accept_invitation(uuid),set_member_active(uuid,uuid,boolean),create_ticket(uuid,text,text,uuid,uuid,priority,uuid),assign_ticket(uuid,uuid,uuid),transition_ticket(uuid,uuid,ticket_status,text),add_comment(uuid,uuid,text),submit_feedback(uuid,uuid,int,text),possible_duplicates(uuid,uuid,uuid,text),follow_ticket(uuid,uuid),resolve_qr(uuid),platform_set_active(uuid,boolean),platform_stats() to authenticated;
grant execute on function public_inquiry(text,text,text,text,text) to anon,authenticated;
