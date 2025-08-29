import React, { Suspense } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import { useAppStore, AppButton } from '@company/ui-kit';

const DashboardRemote = React.lazy(() => import('mfe_dashboard/App'));
const AnalyticsRemote = React.lazy(() => import('mfe_analytics/App'));

function Header() {
  const setUser = useAppStore(s => s.setUser);
  return <header style={{padding:12, background:'#1976d2', color:'#fff'}}>
    <h3 style={{display:'inline'}}>Shell</h3>
    <button style={{float:'right', marginTop:8}} onClick={() => setUser('Alice')}>Login as Alice</button>
  </header>;
}

function LeftNav() {
  return (
    <nav style={{width:200, padding:12, borderRight:'1px solid #ddd'}}>
      <ul style={{listStyle:'none', padding:0}}>
        <li><Link to="/dashboard">Dashboard</Link></li>
        <li><Link to="/analytics">Analytics</Link></li>
      </ul>
    </nav>
  );
}

function Footer(){ return <footer style={{padding:8, borderTop:'1px solid #ddd'}}>© Company</footer>; }

export const App = () => (
  <BrowserRouter>
    <div style={{display:'flex'}}>
      <LeftNav />
      <div style={{flex:1}}>
        <Header />
        <main style={{padding:16}}>
          <Suspense fallback={<div>Loading remote...</div>}>
            <Routes>
              <Route path="/dashboard/*" element={<DashboardRemote/>}/>
              <Route path="/analytics/*" element={<AnalyticsRemote/>}/>
              <Route path="/" element={<div>Welcome to Shell — choose an MFE</div>} />
            </Routes>
          </Suspense>
        </main>
        <Footer />
      </div>
    </div>
  </BrowserRouter>
);

if (document.getElementById('root')) {
  const root = createRoot(document.getElementById('root')!);
  root.render(<App />);
}
