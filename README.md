# create-wp-ability-kit

Scaffold WordPress Ability Kit plugins with a single command.

## Quick Start

```bash
npx create-wp-ability-kit security --adapters="wordfence,sucuri,ithemes"
```

This creates a complete `wp-security-kit` plugin with:
- Adapter pattern architecture
- Plugin detection for Wordfence, Sucuri, iThemes Security
- WordPress 6.9+ Abilities API integration
- REST API endpoints
- Read-only admin dashboard
- Claude Code skill file

## Usage

### Interactive Mode

```bash
npx create-wp-ability-kit
```

Prompts for:
- Kit name (e.g., "security", "seo", "forms")
- Adapters (comma-separated plugin names)
- Category
- Description
- Author info

### Command Line

```bash
npx create-wp-ability-kit <name> [options]
```

**Arguments:**
- `name` - Kit name (e.g., "security" creates "wp-security-kit")

**Options:**
- `--adapters=<list>` - Comma-separated adapter names
- `--category=<category>` - Plugin category
- `--description=<desc>` - Plugin description
- `--author=<name>` - Author name
- `--author-uri=<url>` - Author URL
- `--output=<dir>` - Output directory (default: current)

## Examples

### Security Kit
```bash
npx create-wp-ability-kit security \
  --adapters="wordfence,sucuri,ithemes-security,all-in-one-security" \
  --category="security"
```

### SEO Kit
```bash
npx create-wp-ability-kit seo \
  --adapters="yoast,rankmath,all-in-one-seo" \
  --category="seo"
```

### Forms Kit
```bash
npx create-wp-ability-kit forms \
  --adapters="gravity-forms,wpforms,ninja-forms,contact-form-7" \
  --category="forms"
```

### E-commerce Kit
```bash
npx create-wp-ability-kit ecommerce \
  --adapters="woocommerce,easy-digital-downloads,shopify" \
  --category="ecommerce"
```

## Generated Structure

```
wp-{name}-kit/
├── wp-{name}-kit.php              # Main plugin file
├── includes/
│   ├── class-detector.php         # Plugin detection
│   ├── class-adapter.php          # Base adapter interface
│   ├── class-manager.php          # Adapter orchestration
│   ├── class-abilities.php        # WordPress Abilities API
│   ├── class-rest-api.php         # REST endpoints
│   └── adapters/
│       └── class-adapter-*.php    # One per adapter
├── admin/
│   └── class-admin.php            # Read-only dashboard
├── skills/
│   └── wp-{name}-kit/
│       └── skill.md               # Claude Code skill
├── README.md
├── CLAUDE.md
└── .gitignore
```

## After Generation

1. **Implement adapters**: Edit files in `includes/adapters/` to add plugin-specific logic
2. **Configure detection**: Update `includes/class-detector.php` with correct detection constants/classes
3. **Add capabilities**: Define what each adapter can do
4. **Test**: Install on a WordPress site with target plugins

## What is an Ability Kit?

Ability Kits are WordPress plugins that:

1. **Wrap existing plugins** with a consistent interface
2. **Expose WordPress Abilities** (6.9+) for AI assistants
3. **Provide REST APIs** for automation
4. **Stay read-only** in wp-admin (abilities-first design)

This enables AI assistants to manage WordPress sites without knowing the specifics of each installed plugin.

## Existing Ability Kits

- [wp-geo-kit](https://github.com/thescubageek/wp-geo-kit) - AI Search Optimization
- [wp-perf-kit](https://github.com/thescubageek/wp-perf-kit) - Performance/Caching
- [wp-backup-kit](https://github.com/thescubageek/wp-backup-kit) - Backup Management

## Requirements

- Node.js 16+
- Generated plugins require WordPress 6.0+ and PHP 8.0+

## License

MIT
