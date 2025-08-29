const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const { ModuleFederationPlugin } = require('webpack').container;

module.exports = (_, argv) => ({
  entry: path.resolve(__dirname, './src/index.ts'), // was ./src/bootstrap.tsx
  mode: argv.mode || 'development',
  devServer: { port: 3002, historyApiFallback: true },
  output: { publicPath: 'auto' },

  // Single resolve block. Point ui-kit to source to avoid needing dist.
  resolve: {
    extensions: ['.tsx', '.ts', '.js'],
    alias: {
      '@company/ui-kit': path.resolve(__dirname, '../../packages/ui-kit/src')
    }
  },

  module: {
    rules: [
      {
        test: /\.[jt]sx?$/,
        include: [
          path.resolve(__dirname, 'src'),
          // Also compile ui-kit sources
          path.resolve(__dirname, '../../packages/ui-kit/src')
        ],
        use: [
          {
            loader: 'ts-loader',
            options: { transpileOnly: true }
          }
        ]
      }
    ]
  },

  plugins: [
  new ModuleFederationPlugin({
    name: 'mfe_analytics',
    filename: 'remoteEntry.js',
    exposes: { './App': './src/App' }, // change to App component
    shared: {
      react: { singleton: true, requiredVersion: false },
      'react-dom': { singleton: true, requiredVersion: false },
      zustand: { singleton: true, requiredVersion: false }
    }
  }),
  new HtmlWebpackPlugin({ template: './public/index.html' })
]
});