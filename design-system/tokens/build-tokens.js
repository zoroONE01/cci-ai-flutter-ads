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

// ── Deep merge tokens ─────────────────────────────────────────────────────
// Figma tokens are objects: { value: "16", type: "dimension" }
// Component tokens are plain values: "16"
// Deep merge preserves Figma structure while injecting component values

function deepMergeTokens(figmaTokens, componentTokens) {
  const merged = JSON.parse(JSON.stringify(figmaTokens || {}));
  
  for (const [category, compValues] of Object.entries(componentTokens)) {
    if (!merged[category]) merged[category] = {};
    for (const [key, rawValue] of Object.entries(compValues)) {
      // If Figma has this key with full structure {value, type}, update value only
      if (merged[category][key] && typeof merged[category][key] === 'object' && 'value' in merged[category][key]) {
        merged[category][key] = { ...merged[category][key], value: rawValue };
      } else {
        // Component token — wrap in standard token structure
        merged[category][key] = { value: String(rawValue), type: getType(category) };
      }
    }
  }
  return merged;
}

function getType(category) {
  const map = { color: 'color', spacing: 'dimension', radius: 'dimension', shadow: 'shadow', fontSize: 'dimension' };
  return map[category] || 'other';
}

// ── Component-specific tokens (not managed in Figma) ─────────────────────

const componentTokens = {
  spacing: {
    // Avatar
    avatarXs: '24',
    avatarSm: '32',
    avatarMd: '48',
    avatarLg: '64',
    // Buttons
    buttonWidthMd: '116',
    buttonWidthLg: '128',
    buttonHeightMd: '44',
    buttonHeightSm: '36',
    // TangKem (gift combo)
    tangKemWidth335: '335',
    tangKemWidth355: '355',
    tangKemHeight: '105',
    tangKemImageSize: '94',
    // Combo checkbox
    comboWidth: '375',
    comboHeight: '52',
    comboCheckboxSize: '20',
    // CTA
    xemThemPaddingH: '18',
    // SeparatedLine
    separatedLineWidthCart: '318',
    separatedLineWidthCheckOut: '355',
    separatedLineThickness: '1',
    // Logo
    logoCcWidth: '128',
    logoCcHeight: '44.93',
    // Dash
    dashHeight: '4',
  }
};

// ── Load tokens ──────────────────────────────────────────────────────────

const tokensDir = __dirname;
const rootDir = path.resolve(tokensDir, '..', '..');
const tokensJsonPath = path.join(tokensDir, 'tokens.json');
const tokens = JSON.parse(fs.readFileSync(tokensJsonPath, 'utf8'));

// Deep merge: Figma tokens (tokens.json) + component tokens
const mergedTokens = deepMergeTokens(tokens, componentTokens);

// ── Helpers ───────────────────────────────────────────────────────────────

function hexToRgb(hex) {
  const h = hex.replace('#', '');
  return {
    r: parseInt(h.slice(0, 2), 16),
    g: parseInt(h.slice(2, 4), 16),
    b: parseInt(h.slice(4, 6), 16),
    a: h.length === 8 ? parseInt(h.slice(6, 8), 16) : 255,
  };
}

// ── Flutter ──────────────────────────────────────────────────────────────

// Dart identifiers can't start with digits — normalize 2xl→xxl, 3xl→xxxl
function dartSafeName(name) {
  return name.replace(/^2xl$/, 'xxl').replace(/^3xl$/, 'xxxl');
}

