import './globals.css';
import type { Metadata } from 'next';
export const metadata: Metadata = { title: "MUTABA'AH | Monitoring Murid", description: 'Pengelolaan absensi dan perkembangan murid.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="id"><body>{children}</body></html>; }
