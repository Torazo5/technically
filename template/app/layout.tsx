import type { Metadata } from 'next'
import './style.css'

export const metadata: Metadata = { title: 'Your app', description: 'An app built with Technically' }

export default function Layout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body><main>{children}</main></body></html>
}
