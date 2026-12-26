import {createClient} from "npm:@supabase/supabase-js@2";
Deno.serve(async req=>{
 const secret=Deno.env.get("WORKER_SECRET"); if(!secret||req.headers.get("x-worker-secret")!==secret||req.method!=="POST")return new Response("Forbidden",{status:403});
 const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
 const escalation=await db.rpc("escalate_overdue"), maintenance=await db.rpc("generate_due_maintenance");
 let sent=0,failed=0;
 const key=Deno.env.get("RESEND_API_KEY"),from=Deno.env.get("EMAIL_FROM");
 if(key&&from){
 const {data,error}=await db.rpc("claim_email_batch");if(error)return Response.json({error:"Could not claim email queue"},{status:500});
 for(const row of data||[]){
 try{const result=await fetch("https://api.resend.com/emails",{method:"POST",headers:{"Authorization":"Bearer "+key,"Content-Type":"application/json","Idempotency-Key":"campusfix-"+row.notification_id},body:JSON.stringify({from,to:[row.email],subject:"CampusFix notification",text:row.message}),signal:AbortSignal.timeout(10000)});
 const state=result.ok?"sent":result.status===429||result.status>=500?"pending":"failed";
 await db.from("notifications").update({email_state:state}).eq("id",row.notification_id).eq("email_state","sending");if(result.ok)sent++;else failed++;
 }catch{failed++;await db.from("notifications").update({email_state:"pending"}).eq("id",row.notification_id).eq("email_state","sending");}
 }}
 return Response.json({escalated:escalation.data,maintenance:maintenance.data,emailSent:sent,emailFailed:failed,emailConfigured:Boolean(key&&from)},{status:escalation.error||maintenance.error?500:200});
});
