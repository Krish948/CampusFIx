import type {Role} from "./model";
export type Portal=Role|"platform";
export const portals=[
 {id:"student",name:"Student",description:"Report campus issues and track repairs."},
 {id:"faculty",name:"Faculty",description:"Report classroom and department issues."},
 {id:"staff",name:"Maintenance staff",description:"View assignments and update repair progress."},
 {id:"coordinator",name:"Department coordinator",description:"Review and assign departmental tickets."},
 {id:"admin",name:"Institution admin",description:"Manage an institution and invite members."},
 {id:"platform",name:"Platform super admin",description:"Manage the CampusFix platform."},
] as const;
export function parsePortal(value:string|null):Portal|null{return portals.some(p=>p.id===value)?value as Portal:null;}
export function portalName(p:Portal|null){return portals.find(x=>x.id===p)?.name||"Workspace";}
export function eligibleMemberships<T extends {role:string}>(members:T[],portal:Portal|null):T[]{return portal?members.filter(m=>m.role===portal):members;}
export function canRegisterInstitution(portal:Portal|null,hasInvitation:boolean){return portal==="admin"&&!hasInvitation;}
export function inviteToken(input:string):string|null{const v=input.trim();let token=v;try{token=new URL(v).searchParams.get("invite")||""}catch{}return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(token)?token:null;}
