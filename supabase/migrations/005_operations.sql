create function update_priority(i uuid,t uuid,p priority,n text) returns void language plpgsql security definer set search_path=public as $$
declare x tickets; hrs int;
begin
 select * into x from tickets where institution_id=i and id=t for update;
 if x.id is null or not manages(i,x.department_id) or x.status in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED') or length(trim(n))<3 then raise exception 'Priority update forbidden or reason missing'; end if;
 select hours into hrs from sla_policies where institution_id=i and priority=p;
 update tickets set priority=p,sla_deadline=x.created_at+make_interval(hours=>coalesce(hrs,24)),updated_at=now() where id=t;
 insert into audit_logs(institution_id,actor_id,action,details) values(i,auth.uid(),'priority_change',jsonb_build_object('ticket',t,'previous',x.priority,'next',p,'reason',n));
 perform notify_ticket(i,t,'Priority updated: '||x.title||' ('||p||')');
end$$;
revoke execute on function update_priority(uuid,uuid,priority,text) from public,anon;
grant execute on function update_priority(uuid,uuid,priority,text) to authenticated;
create function update_institution(i uuid,n text) returns void language plpgsql security definer set search_path=public as $$
begin
 if member_role_at(i) is distinct from 'admin'::member_role then raise exception 'Forbidden'; end if;
 update institutions set name=trim(n) where id=i;
 insert into audit_logs(institution_id,actor_id,action) values(i,auth.uid(),'institution_settings');
end$$;
revoke execute on function update_institution(uuid,text) from public,anon;
grant execute on function update_institution(uuid,text) to authenticated;
create function detailed_metrics(i uuid,from_date timestamptz default '2000-01-01',to_date timestamptz default now(),department uuid default null,category uuid default null,room uuid default null) returns jsonb language sql stable security invoker set search_path=public as $$
with q as (select * from tickets where institution_id=i and created_at between from_date and to_date and (department is null or department_id=department) and (category is null or category_id=category) and (room is null or room_id=room))
select jsonb_build_object('total',count(*),'open',count(*) filter(where status not in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED')),'resolved',count(*) filter(where status in ('RESOLVED','VERIFIED','CLOSED')),'overdue',count(*) filter(where sla_deadline<now() and status not in ('RESOLVED','VERIFIED','CLOSED','REJECTED','DUPLICATE','CANCELLED')),'average_hours',avg(extract(epoch from resolved_at-created_at)/3600),'sla',100.0*count(*) filter(where resolved_at<=sla_deadline)/nullif(count(resolved_at),0),
'satisfaction',(select avg(f.rating) from ticket_feedback f join q on q.id=f.ticket_id),
'status',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select status::text name,count(*) value from q group by status)a),
'priority',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select priority::text name,count(*) value from q group by priority)a),
'categories',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select c.name,count(*) value from q join categories c on c.id=q.category_id group by c.name order by count(*) desc limit 15)a),
'departments',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select d.name,count(*) value from q join departments d on d.id=q.department_id group by d.name order by count(*) desc limit 15)a),
'buildings',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select b.name,count(*) value from q join rooms r on r.id=q.room_id join floors f on f.id=r.floor_id join buildings b on b.id=f.building_id group by b.name order by count(*) desc limit 15)a),
'locations',(select coalesce(jsonb_agg(to_jsonb(a)),'[]') from (select r.name,count(*) value from q join rooms r on r.id=q.room_id group by r.name order by count(*) desc limit 15)a),
'trend',(select coalesce(jsonb_agg(to_jsonb(a) order by a.name),'[]') from (select created_at::date::text name,count(*) value from q group by created_at::date)a)) from q
$$;
revoke execute on function detailed_metrics(uuid,timestamptz,timestamptz,uuid,uuid,uuid) from public,anon;
grant execute on function detailed_metrics(uuid,timestamptz,timestamptz,uuid,uuid,uuid) to authenticated;
