import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "BuildBase — Vendor CRM",
  description: "A lightweight construction vendor intelligence system",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
