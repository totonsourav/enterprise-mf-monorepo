#!/usr/bin/env bash
set -euo pipefail
if [ $# -lt 1 ]; then
  echo "Usage: ./scripts/new-mfe.sh <mfe-name> [port]"
  exit 1
fi
MFE_NAME="$1"
PORT="${2:-3003}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APPS_DIR="$ROOT/apps"
MFE_DIR="$APPS_DIR/$MFE_NAME"
if [ -d "$MFE_DIR" ]; then
  echo "Error: $MFE_DIR already exists"
  exit 1
fi
mkdir -p "$MFE_DIR/src/pages" "$MFE_DIR/public"
cat > "$MFE_DIR/package.json" <<PKG
{
  "name": "${MFE_NAME}",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "start": "webpack serve --config webpack.config.js --mode development",
    "build": "webpack --config webpack.config.js --mode production"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.14.1",
    "@company/ui-kit": "workspace:*",
    "zustand": "^4.3.8"
  },
  "devDependencies": {
    "webpack": "^5.88.0",
    "webpack-cli": "^5.1.4",
    "webpack-dev-server": "^4.15.1",
    "html-webpack-plugin": "^5.5.3",
    "ts-loader": "^9.4.4",
    "typescript": "^5.3.0"
  }
}
PKG
cat > "$MFE_DIR/public/index.html" <<HTML
<!doctype html><html><head><meta charset="utf-8"/><title>$MFE_NAME</title></head><body><div id="root"></div></body></html>
HTML
cat > "$MFE_DIR/src/bootstrap.tsx" <<BOOT
import React from 'react';
import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import PageOne from './pages/PageOne';
import PageTwo from './pages/PageTwo';

export const App = () => (
  <BrowserRouter>
    <div style={{padding:16}}>
      <h2>$MFE_NAME</h2>
      <nav><Link to="/page1">Page1</Link> | <Link to="/page2">Page2</Link></nav>
      <Routes>
        <Route path="/page1" element={<PageOne/>}/>
        <Route path="/page2" element={<PageTwo/>}/>
        <Route path="/" element={<div>$MFE_NAME Home</div>} />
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
BOOT
cat > "$MFE_DIR/src/pages/PageOne.tsx" <<P1
import React from 'react';
import { AppButton } from '@company/ui-kit';
import { useAppStore } from '@company/ui-kit';

export default function PageOne(){
  const { counter, increment } = useAppStore();
  return <div><h3>$MFE_NAME - Page One</h3><AppButton label="Inc" onClick={increment}/><p>Counter: {counter}</p></div>;
}
P1
cat > "$MFE_DIR/src/pages/PageTwo.tsx" <<P2
import React from 'react';
import { useAppStore } from '@company/ui-kit';
export default function PageTwo(){
  const { counter } = useAppStore();
  return <div><h3>$MFE_NAME - Page Two</h3><p>Counter: {counter}</p></div>;
}
P2
cat > "$MFE_DIR/webpack.config.js" <<WCFG
const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const { ModuleFederationPlugin } = require('webpack').container;

module.exports = (_, argv) => ({
  entry: path.resolve(__dirname, './src/bootstrap.tsx'),
  mode: argv.mode || 'development',
  devServer: { port: ${PORT}, historyApiFallback: true },
  output: { publicPath: 'auto' },
  resolve: { extensions: ['.ts', '.tsx', '.js'], alias: { '@company/ui-kit': path.resolve(__dirname, '../..','packages','ui-kit','src') } },
  module: { rules: [{ test: /\\.tsx?$/, loader: 'ts-loader', exclude: /node_modules/ }] },
  plugins: [
    new ModuleFederationPlugin({
      name: '${MFE_NAME}',
      filename: 'remoteEntry.js',
      exposes: { './App': './src/bootstrap.tsx' },
      shared: {
        react: { singleton:true, requiredVersion:false },
        'react-dom': { singleton:true, requiredVersion:false },
        '@company/ui-kit': { singleton:true, requiredVersion:false },
        zustand: { singleton:true, requiredVersion:false }
      }
    }),
    new HtmlWebpackPlugin({ template: './public/index.html' })
  ]
});
WCFG

echo "✅ new-mfe: $MFE_NAME created at apps/$MFE_NAME (port: $PORT)"