function flutterOutput() {
  const outDir = path.join(rootDir, 'src', 'packages', 'core_design_system', 'lib', 'gen');
  fs.mkdirSync(outDir, { recursive: true });

  const colors = mergedTokens.color || {};
  const spacing = mergedTokens.spacing || {};
  const radius = mergedTokens.radius || {};
  const shadows = mergedTokens.shadow || {};

  // app_colors.dart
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
    const s = shadows[k].value;  // e.g. "0 2px 8px rgba(0,0,0,0.12)"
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
    const hex = '#' + r.toString(16).padStart(2,'0') + g.toString(16).padStart(2,'0') + b.toString(16).padStart(2,'0');
    const alphaHex = Math.round(parseFloat(a) * 255).toString(16).padStart(2,'0');
    return '  static const BoxShadow ' + k + " = BoxShadow(\n    color: Color(0x" + (hex + alphaHex).toUpperCase() + "),\n    offset: Offset(" + ox + ", " + oy + "),\n    blurRadius: " + blur + ",\n  );";
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_shadows.dart'),
    "import 'package:flutter/material.dart';\n\nclass AppShadows {\n  AppShadows._();\n\n" + shadowLines + "\n}\n");

  // app_typography.dart (basic — from fontSize tokens)
  const fontSizes = mergedTokens.fontSize || {};
  const typoLines = Object.keys(fontSizes).map(k => {
    const safe = dartSafeName(k);
    const size = parseFloat(fontSizes[k].value);
    const lineHeight = Math.ceil(size * 1.5); // 1.5x line-height ratio
    return `  static const TextStyle ${safe} = TextStyle(\n    fontSize: ${fontSizes[k].value},\n    fontWeight: FontWeight.w400,\n    height: ${(lineHeight / size).toFixed(2)},\n  );`;
  }).join('\n');
  fs.writeFileSync(path.join(outDir, 'app_typography.dart'),
    "import 'package:flutter/material.dart';\n\nclass AppTypography {\n  AppTypography._();\n\n" + typoLines + "\n}\n");

  // assets.gen.dart
  fs.writeFileSync(path.join(outDir, 'assets.gen.dart'),
    "/// Generated — do not edit.\n/// Source: design-system/tokens/tokens.json\n\nclass AppAssets {\n  AppAssets._();\n\n  static const String fontFamily = 'Inter';\n}\n");

  console.log('Flutter -> ' + outDir);
  return outDir;
}

// ── iOS Swift ────────────────────────────────────────────────────────────

function iosOutput() {
  const outDir = path.join(tokensDir, '..', 'output', 'ios');
  fs.mkdirSync(outDir, { recursive: true });

  const colors = mergedTokens.color || {};
  const spacing = mergedTokens.spacing || {};
  const radius = mergedTokens.radius || {};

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

// ── Android XML ───────────────────────────────────────────────────────────

function androidOutput() {
  const outDir = path.join(tokensDir, '..', 'output', 'android');
  fs.mkdirSync(outDir, { recursive: true });

  const colors = mergedTokens.color || {};
  const spacing = mergedTokens.spacing || {};
  const radius = mergedTokens.radius || {};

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

// ── Web CSS ───────────────────────────────────────────────────────────────

function webOutput() {
  const outDir = path.join(tokensDir, '..', 'output', 'web');
  fs.mkdirSync(outDir, { recursive: true });

  const colors = mergedTokens.color || {};
  const spacing = mergedTokens.spacing || {};
  const radius = mergedTokens.radius || {};

  const cssVars = Object.keys(colors).map(k => '--color-' + k + ': ' + colors[k].value + ';').join('\n');
  const cssSpacing = Object.keys(spacing).map(k => '--spacing-' + k + ': ' + spacing[k].value + 'px;').join('\n');
  const cssRadius = Object.keys(radius).map(k => '--radius-' + k + ': ' + radius[k].value + 'px;').join('\n');

  fs.writeFileSync(path.join(outDir, 'tokens.css'),
    ':root {\n' + cssVars + '\n' + cssSpacing + '\n' + cssRadius + '\n}\n'
  );
  console.log('Web CSS -> ' + outDir);
  return outDir;
}

// ── Run ────────────────────────────────────────────────────────────────────

const platformFns = { flutter: flutterOutput, ios: iosOutput, android: androidOutput, web: webOutput };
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
