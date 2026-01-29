const fs = require('fs');
const path = require('path');

/**
 * Create a WordPress Ability Kit
 */
async function createAbilityKit(config) {
  const {
    name,
    adapters,
    category,
    description,
    author,
    authorUri,
    outputDir
  } = config;

  // Derive names
  const slug = `wp-${name}-kit`;
  const namespace = `WP${toPascalCase(name)}Kit`;
  const prefix = `wp_${name}_kit`;
  const constant = `WP_${name.toUpperCase()}_KIT`;
  const textDomain = slug;

  const replacements = {
    '{{SLUG}}': slug,
    '{{NAMESPACE}}': namespace,
    '{{PREFIX}}': prefix,
    '{{CONSTANT}}': constant,
    '{{TEXT_DOMAIN}}': textDomain,
    '{{NAME}}': name,
    '{{NAME_TITLE}}': toTitleCase(name),
    '{{CATEGORY}}': category,
    '{{DESCRIPTION}}': description,
    '{{AUTHOR}}': author,
    '{{AUTHOR_URI}}': authorUri,
    '{{YEAR}}': new Date().getFullYear().toString(),
  };

  const pluginDir = path.join(outputDir, slug);
  const templatesDir = path.join(__dirname, '..', 'templates');

  // Create directory structure
  const dirs = [
    pluginDir,
    path.join(pluginDir, 'includes'),
    path.join(pluginDir, 'includes', 'adapters'),
    path.join(pluginDir, 'admin'),
    path.join(pluginDir, 'skills', slug),
  ];

  for (const dir of dirs) {
    fs.mkdirSync(dir, { recursive: true });
  }

  const createdFiles = [];

  // Process static templates
  const staticTemplates = [
    ['main-plugin.php.tpl', `${slug}.php`],
    ['class-detector.php.tpl', 'includes/class-detector.php'],
    ['class-adapter.php.tpl', 'includes/class-adapter.php'],
    ['class-manager.php.tpl', 'includes/class-manager.php'],
    ['class-abilities.php.tpl', 'includes/class-abilities.php'],
    ['class-rest-api.php.tpl', 'includes/class-rest-api.php'],
    ['class-admin.php.tpl', 'admin/class-admin.php'],
    ['skill.md.tpl', `skills/${slug}/skill.md`],
    ['README.md.tpl', 'README.md'],
    ['CLAUDE.md.tpl', 'CLAUDE.md'],
    ['gitignore.tpl', '.gitignore'],
  ];

  for (const [template, output] of staticTemplates) {
    const templatePath = path.join(templatesDir, template);
    const outputPath = path.join(pluginDir, output);

    let content = fs.readFileSync(templatePath, 'utf8');
    content = applyReplacements(content, replacements);

    fs.writeFileSync(outputPath, content);
    createdFiles.push(output);
  }

  // Generate adapter files
  const adapterTemplate = fs.readFileSync(
    path.join(templatesDir, 'class-adapter-plugin.php.tpl'),
    'utf8'
  );

  for (const adapter of adapters) {
    const adapterSlug = adapter.toLowerCase().replace(/[^a-z0-9]/g, '-');
    const adapterClass = toPascalCase(adapter) + 'Adapter';
    const adapterName = toTitleCase(adapter);

    const adapterReplacements = {
      ...replacements,
      '{{ADAPTER_SLUG}}': adapterSlug,
      '{{ADAPTER_CLASS}}': adapterClass,
      '{{ADAPTER_NAME}}': adapterName,
      '{{ADAPTER_CONST}}': adapter.toUpperCase().replace(/[^A-Z0-9]/g, '_'),
    };

    let content = applyReplacements(adapterTemplate, adapterReplacements);
    const filename = `class-adapter-${adapterSlug}.php`;
    const outputPath = path.join(pluginDir, 'includes', 'adapters', filename);

    fs.writeFileSync(outputPath, content);
    createdFiles.push(`includes/adapters/${filename}`);
  }

  // Update detector with adapter info
  if (adapters.length > 0) {
    const detectorPath = path.join(pluginDir, 'includes', 'class-detector.php');
    let detectorContent = fs.readFileSync(detectorPath, 'utf8');

    const adapterConfigs = adapters.map(adapter => {
      const adapterSlug = adapter.toLowerCase().replace(/[^a-z0-9]/g, '-');
      const adapterClass = toPascalCase(adapter) + 'Adapter';
      const adapterName = toTitleCase(adapter);
      const adapterConst = adapter.toUpperCase().replace(/[^A-Z0-9]/g, '_');

      return `        '${adapterSlug}' => [
            'name' => '${adapterName}',
            'detect' => '${adapterConst}_VERSION',
            'detect_type' => 'constant',
            'plugin_file' => '${adapterSlug}/${adapterSlug}.php',
            'adapter' => Adapters\\${adapterClass}::class,
        ],`;
    }).join('\n');

    detectorContent = detectorContent.replace(
      '{{ADAPTER_CONFIGS}}',
      adapterConfigs
    );

    fs.writeFileSync(detectorPath, detectorContent);
  }

  // Update main plugin file with adapter requires
  if (adapters.length > 0) {
    const mainPath = path.join(pluginDir, `${slug}.php`);
    let mainContent = fs.readFileSync(mainPath, 'utf8');

    const adapterRequires = adapters.map(adapter => {
      const adapterSlug = adapter.toLowerCase().replace(/[^a-z0-9]/g, '-');
      return `        require_once ${constant}_PLUGIN_DIR . 'includes/adapters/class-adapter-${adapterSlug}.php';`;
    }).join('\n');

    mainContent = mainContent.replace('{{ADAPTER_REQUIRES}}', adapterRequires);

    fs.writeFileSync(mainPath, mainContent);
  }

  return {
    pluginDir,
    files: createdFiles,
    config: {
      slug,
      namespace,
      prefix,
      adapters
    }
  };
}

function applyReplacements(content, replacements) {
  for (const [key, value] of Object.entries(replacements)) {
    content = content.replace(new RegExp(escapeRegex(key), 'g'), value);
  }
  return content;
}

function escapeRegex(string) {
  return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function toPascalCase(str) {
  return str
    .split(/[-_\s]+/)
    .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())
    .join('');
}

function toTitleCase(str) {
  return str
    .split(/[-_\s]+/)
    .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())
    .join(' ');
}

module.exports = { createAbilityKit };
