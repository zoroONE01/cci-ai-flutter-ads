/** @type {import('style-dictionary').Config} */
module.exports = {
  source: ['tokens.json'],
  platforms: {
    // iOS Swift
    ios: {
      transformGroup: 'ios-swift',
      prefix: 'CCI',
      buildPath: 'ios/DesignTokens/',
      files: [{
        destination: 'Colors.swift',
        filter: (token) => token.path[0] === 'color',
        format: 'ios-swift/class',
        className: 'CCIColors',
      }, {
        destination: 'Spacing.swift',
        filter: (token) => token.path[0] === 'spacing',
        format: 'ios-swift/class',
        className: 'CCISpacing',
      }],
    },

    // Android XML
    android: {
      transformGroup: 'android',
      prefix: 'cci',
      buildPath: 'android/src/main/res/values/',
      files: [{
        destination: 'colors.xml',
        filter: (token) => token.path[0] === 'color',
        format: 'android/colors',
      }, {
        destination: 'dimens.xml',
        filter: (token) => token.path[0] === 'spacing' || token.path[0] === 'radius',
        format: 'android/dimens',
      }],
    },

    // Web CSS custom properties
    web: {
      transformGroup: 'css',
      prefix: 'cci',
      buildPath: 'web/tokens/',
      files: [{
        destination: 'tokens.css',
        format: 'css/variables',
        filter: (token) => token.path[0] === 'color',
      }, {
        destination: 'tokens-spacing.css',
        format: 'css/variables',
        filter: (token) => token.path[0] === 'spacing',
      }],
    },

    // Raw JSON for other tools
    json: {
      transformGroup: 'json',
      buildPath: 'dist/',
      files: [{
        destination: 'tokens.json',
        format: 'json/flat',
      }],
    },
  },
};
