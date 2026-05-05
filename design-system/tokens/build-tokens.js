#!/usr/bin/env node
/**
 * CCI.AI Design Token Builder
 * Generates tokens for Flutter, iOS, Android, Web from tokens.json
 * No external dependencies — pure Node.js.
 *
 * Usage: node build-tokens.js [flutter|ios|android|web|all]
 */

const path = require('path');
const fs = require('fs');

// ── Reference resolver ─────────────────────────────────────────────────────
// Resolves {category.key} references to actual values
// e.g. "{color.primary}" → "#F21E78"

function resolveReference(value, tokens) {
  if (typeof value !== 'string') return value;
  const match = value.match(/^\{(.+)\}$/);
  if (!match) return value;
  const ref = match[1]; // e.g. "color.primary"
  const parts = ref.split('.');
  let resolved = tokens;
  for (const p of parts) {
    if (resolved && typeof resolved === 'object' && p in resolved) {
      resolved = resolved[p];
    } else {
      return value; // unresolved
    }
  }
  // If resolved is a token object with .value, recurse
  if (resolved && typeof resolved === 'object' && 'value' in resolved) {
    return resolveReference(resolved.value, tokens);
  }
  return resolved;
}

function resolveAllTokens(tokens) {
  const resolved = JSON.parse(JSON.stringify(tokens));
  function resolveObj(obj) {
    for (const [k, v] of Object.entries(obj)) {
      if (v && typeof v === 'object') {
        if ('value' in v && typeof v.value === 'string') {
          obj[k].value = resolveReference(v.value, tokens);
        } else {
          resolveObj(v);
        }
      }
    }
  }
  resolveObj(resolved);
  return resolved;
}

// Flatten nested tokens for platform generators
// e.g. { semantic: { color: { brand: { primary: {...} } } } } → { "semantic.color.brand.primary": {...} }
function flattenTokens(obj, prefix = '') {
  const result = {};
  for (const [key, val] of Object.entries(obj)) {
    const newKey = prefix ? prefix + '.' + key : key;
    if (val && typeof val === 'object' && 'value' in val) {
      result[newKey] = val;
    } else if (val && typeof val === 'object') {
      Object.assign(result, flattenTokens(val, newKey));
    }
  }
  return result;
}

// ── Flutter ─────────────────────────────────────────────────────────────────

function dartSafeName(name) {
  let safe = name;
  safe = safe.replace(/^2xl$/, 'xxl').replace(/^3xl$/, 'xxxl');
  if (/^\d/.test(safe)) safe = 'space' + safe;
  return safe;
}

