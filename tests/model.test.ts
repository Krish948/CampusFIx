import {describe,it,expect} from "vitest";
import {actions,csv,staffAssignmentOptions,type Ticket} from "../src/model";
const t={id:"t",institution_id:"i",ticket_code:"CF-1",title:"Fan",description:"Fan stopped",status:"ASSIGNED",priority:"HIGH",reporter_id:"student",assigned_staff:"staff",department_id:"d",category_id:"c",room_id:"r",asset_id:null,sla_deadline:"2026-01-01",created_at:"2025-12-31",resolved_at:null,resolution_notes:null} satisfies Ticket;
describe("ticket UI affordances (server remains authoritative)",()=>{
 it("assigned worker can start",()=>expect(actions(t,"staff","staff")).toEqual(["IN_PROGRESS"]));
 it("assigned worker can resume an escalation",()=>expect(actions({...t,status:"ESCALATED"},"staff","staff")).toEqual(["IN_PROGRESS"]));
 it("other workers cannot start",()=>expect(actions(t,"staff","other")).toEqual([]));
 it("reporter can verify or reopen only after resolution",()=>expect(actions({...t,status:"RESOLVED"},"student","student")).toEqual(["VERIFIED","REOPENED"]));
 it("escapes spreadsheet formula injection",()=>expect(csv([{id:"1",title:"=1+1"}])).toContain("'=1+1"));
});

it("assigns by user ID and orders eligible staff by actual workload",()=>{
 const staff=(id:string,user_id:string,fields={})=>({id,user_id,role:"staff",active:true,available:true,department_id:"d",...fields});
 const result=staffAssignmentOptions([staff("membership-a","user-a"),staff("membership-b","user-b"),staff("membership-c","user-c",{active:false}),staff("membership-d","user-d",{department_id:"other"})],"d",[{id:"a",user_id:"user-a",workload:4},{id:"b",user_id:"user-b",workload:1}]);
 expect(result.map(r=>r.id)).toEqual(["user-b","user-a"]);
 expect(result[0].name).toContain("1 active");
});
