#!/usr/bin/env node
/**
 * Figma Variables → tokens.json sync
 * Reads Figma Variables via REST API and converts to W3C DTCG format.
 * 
 * Usage:
 *   node src/figma-variables-sync.js pull   # Figma → tokens.json
 *   node src/figma-variables-sync.js push   # tokens.json → Figma (verify mode)
 *   node src/figma-variables-sync.js diff   # show what changed
 */

const https = require('https');
const fs = require('fs');
const path = require('path');

const TOKENS_DIR = path.resolve(__dirname, '..');
const TOKENS_JSON = path.join(TOKENS_DIR, 'tokens.json');

// Config from env (CI sets these; locally use .env or defaults)
const FIGMA_TOKEN = process.env.FIGMA_ACCESS_TOKEN || '';
const FIGMA_FILE_KEY = process.env.FIGMA_FILE_KEY || '1O6qQncl8HXD1ZhmVNhQXI';
const FIGMA_BASE = 'https://api.figma.com/v1';

// ── Figma REST API ────────────────────────────────────────────────────────

function figmaApiRequest(path) {
  return new Promise((resolve, reject) => {
    if (!FIGMA_TOKEN) {
      reject(new Error('FIGMA_ACCESS_TOKEN not set. Set env var or add to GitHub Secrets.'));
      return;
    }
    const url = `${FIGMA_BASE}${path}`;
    const options = {
      headers: {
        'X-Figma-Token': FIGMA_TOKEN,
        'Accept': 'application/json'
      }
    };
    const req = https.get(url, options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        if (res.statusCode === 403) {
          reject(new Error('Figma API 403 Forbidden — check FIGMA_ACCESS_TOKEN has files:read scope'));
          return;
        }
        if (res.statusCode === 404) {
          reject(new Error(`Figma API 404: ${path}`));
          return;
        }
        if (res.statusCode !== 200) {
          reject(new Error(`Figma API ${res.statusCode}: ${data.slice(0, 200)}`));
          return;
        }
        try { resolve(JSON.parse(data)); }
        catch (e) { reject(new Error(`Figma API parse error (status ${res.statusCode}): ${data.slice(0, 200)}`)); }
      });
    });
    req.setTimeout(15000, () => { req.destroy(); reject(new Error('Figma API request timeout (15s)')); });
    req.on('error', reject);
  });
}

function fetchFigmaVariables() {
  return figmaApiRequest(`/files/${FIGMA_FILE_KEY}/variables/local`);
}

// ── Figma Styles API (fallback when Variables unavailable) ────────────────
// Extracts paint/text/effect styles as pseudo-tokens.
// Figma file key: 1O6qQncl8HXD1ZhmVNhQXI

function fetchFigmaStyles() {
  return figmaApiRequest(`/files/${FIGMA_FILE_KEY}/styles`);
}

function figmaStylesToTokens(stylesData) {
  const tokens = {
    color: {},
    spacing: {},
    radius: {},
    shadow: {}
  };

  const styles = stylesData.meta?.styles || [];
  for (const style of styles) {
    const name = style.name;          // e.g. "colors/primary" or "text/body"
    const styleType = style.style_type; // "FILL" | "TEXT" | "EFFECT"

    // Only process FILL and EFFECT styles as tokens
    if (styleType !== 'FILL' && styleType !== 'EFFECT') continue;

    // Parse category from name (slash-separated)
    const parts = name.split('/');
    if (parts.length < 2) continue;

    const rawCategory = parts[0].toLowerCase(); // "colors", "text", etc.
    const key = parts.slice(1).join('_');        // "primary", "button_bg"

    const categoryMap = {
      'colors': 'color',
      'color': 'color',
      'text': 'color',     // text colors → color tokens
      'background': 'color',
      'border': 'color',
      'shadow': 'shadow',
      'effect': 'shadow',
    };
    const category = categoryMap[rawCategory] || rawCategory;
    if (!['color', 'shadow'].includes(category)) continue;

    // Styles are referenced by style_id; actual values need /files/{key}/nodes endpoint
    // For now, store a placeholder — real values require a second API call per style
    // Strategy: store the style_id so we can look up values later
    if (category === 'color') {
      tokens.color[key] = {
        value: `{style:${style.style_id}}`, // resolved by Figma API /files/{key}/nodes
        type: 'color',
        _figma_style_id: style.style_id,
        _figma_style_type: styleType,
      };
    }
    if (category === 'shadow') {
      tokens.shadow[key] = {
        value: `{style:${style.style_id}}`,
        type: 'shadow',
        _figma_style_id: style.style_id,
        _figma_style_type: styleType,
      };
    }
  }

  return tokens;
}