function flutterOutput(resolvedTokens) {
  const outDir = path.join(rootDir, 'src', 'packages', 'core_design_system', 'lib', 'gen');
  fs.mkdirSync(outDir, { recursive: true });

  const colors    = resolvedTokens.color    || {};
  const spacing   = resolvedTokens.spacing  || {};
  const radius    = resolvedTokens.radius   || {};
  const shadows   = resolvedTokens.shadow   || {};
  const typography = resolvedTokens.typography || {};
  const semantic  = resolvedTokens.semantic || {};
  const dark      = resolvedTokens.dark    || {};

  // app_colors.dart — primitives only
  const colorLines = Object.keys(colors).map(k => {
    const hex = colors[k].value.replace('#', '');
    return '  static const Color ' + k + ' = Color(0xFF' + hex.toUpperCase() + ');';
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_colors.dart'),
    "import 'package:flutter/material.dart';\n\nclass AppColors {\n  AppColors._();\n\n" + colorLines + "\n}\n");

  // app_spacing.dart
  const spacingLines = Object.keys(spacing).map(k =>
    '  static const double ' + dartSafeName(k) + ' = ' + parseFloat(spacing[k].value) + ';'
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_spacing.dart'),
    "class AppSpacing {\n  AppSpacing._();\n\n" + spacingLines + "\n}\n");

  // app_radius.dart
  const radiusLines = Object.keys(radius).map(k =>
    '  static const double ' + dartSafeName(k) + ' = ' + parseFloat(radius[k].value) + ';'
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_radius.dart'),
    "class AppRadius {\n  AppRadius._();\n\n" + radiusLines + "\n}\n");

  // app_shadows.dart
  const shadowLines = Object.keys(shadows).map(k => {
    const s = shadows[k].value;
    const rgbaMatch = s.match(/rgba?\((\d+),(\d+),(\d+),?([\d.]*)\)/);
    if (!rgbaMatch) return '  // static const BoxShadow ' + k + ' = /* parse error */;';
    const r = parseInt(rgbaMatch[1]);
    const g = parseInt(rgbaMatch[2]);
    const b = parseInt(rgbaMatch[3]);
    const a = rgbaMatch[4] || '1';
    const offsetMatch = s.match(/(\d+)px\s+(\d+)px/);
    const blurMatch = s.match(/(\d+)px/);
    const ox = offsetMatch ? offsetMatch[1] : '0';
    const oy = offsetMatch ? offsetMatch[2] : '0';
    const blur = blurMatch ? blurMatch[1] : '0';
    const hex = r.toString(16).padStart(2,'0') + g.toString(16).padStart(2,'0') + b.toString(16).padStart(2,'0');
    const alphaHex = Math.round(parseFloat(a) * 255).toString(16).padStart(2,'0');
    return '  static const BoxShadow ' + k + " = BoxShadow(\n    color: Color(0x" + (alphaHex + hex).toUpperCase() + "),\n    offset: Offset(" + ox + ", " + oy + "),\n    blurRadius: " + blur + ",\n  );";
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_shadows.dart'),
    "import 'package:flutter/material.dart';\n\nclass AppShadows {\n  AppShadows._();\n\n" + shadowLines + "\n}\n");

  // app_typography.dart — from typography.fontSize, .fontWeight, .letterSpacing, .lineHeight
  const fontSizes    = typography.fontSize        || {};
  const fontWeights  = typography.fontWeight      || {};
  const letterSpaces = typography.letterSpacing   || {};
  const lineHeights  = typography.lineHeight      || {};

  const typoLines = Object.keys(fontSizes).map(k => {
    const safe = dartSafeName(k);
    const size = parseFloat(fontSizes[k].value);
    const fwVal  = fontWeights.regular ? parseInt(fontWeights.regular.value) : 400;
    const lsVal  = letterSpaces.normal ? parseFloat(letterSpaces.normal.value) : 0;
    const lhVal  = lineHeights.normal  ? parseFloat(lineHeights.normal.value)  : 1.5;
    return `  static const TextStyle ${safe} = TextStyle(\n    fontFamily: AppAssets.fontFamily,\n    fontSize: ${size},\n    fontWeight: FontWeight.w${fwVal},\n    letterSpacing: ${lsVal},\n    height: ${lhVal},\n  );`;
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_typography.dart'),
    "import 'package:flutter/material.dart';\nimport 'assets.gen.dart';\n\nclass AppTypography {\n  AppTypography._();\n\n" + typoLines + "\n}\n");

  // app_semantic_colors.dart — semantic color aliases with resolved values
  const semColors = semantic.color || {};
  const semColorLines = [];
  function flattenSemanticColors(obj, path = '') {
    for (const [k, v] of Object.entries(obj)) {
      const newPath = path ? path + k.charAt(0).toUpperCase() + k.slice(1) : k;
      if (v && typeof v === 'object' && 'value' in v) {
        const hex = v.value.replace('#', '');
        semColorLines.push('  static const Color ' + newPath + ' = Color(0xFF' + hex.toUpperCase() + ');');
      } else if (v && typeof v === 'object') {
        flattenSemanticColors(v, newPath);
      }
    }
  }
  flattenSemanticColors(semColors);
  fs.writeFileSync(path.join(outDir, 'app_semantic_colors.dart'),
    "import 'package:flutter/material.dart';\n\n// Semantic color tokens — resolved from primitives\nclass AppSemanticColors {\n  AppSemanticColors._();\n\n" + semColorLines.join('\n') + "\n}\n");

  // app_semantic_spacing.dart
  const semSpacing = semantic.spacing || {};
  const semSpacingLines = Object.keys(semSpacing).map(k =>
    '  static const double ' + dartSafeName(k) + ' = ' + parseFloat(semSpacing[k].value) + ';'
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_semantic_spacing.dart'),
    "// Semantic spacing tokens (component-specific)\nclass AppSemanticSpacing {\n  AppSemanticSpacing._();\n\n" + semSpacingLines + "\n}\n");

  // app_dark_colors.dart
  const darkColors = dark.color || {};
  const darkColorLines = [];
  function flattenDarkColors(obj, path = '') {
    for (const [k, v] of Object.entries(obj)) {
      const newPath = path ? path + k.charAt(0).toUpperCase() + k.slice(1) : k;
      if (v && typeof v === 'object' && 'value' in v) {
        const hex = v.value.replace('#', '');
        darkColorLines.push('  static const Color ' + newPath + ' = Color(0xFF' + hex.toUpperCase() + ');');
      } else if (v && typeof v === 'object') {
        flattenDarkColors(v, newPath);
      }
    }
  }
  flattenDarkColors(darkColors);
  fs.writeFileSync(path.join(outDir, 'app_dark_colors.dart'),
    "import 'package:flutter/material.dart';\n\n// Dark mode color tokens\nclass AppDarkColors {\n  AppDarkColors._();\n\n" + darkColorLines.join('\n') + "\n}\n");

  // app_dark_spacing.dart
  const darkSpacing = dark.spacing || {};
  const darkSpacingLines = Object.keys(darkSpacing).map(k =>
    '  static const double ' + dartSafeName(k) + ' = ' + parseFloat(darkSpacing[k].value) + ';'
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_dark_spacing.dart'),
    "// Dark mode spacing tokens\nclass AppDarkSpacing {\n  AppDarkSpacing._();\n\n" + darkSpacingLines + "\n}\n");

  // assets.gen.dart
  fs.writeFileSync(path.join(outDir, 'assets.gen.dart'),
    "// Generated — do not edit.\n// Source: design-system/tokens/tokens.json\n\nclass AppAssets {\n  AppAssets._();\n\n  static const String fontFamily = 'Inter';\n}\n");

  console.log('Flutter -> ' + outDir);
  return outDir;
}

// ── iOS Swift ────────────────────────────────────────────────────────────────

function hexToRgb(hex) {
  const h = hex.replace('#', '');
  return {
    r: parseInt(h.slice(0, 2), 16),
    g: parseInt(h.slice(2, 4), 16),
    b: parseInt(h.slice(4, 6), 16),
    a: h.length === 8 ? parseInt(h.slice(6, 8), 16) : 255,
  };
}

function iosOutput(resolvedTokens) {
  const outDir = path.join(tokensDir, '..', 'output', 'ios');
  fs.mkdirSync(outDir, { recursive: true });

  const colors   = resolvedTokens.color   || {};
  const spacing  = resolvedTokens.spacing || {};
  const radius   = resolvedTokens.radius   || {};

  const colorLines = Object.keys(colors).map(k => {
    const rgb = hexToRgb(colors[k].value);
    const r = (rgb.r / 255).toFixed(3);
    const g = (rgb.g / 255).toFixed(3);
    const b = (rgb.b / 255).toFixed(3);
    return '  static let ' + k + ' = UIColor(red: ' + r + ', green: ' + g + ', blue: ' + b + ', alpha: 1.0)';
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'CCIColors.swift'),
    'import UIKit\n\nstruct CCIColors {\n  private init() {}\n\n' + colorLines + '\n}\n');

  const spacingLines = Object.keys(spacing).map(k =>
    '  static let ' + k + ': CGFloat = ' + spacing[k].value
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'CCISpacing.swift'),
    'import UIKit\n\nstruct CCISpacing {\n  private init() {}\n\n' + spacingLines + '\n}\n');

  const radiusLines = Object.keys(radius).map(k =>
    '  static let ' + k + ': CGFloat = ' + radius[k].value
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'CCIRadius.swift'),
    'import UIKit\n\nstruct CCIRadius {\n  private init() {}\n\n' + radiusLines + '\n}\n');

  console.log('iOS Swift -> ' + outDir);
  return outDir;
}

// ── Android XML ───────────────────────────────────────────────────────────────

function androidOutput(resolvedTokens) {
  const outDir = path.join(tokensDir, '..', 'output', 'android');
  fs.mkdirSync(outDir, { recursive: true });

  const colors   = resolvedTokens.color   || {};
  const spacing  = resolvedTokens.spacing  || {};
  const radius   = resolvedTokens.radius   || {};

  const colorLines = Object.keys(colors).map(k =>
    '  <color name="cci_' + k + '">' + colors[k].value + '</color>'
  ).join('\n');
  fs.writeFileSync(path.join(outDir, 'cci_colors.xml'),
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n' + colorLines + '\n</resources>\n');

  const dimenLines = [];
  Object.keys(spacing).forEach(k => {
    dimenLines.push('  <dimen name="cci_' + k + '">' + spacing[k].value + 'dp</dimen>');
  });
  Object.keys(radius).forEach(k => {
    dimenLines.push('  <dimen name="cci_radius_' + k + '">' + radius[k].value + 'dp</dimen>');
  });
  fs.writeFileSync(path.join(outDir, 'cci_dimens.xml'),
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n' + dimenLines.join('\n') + '\n</resources>\n');

  console.log('Android XML -> ' + outDir);
  return outDir;
}

// ── Web CSS ───────────────────────────────────────────────────────────────────

function webOutput(resolvedTokens) {
  const outDir = path.join(tokensDir, '..', 'output', 'web');
  fs.mkdirSync(outDir, { recursive: true });

  const colors   = resolvedTokens.color   || {};
  const spacing  = resolvedTokens.spacing || {};
  const radius   = resolvedTokens.radius   || {};

  const cssVars  = Object.keys(colors).map(k => '--color-' + k + ': ' + colors[k].value + ';').join('\n');
  const cssSpacing = Object.keys(spacing).map(k => '--spacing-' + k + ': ' + spacing[k].value + 'px;').join('\n');
  const cssRadius = Object.keys(radius).map(k => '--radius-' + k + ': ' + radius[k].value + 'px;').join('\n');

  fs.writeFileSync(path.join(outDir, 'tokens.css'),
    ':root {\n' + cssVars + '\n' + cssSpacing + '\n' + cssRadius + '\n}\n'
  );
  console.log('Web CSS -> ' + outDir);
  return outDir;
}

// ── Run ───────────────────────────────────────────────────────────────────────

const tokensDir = __dirname;
const rootDir = path.resolve(tokensDir, '..', '..');
const tokensJsonPath = path.join(tokensDir, 'tokens.json');
const tokens = JSON.parse(fs.readFileSync(tokensJsonPath, 'utf8'));

// Resolve all references (e.g. "{color.primary}" → "#F21E78")
const resolvedTokens = resolveAllTokens(tokens);

const platformFns = {
  flutter: () => flutterOutput(resolvedTokens),
  ios:     () => iosOutput(resolvedTokens),
  android: () => androidOutput(resolvedTokens),
  web:     () => webOutput(resolvedTokens),
};

const args = process.argv.slice(2);
const targets = args[0] === 'all' ? Object.keys(platformFns) : (args.length ? args : ['flutter']);

targets.forEach(t => {
  if (platformFns[t]) {
    try { platformFns[t](); } catch (e) { console.error('FAIL ' + t + ': ' + e.message); process.exit(1); }
  } else {
    console.error('Unknown: ' + t + '. Use: flutter|ios|android|web|all');
    process.exit(1);
  }
});
if (targets.length > 1) console.log('\nAll done.');
