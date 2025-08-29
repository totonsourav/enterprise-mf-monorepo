const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');
const { ModuleFederationPlugin } = require('webpack').container;

module.exports = (_, argv) => ({
  entry: path.resolve(__dirname, './src/index.tsx'),
  mode: argv.mode || 'development',
  devServer: { port: 3000, historyApiFallback: true },
  output: { publicPath: 'auto' },

  // Compile ui-kit from source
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
          path.resolve(__dirname, '../../packages/ui-kit/src')
        ],
        use: [
          {
            loader: 'ts-loader',
            options: { transpileOnly: true } // avoid cross-project TS6059
          }
        ]
      }
    ]
  },

  plugins: [
    new ModuleFederationPlugin({
      name: 'shell',
      remotes: {
        mfe_dashboard: 'mfe_dashboard@http://localhost:3001/remoteEntry.js',
        mfe_analytics: 'mfe_analytics@http://localhost:3002/remoteEntry.js'
      },
      shared: {
        react: { singleton: true, requiredVersion: false },
        'react-dom': { singleton: true, requiredVersion: false },
        zustand: { singleton: true, requiredVersion: false }
      }
    }),
    new HtmlWebpackPlugin({ template: './public/index.html' })
  ]
});