import {PGlite} from "@electric-sql/pglite";
import {readFileSync} from "node:fs";
import {beforeAll,afterAll,it,expect} from "vitest";
let pg:PGlite;
const A="00000000-0000-4000-8000-000000000001",B="00000000-0000-4000-8000-000000000002",S="00000000-0000-4000-8000-000000000003",R="00000000-0000-4000-8000-000000000004";
let ia:string,ib:string,t:string,cat:string,room:string,dep:string;
async function as(user:string){await pg.exec("reset role; set role authenticated");await pg.query("select set_config('request.jwt.claim.sub',$1,false)",[user]);}
async function val(sql:string,args:unknown[]=[]):Promise<any>{return Object.values((await pg.query(sql,args)).rows[0] as object)[0]}
beforeAll(async()=>{
 pg=new PGlite();
 await pg.exec(`create role anon; create role authenticated; create role service_role; create schema auth; create schema storage; create table auth.users(id uuid primary key,email text,email_confirmed_at timestamptz); create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$; grant usage on schema auth,storage to authenticated,anon; create table storage.buckets(id text primary key,name text,public boolean,file_size_limit int,allowed_mime_types text[]); create table storage.objects(id uuid primary key default gen_random_uuid(),bucket_id text,name text); alter table storage.objects enable row level security; create publication supabase_realtime; alter default privileges in schema public grant select,insert,update,delete on tables to authenticated; grant select,insert,update,delete on storage.objects to authenticated; grant usage on schema public to anon,authenticated,service_role;`);
 for(const file of ["001_schema.sql","002_security_workflows.sql","003_services.sql","004_admin_services.sql","005_operations.sql","006_workflow_hardening.sql","007_notification_access.sql"]){let sql=readFileSync("supabase/migrations/"+file,"utf8").replace("create extension if not exists pgcrypto;","");await pg.exec(sql);}
 await pg.query("insert into auth.users values ($1,'a@test.invalid',now()),($2,'b@test.invalid',now()),($3,'staff@test.invalid',now()),($4,'reporter@test.invalid',now())",[A,B,S,R]);
 await as(A);ia=await val("select register_institution('Alpha College')");
 cat=await val("select id from categories where institution_id=$1 limit 1",[ia]);room=await val("select id from rooms where institution_id=$1 limit 1",[ia]);dep=await val("select department_id from categories where id=$1",[cat]);
 const inv=await val("select invite_member($1,'staff@test.invalid','staff',$2)",[ia,dep]);const inv2=await val("select invite_member($1,'reporter@test.invalid','student',null)",[ia]);
 await as(S);await val("select accept_invitation($1)",[inv]);await as(R);await val("select accept_invitation($1)",[inv2]);await as(B);ib=await val("select register_institution('Beta College')");
},30000);
afterAll(async()=>pg?.close());
it("creates tenant-scoped ticket, rejects forged role and cross-tenant references",async()=>{
 await as(R);t=await val("select create_ticket($1,'Broken fan','Ceiling fan is not moving',$2,$3,'MEDIUM',null)",[ia,cat,room]);expect(t).toBeTruthy();
 await expect(pg.query("update institution_members set role='admin' where user_id=$1",[R])).resolves.toBeDefined();
 expect(await val("select member_role_at($1)",[ia])).toBe("student");
 await expect(pg.query("select create_ticket($1,'Broken fan','Ceiling fan is not moving',$2,$3,'MEDIUM',null)",[ib,cat,room])).rejects.toThrow();
});
it("isolates tenant tickets, members, assets, files and analytics",async()=>{
 await as(B);expect(await val("select count(*) from tickets where institution_id=$1",[ia])).toBe(0);
 expect(await val("select count(*) from institution_members where institution_id=$1",[ia])).toBe(0);
 expect(await val("select count(*) from rooms where institution_id=$1",[ia])).toBe(0);
 expect(await val("select file_allowed($1)",[ia+"/"+t+"/"+R+"/file"])).toBe(false);
 expect((await val("select ticket_metrics($1)",[ia])).total).toBe(0);
 await expect(pg.query("select assign_ticket($1,$2,$3)",[ia,t,S])).rejects.toThrow();
});
it("validates lifecycle and duplicate feedback",async()=>{
 await as(R);await expect(pg.query("select transition_ticket($1,$2,'RESOLVED','forged')",[ia,t])).rejects.toThrow();
 await as(A);await pg.query("select assign_ticket($1,$2,$3)",[ia,t,S]);
 await as(S);await pg.query("select transition_ticket($1,$2,'IN_PROGRESS','')",[ia,t]);await pg.query("select transition_ticket($1,$2,'RESOLVED','Replaced fan')",[ia,t]);
 await as(R);await pg.query("select transition_ticket($1,$2,'VERIFIED','')",[ia,t]);await pg.query("select submit_feedback($1,$2,5,'Fixed')",[ia,t]);await expect(pg.query("select submit_feedback($1,$2,4,'Again')",[ia,t])).rejects.toThrow();
 expect(await val("select status from tickets where id=$1",[t])).toBe("VERIFIED");
});
it("enforces pilot plan quota transactionally",async()=>{
 await pg.exec("reset role");await pg.query("update usage_records set ticket_count=50 where institution_id=$1",[ia]);await as(R);await expect(pg.query("select create_ticket($1,'Another fan','Ceiling fan is not moving',$2,$3,'MEDIUM',null)",[ia,cat,room])).rejects.toThrow(/limit/);
});
it("checks QR membership and private attachment path",async()=>{
 await as(A);const tok=await val("insert into qr_codes(institution_id,room_id) values($1,$2) returning token",[ia,room]);
 await as(B);expect((await pg.query("select * from resolve_qr($1)",[tok])).rows).toHaveLength(0);
 await as(R);expect((await pg.query("select * from resolve_qr($1)",[tok])).rows).toHaveLength(1);
 expect(await val("select file_allowed($1)",[ia+"/"+t+"/"+R+"/file"])).toBe(true);
 expect(await val("select reserve_ai($1)",[ia])).toBe(false);
 expect(Number(await val("select count(*) from notifications where ticket_id=$1",[t]))).toBeGreaterThan(0);
});
it("prevents asset cross-tenant location references",async()=>{
 await as(B);await expect(pg.query("insert into assets(institution_id,name,asset_code,room_id) values($1,'Foreign','ASSET-1',$2)",[ib,room])).rejects.toThrow();
});
it("reports actual counts, enforces AI quota and preventive entitlements",async()=>{
 await as(A);const metric=await val("select detailed_metrics($1)",[ia]);expect(metric.total).toBe(1);expect(metric.resolved).toBe(1);expect(Number(metric.satisfaction)).toBe(5);
 const asset=await val("insert into assets(institution_id,name,asset_code,room_id) values($1,'Fan','FAN-1',$2) returning id",[ia,room]);
 await expect(pg.query("select create_schedule($1,$2,'Fan inspection',7,current_date)",[ia,asset])).rejects.toThrow(/entitlement/);
 await pg.exec("reset role");await pg.query("insert into platform_admins(user_id) values($1)",[B]);await as(B);await pg.query("select set_plan($1,'pro')",[ia]);await as(A);
 expect(await val("select reserve_ai($1)",[ia])).toBe(true);
 await val("select create_schedule($1,$2,'Fan inspection',7,current_date)",[ia,asset]);
 await pg.exec("reset role");expect(await val("select generate_due_maintenance()")).toBe(1);expect(await val("select generate_due_maintenance()")).toBe(0);
 expect(await val("select count(*) from maintenance_logs where institution_id=$1",[ia])).toBe(1);
});
it("escalates overdue work once",async()=>{
 await pg.exec("reset role");await pg.query("update tickets set sla_deadline=now()-interval '1 day' where institution_id=$1 and status='SUBMITTED'",[ia]);
 expect(await val("select escalate_overdue()")).toBe(1);expect(await val("select escalate_overdue()")).toBe(0);
});
it("allows assigned staff to resume escalated work without repeated escalation",async()=>{
 await pg.exec("reset role");await pg.query("update tickets set sla_deadline=now()-interval '1 hour' where id=$1",[t]);
 await pg.query("update tickets set status='ASSIGNED',assigned_staff=$2 where id=$1",[t,S]);
 expect(await val("select escalate_overdue()")).toBe(1);
 await as(S);await pg.query("select transition_ticket($1,$2,'IN_PROGRESS','Resuming work')",[ia,t]);
 await pg.exec("reset role");expect(await val("select escalate_overdue()")).toBe(0);
 await as(S);await pg.query("select transition_ticket($1,$2,'ON_HOLD','Waiting for parts')",[ia,t]);
 await as(A);await expect(pg.query("select transition_ticket($1,$2,'ON_HOLD','No change')",[ia,t])).rejects.toThrow();
});
it("skips queued emails for deactivated members and suspended institutions",async()=>{
 await pg.exec("reset role");await pg.query("update institution_members set active=false where institution_id=$1 and user_id=$2",[ia,S]);
 await pg.query("update institutions set active=false where id=$1",[ia]);
 expect((await pg.query("select * from claim_email_batch()")).rows).toHaveLength(0);
 expect(await val("select count(*) from notifications where institution_id=$1 and email_state='pending'",[ia])).toBe(0);
 await pg.query("update institutions set active=true where id=$1",[ia]);
});

it("former assigned staff cannot read ticket notifications after reassignment",async()=>{
 await pg.exec("reset role");await pg.query("update institution_members set active=true where institution_id=$1 and user_id=$2",[ia,S]);
 await pg.query("update tickets set assigned_staff=$2,status='ASSIGNED' where id=$1",[t,S]);
 await pg.query("insert into notifications(institution_id,user_id,ticket_id,message) values($1,$2,$3,'Assignment')",[ia,S,t]);
 await as(S);expect(Number(await val("select count(*) from notifications where ticket_id=$1",[t]))).toBeGreaterThan(0);
 await pg.exec("reset role");await pg.query("update tickets set assigned_staff=null where id=$1",[t]);
 await as(S);expect(Number(await val("select count(*) from notifications where ticket_id=$1",[t]))).toBe(0);
});
