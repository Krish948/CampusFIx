// ONLY for a separate disposable Supabase project. Never use a production project.
import {createClient} from "@supabase/supabase-js";
import {randomBytes,randomUUID} from "node:crypto";
const {SUPABASE_URL:url,SUPABASE_SERVICE_ROLE_KEY:service,SUPABASE_ANON_KEY:anon,CONFIRM_DISPOSABLE_DEMO}=process.env;
if(!url||!service||!anon||CONFIRM_DISPOSABLE_DEMO!=="YES"){throw Error("Set demo-only URL/keys and CONFIRM_DISPOSABLE_DEMO=YES");}
const root=createClient(url,service,{auth:{persistSession:false}});
const tag=randomUUID().slice(0,8), accounts=[];
async function account(role){const email=role+"-"+tag+"@example.invalid",password=randomBytes(22).toString("base64url")+"Aa1!";const {data,error}=await root.auth.admin.createUser({email,password,email_confirm:true});if(error)throw error;const db=createClient(url,anon,{auth:{persistSession:false}});const login=await db.auth.signInWithPassword({email,password});if(login.error)throw login.error;accounts.push({role,email,password});return {db,id:data.user.id,email};}
async function call(db,fn,args){const {data,error}=await db.rpc(fn,args);if(error)throw error;return data;}
const admin=await account("admin"), i=await call(admin.db,"register_institution",{n:"DEMO — Cedar Institute "+tag});
await root.from("institutions").update({is_demo:true}).eq("id",i).throwOnError();
const {data:dep}=await admin.db.from("departments").select("id").eq("institution_id",i).limit(1).single().throwOnError();
const {data:cat}=await admin.db.from("categories").select("id").eq("institution_id",i).eq("name","Electrical").single().throwOnError();
const {data:room}=await admin.db.from("rooms").select("id").eq("institution_id",i).limit(1).single().throwOnError();
const users={};for(const role of ["coordinator","staff","faculty","student"]){const u=await account(role);users[role]=u;const tok=await call(admin.db,"invite_member",{i,e:u.email,r:role,d:["staff","coordinator"].includes(role)?dep.id:null});await call(u.db,"accept_invitation",{tok});}
const asset=await admin.db.from("assets").insert({institution_id:i,name:"Ceiling fan (demo)",asset_code:"DEMO-FAN",room_id:room.id}).select("id").single().throwOnError();
for(const [title,description,p] of [["Fan not working","Fictional demo: ceiling fan has stopped.","MEDIUM"],["Light flickering","Fictional demo: classroom light flickers.","LOW"],["Loose socket","Fictional demo: socket faceplate damaged.","HIGH"]]){const t=await call(users.student.db,"create_ticket",{i,ttl:title,descr:description,cat:cat.id,room:room.id,p,asset:asset.data.id});if(p==="MEDIUM"){await call(admin.db,"assign_ticket",{i,t,u:users.staff.id});await call(users.staff.db,"transition_ticket",{i,t,s:"IN_PROGRESS",n:""});await call(users.staff.db,"transition_ticket",{i,t,s:"RESOLVED",n:"Demo fan replaced"});await call(users.student.db,"transition_ticket",{i,t,s:"VERIFIED",n:""});await call(users.student.db,"submit_feedback",{i,t,r:5,b:"Fictional demo feedback"});}}
console.log("DEMO ONLY: generated temporary credentials; do not commit or share publicly.");console.table(accounts);
