import {describe,it,expect} from "vitest";
import {parsePortal,eligibleMemberships,canRegisterInstitution,inviteToken} from "../src/portals";
describe("role portals are navigation, not authorization",()=>{
 const memberships=[{role:"admin",institution_id:"one"},{role:"student",institution_id:"two"}];
 it("does not display admin membership when student is selected",()=>expect(eligibleMemberships(memberships,"student")).toEqual([memberships[1]]));
 it("rejects mismatched role",()=>expect(eligibleMemberships(memberships,"faculty")).toEqual([]));
 it("recognizes all supported portals and ignores unknown values",()=>{expect(parsePortal("staff")).toBe("staff");expect(parsePortal("platform")).toBe("platform");expect(parsePortal("superuser")).toBe(null)});
 it("only offers institution creation for admin intent without invitation",()=>{expect(canRegisterInstitution("admin",false)).toBe(true);expect(canRegisterInstitution("admin",true)).toBe(false);expect(canRegisterInstitution("student",false)).toBe(false);expect(canRegisterInstitution(null,false)).toBe(false)});
 it("extracts a token from a Pages invite URL and rejects bad tokens",()=>{const id="12345678-1234-1234-1234-123456789abc";expect(inviteToken("https://example.com/campusfix/?invite="+id+"#/auth/register")).toBe(id);expect(inviteToken(id)).toBe(id);expect(inviteToken("bad")).toBe(null)});
});
