export type Vendor = {
  id: string; name: string; initials: string; color: string; trade: string; type: string;
  contact: string; role: string; phone: string; email: string; location: string; status: string;
  rating: number; reviews: number; lastUsed: string; approved?: boolean; preferred?: boolean; favourite?: boolean;
};

export const vendors: Vendor[] = [
  { id:"atlas-electric", name:"Atlas Electrical Group", initials:"AE", color:"blue", trade:"Electrical", type:"Subcontractor", contact:"Marcus Chen", role:"Principal", phone:"(902) 555-0142", email:"marcus@atlaselectrical.ca", location:"Halifax, NS", status:"Active", rating:4.9, reviews:12, lastUsed:"2 weeks ago", approved:true, preferred:true, favourite:true },
  { id:"northstar-concrete", name:"Northstar Concrete Ltd.", initials:"NC", color:"amber", trade:"Concrete", type:"Subcontractor", contact:"Sarah Mitchell", role:"Estimator", phone:"(902) 555-0188", email:"sarah@northstar.ca", location:"Dartmouth, NS", status:"Active", rating:4.7, reviews:8, lastUsed:"1 month ago", approved:true },
  { id:"harbour-hvac", name:"Harbour Mechanical", initials:"HM", color:"teal", trade:"HVAC", type:"Subcontractor", contact:"David Okafor", role:"Project Manager", phone:"(902) 555-0116", email:"david@harbourmechanical.ca", location:"Bedford, NS", status:"Under Review", rating:4.2, reviews:5, lastUsed:"3 months ago" },
  { id:"maritime-millwork", name:"Maritime Millwork & Design", initials:"MM", color:"purple", trade:"Millwork", type:"Supplier", contact:"Elena Rossi", role:"Sales Director", phone:"(902) 555-0164", email:"elena@maritimemillwork.ca", location:"Halifax, NS", status:"Active", rating:4.8, reviews:10, lastUsed:"5 days ago", approved:true, preferred:true },
  { id:"pinnacle-roofing", name:"Pinnacle Roofing Systems", initials:"PR", color:"red", trade:"Roofing", type:"Subcontractor", contact:"James Walker", role:"Owner", phone:"(902) 555-0199", email:"james@pinnacleroofing.ca", location:"Truro, NS", status:"Do Not Use", rating:2.1, reviews:4, lastUsed:"1 year ago" },
  { id:"greenline-landscape", name:"Greenline Landscape Co.", initials:"GL", color:"green", trade:"Landscaping", type:"Subcontractor", contact:"Priya Singh", role:"Operations", phone:"(902) 555-0135", email:"priya@greenline.ca", location:"Halifax, NS", status:"Active", rating:4.6, reviews:7, lastUsed:"2 months ago", approved:true },
];

export const trades = ["All trades", "Electrical", "Concrete", "HVAC", "Millwork", "Roofing", "Landscaping"];
