"use client";
import { useMemo, useState } from "react";
import Link from "next/link";
import { AppShell } from "@/components/app-shell";
import { Icon } from "@/components/icons";
import { trades, vendors } from "@/lib/data";

export default function Vendors(){const [query,setQuery]=useState("");const [trade,setTrade]=useState("All trades");const list=useMemo(()=>vendors.filter(v=>(trade==="All trades"||v.trade===trade)&&`${v.name} ${v.contact} ${v.email} ${v.phone} ${v.location}`.toLowerCase().includes(query.toLowerCase())),[query,trade]);return <AppShell><main className="page vendor-page">
 <div className="page-title"><div><h1>Vendors</h1><p>{vendors.length} vendors across your network</p></div><button className="primary-button"><Icon name="plus" size={16}/>Add vendor</button></div>
 <div className="directory-tools"><label><Icon name="search"/><input aria-label="Search vendors" value={query} onChange={e=>setQuery(e.target.value)} placeholder="Search vendors, contacts, phone or email..."/></label><select aria-label="Filter by trade" value={trade} onChange={e=>setTrade(e.target.value)}>{trades.map(t=><option key={t}>{t}</option>)}</select><button className="secondary-button"><Icon name="filter" size={16}/>More filters</button></div>
 <div className="filter-row"><button className="filter-active">All vendors <span>{vendors.length}</span></button><button>Approved <span>4</span></button><button>Preferred <span>2</span></button><button>Favourites <span>1</span></button></div>
 <section className="vendor-table"><div className="table-head"><span>Vendor</span><span>Contact</span><span>Location</span><span>Status</span><span>Rating</span><span>Last used</span><span></span></div>{list.map(v=><Link className="vendor-row" href={`/vendors/${v.id}`} key={v.id}><span className="vendor-cell"><span className={`vendor-logo ${v.color}`}>{v.initials}</span><span><strong>{v.name}</strong><small>{v.trade} · {v.type}</small></span>{v.favourite&&<Icon name="star" size={15} className="star-filled"/>}</span><span className="contact-cell"><strong>{v.contact}</strong><small>{v.email}</small></span><span>{v.location}</span><span><i className={`status ${v.status.toLowerCase().replaceAll(" ","-")}`}>{v.status}</i></span><span className="rating"><Icon name="star" size={14}/><strong>{v.rating}</strong><small>({v.reviews})</small></span><span>{v.lastUsed}</span><span><Icon name="dots"/></span></Link>)}{list.length===0&&<div className="empty"><Icon name="search" size={28}/><h3>No vendors found</h3><p>Try changing your search or filters.</p></div>}</section>
 </main></AppShell>}
