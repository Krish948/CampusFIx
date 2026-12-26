export type Role="admin"|"coordinator"|"staff"|"faculty"|"student";
export type Priority="LOW"|"MEDIUM"|"HIGH"|"CRITICAL";
export type Status="SUBMITTED"|"UNDER_REVIEW"|"ASSIGNED"|"IN_PROGRESS"|"RESOLVED"|"VERIFIED"|"CLOSED"|"ON_HOLD"|"ESCALATED"|"REOPENED"|"REJECTED"|"DUPLICATE"|"CANCELLED";
export type Row={id:string; [key:string]:any};
export type Ticket={id:string;institution_id:string;ticket_code:string;title:string;description:string;status:Status;priority:Priority;reporter_id:string;assigned_staff:string|null;department_id:string|null;category_id:string;room_id:string;asset_id:string|null;sla_deadline:string;created_at:string;resolved_at:string|null;resolution_notes:string|null};
export const closed:Status[]=["RESOLVED","VERIFIED","CLOSED","REJECTED","DUPLICATE","CANCELLED"];
export function actions(t:Ticket,role:Role,user:string):Status[]{const a:Status[]=[];if(role==="admin"||role==="coordinator"){if(t.status==="SUBMITTED")a.push("UNDER_REVIEW","REJECTED","DUPLICATE","CANCELLED");if(["ASSIGNED","IN_PROGRESS","REOPENED"].includes(t.status))a.push("ESCALATED","ON_HOLD");if(t.status==="ON_HOLD")a.push("ESCALATED");if(t.status==="VERIFIED")a.push("CLOSED");}if(role==="staff"&&t.assigned_staff===user){if(["ASSIGNED","ON_HOLD","REOPENED","ESCALATED"].includes(t.status))a.push("IN_PROGRESS");if(t.status==="IN_PROGRESS")a.push("RESOLVED","ON_HOLD");}if(t.reporter_id===user){if(t.status==="RESOLVED")a.push("VERIFIED","REOPENED");if(t.status==="SUBMITTED")a.push("CANCELLED");}return [...new Set(a)];}
export const label=(s:string)=>s.toLowerCase().replaceAll("_"," ").replace(/^./,x=>x.toUpperCase());
export function csv(rows:Row[]){if(!rows.length)return "";const keys=Object.keys(rows[0]);const cell=(v:unknown)=>{let s=String(v??"");if(/^[=+\-@\t\r]/.test(s))s="'"+s;return '"'+s.replaceAll('"','""')+'"'};return [keys.map(cell).join(","),...rows.map(r=>keys.map(k=>cell(r[k])).join(","))].join("\n");}
export function download(name:string,data:string,type="text/csv"){const u=URL.createObjectURL(new Blob([data],{type}));const a=document.createElement("a");a.href=u;a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(u),1000);}

// Assignment RPC expects auth.users.id, not institution_members.id.
export function staffAssignmentOptions(members:Row[],department:string|null,recommendations:Row[]=[]):Row[]{
 const workload=new Map(recommendations.map(r=>[r.user_id,Number(r.workload)]));
 return members.filter(m=>m.role==="staff"&&m.active&&m.available&&m.department_id===department)
 .map(m=>({id:m.user_id,name:(m.full_name||m.user_id)+(workload.has(m.user_id)?" · "+workload.get(m.user_id)+" active":""),workload:workload.get(m.user_id)??Number.MAX_SAFE_INTEGER}))
 .sort((a,b)=>a.workload-b.workload||a.name.localeCompare(b.name));
}
