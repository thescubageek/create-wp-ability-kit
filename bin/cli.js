#!/usr/bin/env node

const { createAbilityKit } = require('../lib/generator');
const readline = require('readline');

const args = process.argv.slice(2);

// Help text
if (args.includes('--help') || args.includes('-h')) {
  console.log(`
create-wp-ability-kit - Scaffold WordPress Ability Kit plugins

Usage:
  npx create-wp-ability-kit [name] [options]

Arguments:
  name                    Kit name (e.g., "security" creates "wp-security-kit")

Options:
  --adapters=<list>       Comma-separated adapter names (e.g., "wordfence,sucuri")
  --category=<category>   Plugin category (e.g., "security", "seo", "backup")
  --description=<desc>    Plugin description
  --author=<name>         Author name
  --author-uri=<url>      Author URL
  --output=<dir>          Output directory (default: current directory)
  --help, -h              Show this help message

Examples:
  npx create-wp-ability-kit security --adapters="wordfence,sucuri,ithemes"
  npx create-wp-ability-kit seo --adapters="yoast,rankmath,aioseo" --category="seo"
  npx create-wp-ability-kit                    # Interactive mode
`);
  process.exit(0);
}

// Parse arguments
function parseArgs(args) {
  const options = {};
  let name = null;

  for (const arg of args) {
    if (arg.startsWith('--')) {
      const [key, value] = arg.slice(2).split('=');
      options[key] = value || true;
    } else if (!name) {
      name = arg;
    }
  }

  return { name, options };
}

// Interactive prompts
async function prompt(question, defaultValue = '') {
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
  });

  return new Promise((resolve) => {
    const defaultText = defaultValue ? ` (${defaultValue})` : '';
    rl.question(`${question}${defaultText}: `, (answer) => {
      rl.close();
      resolve(answer || defaultValue);
    });
  });
}

async function interactiveMode() {
  console.log('\n🔧 Create WP Ability Kit\n');

  const name = await prompt('Kit name (e.g., "security", "seo", "forms")');
  if (!name) {
    console.error('Kit name is required');
    process.exit(1);
  }

  const adapters = await prompt('Adapters (comma-separated, e.g., "plugin1,plugin2,plugin3")');
  const category = await prompt('Category', name);
  const description = await prompt('Description', `Unified abilities interface for WordPress ${name} plugins`);
  const author = await prompt('Author', 'Your Name');
  const authorUri = await prompt('Author URI', 'https://yoursite.com');

  return {
    name,
    options: {
      adapters,
      category,
      description,
      author,
      'author-uri': authorUri
    }
  };
}

async function main() {
  let { name, options } = parseArgs(args);

  // Interactive mode if no name provided
  if (!name) {
    const interactive = await interactiveMode();
    name = interactive.name;
    options = interactive.options;
  }

  // Parse adapters
  const adapters = options.adapters
    ? options.adapters.split(',').map(a => a.trim()).filter(Boolean)
    : [];

  if (adapters.length === 0) {
    console.warn('⚠️  No adapters specified. You can add them later in class-detector.php');
  }

  const config = {
    name: name.toLowerCase().replace(/^wp-/, '').replace(/-kit$/, ''),
    adapters,
    category: options.category || name,
    description: options.description || `Unified abilities interface for WordPress ${name} plugins`,
    author: options.author || 'Your Name',
    authorUri: options['author-uri'] || 'https://yoursite.com',
    outputDir: options.output || process.cwd()
  };

  console.log(`\n📦 Creating wp-${config.name}-kit...\n`);

  try {
    const result = await createAbilityKit(config);
    console.log(`\n✅ Created ${result.pluginDir}`);
    console.log(`\n📁 Files created:`);
    result.files.forEach(f => console.log(`   ${f}`));
    console.log(`\nNext steps:`);
    console.log(`   cd ${result.pluginDir}`);
    console.log(`   # Edit includes/adapters/*.php to implement plugin-specific logic`);
    console.log(`   # Edit includes/class-detector.php to configure detection`);
    console.log(`   git init && git add . && git commit -m "Initial commit"`);
    console.log('');
  } catch (error) {
    console.error(`\n❌ Error: ${error.message}`);
    process.exit(1);
  }
}

main();