// Resolve actual color values from Figma style IDs via /files/{key}/nodes
function resolveStyleValues(tokens, fileKey, fileData) {
  // Walk Figma file nodes to find style definitions
  // The Figma file data already contains the resolved styles when fetched via /files/{key}
  // We traverse nodes to extract fill/effect values referenced by style IDs

  const styleIdToHex = {};

  function traverseNodes(nodes) {
    if (!Array.isArray(nodes)) return;
    for (const node of nodes) {
      // Check if node has fills with style_id
      if (node.fills && Array.isArray(node.fills)) {
        for (const fill of node.fills) {
          if (fill.style_id) {
            styleIdToHex[fill.style_id] = fill;
          }
        }
      }
      // Check strokes
      if (node.strokes && Array.isArray(node.strokes)) {
        for (const stroke of node.strokes) {
          if (stroke.style_id) {
            styleIdToHex[stroke.style_id] = stroke;
          }
        }
      }
      // Check effects (shadows)
      if (node.effects && Array.isArray(node.effects)) {
        for (const effect of node.effects) {
          if (effect.style_id) {
            styleIdToHex[effect.style_id] = effect;
          }
        }
      }
      // Recurse
      if (node.children) traverseNodes(node.children);
    }
  }

  if (fileData && fileData.document) {
    traverseNodes([fileData.document]);
  }

  // Now resolve each token with a style reference
  for (const category of ['color', 'shadow']) {
    for (const [key, token] of Object.entries(tokens[category] || {})) {
      if (token.value && typeof token.value === 'string' && token.value.startsWith('{style:')) {
        const styleId = token.value.slice(7, -1); // extract ID from {style:XXX}
        const resolved = styleIdToHex[styleId];
        if (resolved) {
          if (resolved.type === 'SOLID' && resolved.color) {
            const c = resolved.color;
            const toHex = v => Math.round(v * 255).toString(16).padStart(2, '0').toUpperCase();
            token.value = '#' + toHex(c.r) + toHex(c.g) + toHex(c.b);
            if (resolved.opacity !== undefined && resolved.opacity !== 1) {
              const alpha = Math.round(resolved.opacity * 255).toString(16).padStart(2, '0').toUpperCase();
              token.value += alpha;
            }
          } else if (resolved.type === 'DROP_SHADOW' || resolved.type === 'INNER_SHADOW') {
            // Reconstruct shadow string from effect values
            const { x = 0, y = 0, blur = 0, spread = 0 } = resolved;
            const c = resolved.color || { r: 0, g: 0, b: 0 };
            const toHex = v => Math.round(v * 255).toString(16).padStart(2, '0').toUpperCase();
            const color = '#' + toHex(c.r) + toHex(c.g) + toHex(c.b);
            token.value = `${x}px ${y}px ${blur}px ${spread}px ${color}`;
          }
        }
        // Clean up internal fields
        delete token._figma_style_id;
        delete token._figma_style_type;
      }
    }
  }

  return tokens;
}

// ── Convert Figma Variables → W3C DTCG tokens.json ──────────────────────

function rgbToHex(r, g, b) {
  const toHex = v => Math.round(v * 255).toString(16).padStart(2, '0').toUpperCase();
  return '#' + toHex(r) + toHex(g) + toHex(b);
}

