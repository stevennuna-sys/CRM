import Link from "next/link";
import { AppShell } from "@/components/app-shell";
import { Icon } from "@/components/icons";
import { vendors } from "@/lib/data";

export default function Home(){return <AppShell><main className="page">
 <div className="welcome"><div><p>Thursday, August 20</p><h1>Good morning, Jordan</h1><span>Here’s what’s happening with your vendor network.</span></div><Link className="primary-button" href="/vendors?add=1"><Icon name="plus" size={16}/>Add vendor</Link></div>
 <section className="stats">
  <div><span className="stat-icon blue"><Icon name="vendors"/></span><p>Active vendors</p><strong>248</strong><small className="up">↑ 12 <em>this month</em></small></div>
  <div><span className="stat-icon green"><Icon name="shield"/></span><p>Approved vendors</p><strong>186</strong><small><em>75% of active</em></small></div>
  <div><span className="stat-icon amber">!</span><p>Documents expiring</p><strong>8</strong><small className="warn">Within 30 days</small></div>
  <div><span className="stat-icon purple"><Icon name="star"/></span><p>Your favourites</p><strong>14</strong><small><em>Across 9 trades</em></small></div>
 </section>
 <section className="content-grid"><div className="panel"><div className="panel-head"><div><h2>Recently viewed</h2><p>Vendors you opened recently</p></div><Link href="/vendors">View all <Icon name="chevron" size={14}/></Link></div>
  <div className="recent-list">{vendors.slice(0,4).map((v,i)=><Link href={`/vendors/${v.id}`} key={v.id}><span className={`vendor-logo ${v.color}`}>{v.initials}</span><div><strong>{v.name}</strong><small>{v.trade} · {v.location}</small></div>{v.preferred&&<span className="preferred"><Icon name="star" size={12}/> Preferred</span>}<span className="time">{["10 min ago","Yesterday","3 days ago","1 week ago"][i]}</span><Icon name="chevron" size={16}/></Link>)}</div>
 </div><aside className="panel quick"><div className="panel-head"><div><h2>Quick actions</h2><p>Common tasks</p></div></div><Link href="/vendors?add=1"><span className="quick-icon blue"><Icon name="plus"/></span><div><strong>Add a new vendor</strong><small>Create a profile in seconds</small></div><Icon name="chevron" size={16}/></Link><Link href="/vendors"><span className="quick-icon green"><Icon name="search"/></span><div><strong>Find a vendor</strong><small>Search by trade or location</small></div><Icon name="chevron" size={16}/></Link><Link href="/compliance"><span className="quick-icon amber"><Icon name="shield"/></span><div><strong>Review compliance</strong><small>3 items need attention</small></div><Icon name="chevron" size={16}/></Link></aside></section>
 <section className="panel updates"><div className="panel-head"><div><h2>Recent updates</h2><p>Latest changes across your vendor network</p></div><Link href="/vendors">View activity <Icon name="chevron" size={14}/></Link></div><div className="update-row"><span className="avatar small">AM</span><p><strong>Alex Morgan</strong> added <b>Coastal Fire Protection</b> as a new vendor<small>12 minutes ago</small></p><span className="badge">New vendor</span></div><div className="update-row"><span className="avatar small teal">SK</span><p><strong>Sam Kim</strong> uploaded an insurance certificate for <b>Harbour Mechanical</b><small>1 hour ago</small></p><span className="badge document">Document</span></div></section>
 </main></AppShell>}
