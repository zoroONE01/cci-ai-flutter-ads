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

function fetchFigmaVariables() {
  return new Promise((resolve, reject) => {
    if (!FIGMA_TOKEN) {
      reject(new Error('FIGMA_ACCESS_TOKEN not set. Set env var or add to GitHub Secrets.'));
      return;
    }
    const url = `${FIGMA_BASE}/files/${FIGMA_FILE_KEY}/variables/local`;
    const options = {
      headers: {
        'X-Figma-Token': FIGMA_TOKEN,
        'Accept': 'application/json'
      }
    };
    const req = https.get(url, options, (res) => {
      if (res.statusCode === 403) {
        reject(new Error('Figma API 403 Forbidden — check FIGMA_ACCESS_TOKEN has files:read scope'));
        return;
      }
      if (res.statusCode === 404) {
        reject(new Error(`Figma file not found: ${FIGMA_FILE_KEY}`));
        return;
      }
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try { resolve(JSON.parse(data)); }
        catch (e) { reject(new Error(`Figma API parse error (status ${res.statusCode}): ${data.slice(0, 200)}`)); }
      });
    });
    req.setTimeout(15000, () => { req.destroy(); reject(new Error('Figma API request timeout (15s)')); });
    req.on('error', reject);
  });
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
    console.log('🔄 Fetching Figma Variables...');
    try {
      const figmaData = await fetchFigmaVariables();
      const freshTokens = figmaVariablesToTokens(figmaData);
      const currentTokens = JSON.parse(fs.readFileSync(TOKENS_JSON, 'utf8'));
      const changes = diffTokens(currentTokens, freshTokens);

      if (changes.added.length === 0 && changes.changed.length === 0 && changes.removed.length === 0) {
        console.log('✅ No changes detected — tokens.json is up to date');
        return;
      }

      const merged = mergeTokens(currentTokens, freshTokens);
      fs.writeFileSync(TOKENS_JSON, JSON.stringify(merged, null, 2) + '\n');

      console.log(`✅ tokens.json updated:`);
      console.log(`   + ${changes.added.length} added`);
      console.log(`   ~ ${changes.changed.length} changed`);
      console.log(`   - ${changes.removed.length} removed`);
      
      if (changes.changed.length) {
        changes.changed.slice(0, 5).forEach(c => 
          console.log(`     ${c.category}.${c.key}: ${c.from.value} → ${c.to.value}`)
        );
        if (changes.changed.length > 5) console.log(`     ... and ${changes.changed.length - 5} more`);
      }
    } catch (err) {
      console.error(`❌ Failed to pull from Figma: ${err.message}`);
      console.error('   Check FIGMA_ACCESS_TOKEN env var / GitHub Secret');
      process.exit(1);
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