function figmaVariablesToTokens(figmaData) {
  const tokens = {
    color: {},
    spacing: {},
    radius: {},
    shadow: {}
  };

  const collections = figmaData.variableCollections || [];
  const variables = figmaData.variables || [];

  for (const collection of collections) {
    const modes = collection.modes || [];
    // Default to first mode (usually Light or Default)
    const primaryMode = modes[0];
    const modeId = primaryMode?.modeId;

    // Find variables belonging to this collection
    const collectionVars = variables.filter(v => v.variableCollectionId === collection.id);

    for (const variable of collectionVars) {
      const name = variable.name; // e.g. "colors/primary" or "spacing/sm"
      const resolvedType = variable.resolvedType; // COLOR, FLOAT, STRING, BOOLEAN
      const valuesByMode = variable.valuesByMode || {};
      
      // Get value from primary mode
      const rawValue = modeId ? valuesByMode[modeId] : Object.values(valuesByMode)[0];
      if (rawValue === undefined || rawValue === null) continue;

      // Parse name into category/key
      const parts = name.split('/');
      const rawCategory = parts[0]; // "colors", "spacing", "radii", etc.
      const key = parts.slice(1).join('_'); // "primary", "button_width_lg"

      // Normalize category
      const categoryMap = {
        'colors': 'color',
        'color': 'color',
        'spacing': 'spacing',
        'space': 'spacing',
        'radii': 'radius',
        'radius': 'radius',
        'radii': 'radius',
        'shadow': 'shadow',
        'shadows': 'shadow',
        'fontSize': 'fontSize',
      };
      const category = categoryMap[rawCategory] || rawCategory;

      if (category === 'color' && resolvedType === 'COLOR') {
        let hex;
        if (typeof rawValue === 'string') {
          hex = rawValue.startsWith('#') ? rawValue.toUpperCase() : '#' + rawValue.toUpperCase();
        } else if (rawValue && typeof rawValue === 'object' && 'r' in rawValue) {
          hex = rgbToHex(rawValue.r, rawValue.g, rawValue.b);
        }
        if (hex) tokens.color[key] = { value: hex, type: 'color' };
      }

      if ((category === 'spacing' || category === 'space') && resolvedType === 'FLOAT') {
        const val = typeof rawValue === 'number' ? rawValue : parseFloat(rawValue);
        if (!isNaN(val)) tokens.spacing[key] = { value: String(val), type: 'dimension' };
      }

      if ((category === 'radius' || category === 'radii') && resolvedType === 'FLOAT') {
        const val = typeof rawValue === 'number' ? rawValue : parseFloat(rawValue);
        if (!isNaN(val)) tokens.radius[key] = { value: String(val), type: 'dimension' };
      }

      if ((category === 'shadow' || category === 'shadows') && resolvedType === 'STRING') {
        tokens.shadow[key] = { value: String(rawValue), type: 'shadow' };
      }
    }
  }

  return tokens;
}

// ── Diff detection ────────────────────────────────────────────────────────

function diffTokens(current, fresh) {
  const changes = { added: [], removed: [], changed: [] };

  for (const category of ['color', 'spacing', 'radius', 'shadow', 'fontSize']) {
    const curr = current[category] || {};
    const freshCat = fresh[category] || {};

    for (const key of Object.keys(freshCat)) {
      if (!curr[key]) {
        changes.added.push({ category, key, value: freshCat[key] });
      } else if (JSON.stringify(curr[key]) !== JSON.stringify(freshCat[key])) {
        changes.changed.push({ category, key, from: curr[key], to: freshCat[key] });
      }
    }
    for (const key of Object.keys(curr)) {
      if (!freshCat[key]) {
        changes.removed.push({ category, key, value: curr[key] });
      }
    }
  }

  return changes;
}

// ── Merge tokens ──────────────────────────────────────────────────────────

function mergeTokens(current, fresh) {
  const merged = JSON.parse(JSON.stringify(current || {}));
  
  for (const cat of ['color', 'spacing', 'radius', 'shadow', 'fontSize']) {
    if (!merged[cat]) merged[cat] = {};
    if (fresh[cat]) {
      for (const [key, val] of Object.entries(fresh[cat])) {
        // Always update value, preserve existing metadata (description, $extensions, etc.)
        merged[cat][key] = { ...merged[cat][key], ...val };
      }
    }
  }
  
  return merged;
}

// ── Main ──────────────────────────────────────────────────────────────────

