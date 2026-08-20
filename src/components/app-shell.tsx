"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { Icon } from "./icons";

const links=[{href:"/",label:"Home",icon:"home"},{href:"/vendors",label:"Vendors",icon:"vendors"},{href:"/projects",label:"Projects",icon:"projects"},{href:"/compliance",label:"Compliance",icon:"shield"}];
export function AppShell({children}:{children:React.ReactNode}){
 const path=usePathname();
 return <div className="shell">
  <aside className="sidebar">
   <div className="brand"><div className="brand-mark">B</div><span>BuildBase</span></div>
   <nav>{links.map(l=><Link key={l.href} className={(l.href==="/"?path===l.href:path.startsWith(l.href))?"active":""} href={l.href}><Icon name={l.icon}/><span>{l.label}</span>{l.label==="Compliance"&&<b>3</b>}</Link>)}</nav>
   <div className="sidebar-bottom"><Link href="/admin"><span className="gear">⚙</span><span>Admin</span></Link><div className="user"><div className="avatar">JD</div><div><strong>Jordan Davis</strong><small>Project Manager</small></div><span>⌄</span></div></div>
  </aside>
  <div className="main"><header className="topbar"><button className="mobile-brand">B</button><button className="global-search"><Icon name="search"/><span>Search vendors, contacts, projects...</span><kbd>⌘ K</kbd></button><button className="icon-button"><Icon name="bell"/><i/></button><button className="top-add"><Icon name="plus" size={16}/>Add vendor</button></header>{children}</div>
  <nav className="mobile-nav">{links.slice(0,4).map(l=><Link href={l.href} key={l.href}><Icon name={l.icon}/><span>{l.label}</span></Link>)}</nav>
 </div>
}
