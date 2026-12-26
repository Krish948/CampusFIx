insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('ticket-files','ticket-files',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
create function file_allowed(n text) returns boolean language plpgsql stable security definer set search_path=public as $$
begin return can_ticket(split_part(n,'/',1)::uuid,split_part(n,'/',2)::uuid); exception when invalid_text_representation then return false;end$$;
revoke execute on function file_allowed(text) from public,anon;
grant execute on function file_allowed(text) to authenticated;
create policy files_read on storage.objects for select to authenticated using(bucket_id='ticket-files' and file_allowed(name));
create policy files_upload on storage.objects for insert to authenticated with check(bucket_id='ticket-files' and file_allowed(name) and split_part(name,'/',3)=auth.uid()::text);
create function attach_file(i uuid,t uuid,p text,m text,k text default 'report') returns void language plpgsql security definer set search_path=public as $$
begin
 if not can_ticket(i,t) or p not like i::text||'/'||t::text||'/'||auth.uid()::text||'/%' or m not in ('image/jpeg','image/png','image/webp') or k not in ('report','before','after') or not exists(select 1 from storage.objects where bucket_id='ticket-files' and name=p) then raise exception 'Invalid attachment'; end if;
 insert into attachments(institution_id,ticket_id,uploader_id,path,mime_type,kind) values(i,t,auth.uid(),p,m,k);
end$$;
revoke execute on function attach_file(uuid,uuid,text,text,text) from public,anon;
grant execute on function attach_file(uuid,uuid,text,text,text) to authenticated;
create function reserve_ai(i uuid) returns boolean language plpgsql security definer set search_path=public as $$
declare lim int; used int; mon date:=date_trunc('month',now())::date;
begin
 if member_role_at(i) is null then return false; end if;
 select p.ai_limit into lim from subscriptions s join subscription_plans p on p.id=s.plan_id where s.institution_id=i and s.status in ('active','trial') and (s.status<>'trial' or s.trial_until>now());
 if coalesce(lim,0)=0 then return false; end if;
 insert into usage_records(institution_id,month) values(i,mon) on conflict do nothing;
 select ai_count into used from usage_records where institution_id=i and month=mon for update;
 if used>=lim then return false; end if;
 update usage_records set ai_count=ai_count+1 where institution_id=i and month=mon;
 insert into ai_usage_logs(institution_id,user_id,operation,outcome) values(i,auth.uid(),'classification','reserved');
 return true;
end$$;
revoke execute on function reserve_ai(uuid) from public,anon;
grant execute on function reserve_ai(uuid) to authenticated;
create function escalate_overdue() returns int language plpgsql security definer set search_path=public as $$
declare x tickets; n int:=0;
begin
 for x in select t.* from tickets t join institutions i on i.id=t.institution_id where i.active and t.sla_deadline<now() and t.status in ('SUBMITTED','UNDER_REVIEW','ASSIGNED','IN_PROGRESS','ON_HOLD','REOPENED') and not exists(select 1 from escalation_rules r where r.institution_id=t.institution_id and r.priority=t.priority and not r.enabled) for update of t skip locked loop
 update tickets set status='ESCALATED',updated_at=now() where id=x.id;
 insert into ticket_history(institution_id,ticket_id,previous_status,new_status,notes) values(x.institution_id,x.id,x.status,'ESCALATED','SLA deadline exceeded');
 perform notify_ticket(x.institution_id,x.id,'Overdue: '||x.title);
 n:=n+1;
 end loop; return n;
end$$;
revoke execute on function escalate_overdue() from public,anon,authenticated;
grant execute on function escalate_overdue() to service_role;
create function ticket_metrics(i uuid,from_date timestamptz default '2000-01-01',to_date timestamptz default now()) returns jsonb language sql stable security invoker set search_path=public as $$
with q as (select * from tickets where institution_id=i and created_at between from_date and to_date)
select jsonb_build_object('total',count(*),'open',count(*) filter(where status not in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED')),'resolved',count(*) filter(where status in ('RESOLVED','VERIFIED','CLOSED')),'overdue',count(*) filter(where sla_deadline<now() and status not in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED')),'average_hours',avg(extract(epoch from resolved_at-created_at)/3600),'sla',100.0*count(*) filter(where resolved_at<=sla_deadline)/nullif(count(resolved_at),0),'status',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select status::text name,count(*) value from q group by status)a),'priority',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select priority::text name,count(*) value from q group by priority)a),'trend',(select coalesce(jsonb_agg(to_jsonb(a) order by a.name),'[]') from (select created_at::date::text name,count(*) value from q group by created_at::date)a)) from q
$$;
revoke execute on function ticket_metrics(uuid,timestamptz,timestamptz) from public,anon;
grant execute on function ticket_metrics(uuid,timestamptz,timestamptz) to authenticated;
alter publication supabase_realtime add table tickets,notifications,ticket_comments,ticket_history;
