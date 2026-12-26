import {test,expect} from "@playwright/test";
test("landing, pricing and authentication routes render",async({page})=>{
 await page.goto("/");await expect(page.getByRole("heading",{name:/Fix campus issues/})).toBeVisible();
 await page.getByRole("link",{name:"Pricing",exact:true}).click();await expect(page.getByText("₹999")).toBeVisible();
 await page.getByRole("button",{name:"Log in"}).click();await expect(page.getByRole("heading",{name:"Welcome back"})).toBeVisible();
 await expect(page.getByText("Supabase is not configured.",{exact:false})).toBeVisible();
});
test("mobile landing fits at 390px and report route requires authentication",async({page})=>{
 await page.setViewportSize({width:390,height:844});await page.goto("/");
 expect(await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth)).toBe(true);
 await page.goto("/#/app/report");await expect(page.getByRole("heading",{name:"Welcome back"})).toBeVisible();
});


test("six role portals are visible and choosing one does not grant access",async({page})=>{
 await page.goto("/#/auth/login");
 const roles=page.getByRole("group",{name:"Choose your portal"});
 for(const name of ["Student","Faculty","Maintenance staff","Department coordinator","Institution admin","Platform super admin"])await expect(roles.getByRole("button",{name:new RegExp("^"+name)})).toBeVisible();
 await roles.getByRole("button",{name:/^Student/}).click();
 await expect(roles.getByRole("button",{name:/^Student/})).toHaveAttribute("aria-pressed","true");
 await expect(page).toHaveURL(/portal=student/);
 await page.getByRole("link",{name:"Create account",exact:true}).click();
 await expect(page.getByText("You will need an invitation from your institution",{exact:false})).toBeVisible();
 await expect(page.getByRole("heading",{name:"Create your account"})).toBeVisible();
});
test("public pilot signup explicitly uses institution admin portal",async({page})=>{
 await page.goto("/");
 await page.getByRole("button",{name:"Get started"}).click();
 await expect(page.getByRole("heading",{name:"Register an institution"})).toBeVisible();
 await expect(page).toHaveURL(/portal=admin/);
});
