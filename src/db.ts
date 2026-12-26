import {createClient} from "@supabase/supabase-js";
const url=import.meta.env.VITE_SUPABASE_URL,key=import.meta.env.VITE_SUPABASE_ANON_KEY;
export const configured=Boolean(url&&key);
export const db=createClient(url||"https://not-configured.invalid",key||"not-configured",{auth:{persistSession:configured,autoRefreshToken:configured,detectSessionInUrl:configured}});
export async function rpc<T=any>(fn:string,args:Record<string,unknown>={}){if(!configured)throw Error("Connect Supabase to use this feature.");const {data,error}=await db.rpc(fn,args);if(error)throw Error(error.message);return data as T;}
export async function rows(table:string,i:string,limit=100){const {data,error}=await db.from(table).select("*").eq("institution_id",i).limit(limit);if(error)throw Error(error.message);return data||[];}