async function main() {
  const command = process.argv[2] || 'pull';

  if (command === 'diff') {
    console.log('🔍 Checking for Figma Variable changes...');
    try {
      const figmaData = await fetchFigmaVariables();
      const freshTokens = figmaVariablesToTokens(figmaData);
      const currentTokens = JSON.parse(fs.readFileSync(TOKENS_JSON, 'utf8'));
      const changes = diffTokens(currentTokens, freshTokens);

      console.log(`\nChanges detected:`);
      console.log(`  + ${changes.added.length} added`);
      console.log(`  ~ ${changes.changed.length} changed`);
      console.log(`  - ${changes.removed.length} removed`);

      if (changes.changed.length) {
        console.log('\nChanged tokens:');
        changes.changed.slice(0, 10).forEach(c => 
          console.log(`  ${c.category}.${c.key}: ${c.from.value} → ${c.to.value}`)
        );
        if (changes.changed.length > 10) console.log(`  ... and ${changes.changed.length - 10} more`);
      }
      if (changes.added.length) {
        console.log('\nAdded tokens:');
        changes.added.slice(0, 5).forEach(c => 
          console.log(`  + ${c.category}.${c.key}: ${c.value.value}`)
        );
        if (changes.added.length > 5) console.log(`  ... and ${changes.added.length - 5} more`);
      }
    } catch (err) {
      console.log(`⚠️  Could not fetch Figma Variables: ${err.message}`);
      console.log('   (This is normal if FIGMA_ACCESS_TOKEN is not set locally)');
    }
    return;
  }

  if (command === 'pull') {
    console.log('🔄 Fetching Figma tokens...');
    let freshTokens = {};
    let source = '';

    // Step 1: Try Variables API first (preferred)
    try {
      const figmaData = await fetchFigmaVariables();
      freshTokens = figmaVariablesToTokens(figmaData);
      const tokenCount = Object.values(freshTokens).reduce((s, c) => s + Object.keys(c).length, 0);
      source = `Variables API (${tokenCount} tokens)`;
    } catch (varErr) {
      console.log(`⚠️  Variables API unavailable: ${varErr.message}`);
      console.log('🔄 Falling back to Styles API...');

      // Step 2: Fetch styles list
      let stylesData;
      try {
        stylesData = await fetchFigmaStyles();
      } catch (styleErr) {
        console.error(`❌ Styles API also failed: ${styleErr.message}`);
        console.error('   Neither Variables nor Styles API accessible. Check FIGMA_ACCESS_TOKEN.');
        process.exit(1);
      }

      const styleCount = (stylesData.meta?.styles || []).length;
      console.log(`📋 Found ${styleCount} styles via Styles API`);

      // Step 3: Fetch full file to resolve style values
      let fileData;
      try {
        fileData = await figmaApiRequest(`/files/${FIGMA_FILE_KEY}?depth=1`);
      } catch (fileErr) {
        console.warn(`⚠️  Could not fetch full file for style resolution: ${fileErr.message}`);
        console.warn('   Tokens will use style_id placeholders (values resolved on next Variables API sync)');
      }

      freshTokens = figmaStylesToTokens(stylesData);

      if (fileData) {
        freshTokens = resolveStyleValues(freshTokens, FIGMA_FILE_KEY, fileData);
      }

      const resolvedCount = Object.values(freshTokens).reduce((s, c) => s + Object.keys(c).length, 0);
      source = `Styles API (${resolvedCount} resolved)`;
    }

    const currentTokens = JSON.parse(fs.readFileSync(TOKENS_JSON, 'utf8'));
    const changes = diffTokens(currentTokens, freshTokens);

    if (changes.added.length === 0 && changes.changed.length === 0 && changes.removed.length === 0) {
      console.log(`✅ No changes — tokens.json up to date (source: ${source})`);
      return;
    }

    const merged = mergeTokens(currentTokens, freshTokens);
    fs.writeFileSync(TOKENS_JSON, JSON.stringify(merged, null, 2) + '\n');

    console.log(`✅ tokens.json updated (source: ${source}):`);
    console.log(`   + ${changes.added.length} added`);
    console.log(`   ~ ${changes.changed.length} changed`);
    console.log(`   - ${changes.removed.length} removed`);

    if (changes.changed.length) {
      changes.changed.slice(0, 5).forEach(c =>
        console.log(`     ${c.category}.${c.key}: ${c.from.value} → ${c.to.value}`)
      );
      if (changes.changed.length > 5) console.log(`     ... and ${changes.changed.length - 5} more`);
    }
    return;
  }

  if (command === 'push') {
    console.log('⚠️  Push mode: verifies tokens.json structure');
    const tokens = JSON.parse(fs.readFileSync(TOKENS_JSON, 'utf8'));
    const categories = Object.keys(tokens);
    console.log(`✅ tokens.json valid — ${categories.length} categories: ${categories.join(', ')}`);
    return;
  }

  console.log(`Unknown command: ${command}`);
  console.log('Usage: node src/figma-variables-sync.js [pull|diff|push]');
  process.exit(1);
}

main().catch(err => { console.error('❌ Error:', err.message); process.exit(1); });
