"use strict";
const C=require("../core.js"),A=require("../asag.js"),S=require("../checkpoint.js"),V=require("../terrain-volume.js");
const suites=[["core",()=>require("./core.test.js")(C)],["six scripted routes",()=>require("./route.test.js")(C)],["industry",()=>require("./industry.test.js")(C)],["ASAG/checkpoint",()=>require("./asag-checkpoint.test.js")(C,A,S)],["volume",()=>require("./volume.test.js")(V)],["engineering",()=>require("./engineering.test.js")(C)],["live volume",()=>require("./live-volume.test.js")(C)]];
let total=0;for(const [name,run] of suites){const n=run();total+=n;console.log(name+": "+n+" assertions passed")}require("./wildlife.test.js");console.log("Total counted assertions: "+total+"; additional wildlife fixture passed.");
