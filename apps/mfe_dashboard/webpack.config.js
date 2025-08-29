const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const { ModuleFederationPlugin } = require('webpack').container;

module.exports = (_, argv) => ({
  entry: path.resolve(__dirname, './src/bootstrap.tsx'),
  mode: argv.mode || 'development',
  devServer: { port: 3001, historyApiFallback: true },
  output: { publicPath: 'auto' },
  resolve: { extensions: ['.ts', '.tsx', '.js'], alias: { '@company/ui-kit': path.resolve(__dirname, '../..','packages','ui-kit','src') } },
  module: { rules: [{ test: /\.tsx?$/, loader: 'ts-loader', exclude: /node_modules/ }] },
  plugins: [
    new ModuleFederationPlugin({
      name: 'mfe_dashboard',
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
  ],
  resolve: {
  extensions: [".tsx", ".ts", ".js"],
  alias: {
    "@company/ui-kit": path.resolve(__dirname, "../../packages/ui-kit/dist")
  }
},
});
