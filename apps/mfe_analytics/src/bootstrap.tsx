import React from 'react';
import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import PageOne from './pages/PageOne';
import PageTwo from './pages/PageTwo';

export const App = () => (
  <BrowserRouter>
    <div style={{padding:16}}>
      <h2>mfe_analytics</h2>
      <nav><Link to="/page1">Page1</Link> | <Link to="/page2">Page2</Link></nav>
      <Routes>
        <Route path="/page1" element={<PageOne/>}/>
        <Route path="/page2" element={<PageTwo/>}/>
        <Route path="/" element={<div>mfe_analytics Home</div>} />
      </Routes>
    </div>
  </BrowserRouter>
);

if (document.getElementById('root')) {
  import('react-dom/client').then(({ createRoot }) => {
    const root = createRoot(document.getElementById('root')!);
    root.render(<App />);
  });
}
