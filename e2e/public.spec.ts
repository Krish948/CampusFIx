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
