import React from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import PageOne from './pages/PageOne';
import PageTwo from './pages/PageTwo';

const App = () => (
  <BrowserRouter>
    <div style={{ padding: 16 }}>
      <h2>mfe_analytics</h2>
      <nav><Link to="/page1">Page1</Link> | <Link to="/page2">Page2</Link></nav>
      <Routes>
        <Route path="/page1" element={<PageOne />} />
        <Route path="/page2" element={<PageTwo />} />
        <Route path="/" element={<div>mfe_analytics Home</div>} />
      </Routes>
    </div>
  </BrowserRouter>
);

console.log('[mfe_analytics] bootstrap start');
let el = document.getElementById('root');
if (!el) {
  console.warn('[mfe_analytics] No #root in HTML, creating one for debugging');
  const div = document.createElement('div');
  div.id = 'root';
  document.body.appendChild(div);
  el = div;
}
createRoot(el!).render(<App />);
console.log('[mfe_analytics] mounted');