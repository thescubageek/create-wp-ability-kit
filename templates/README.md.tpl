# {{NAME_TITLE}} Kit - {{NAME_TITLE}} Abilities for WordPress

{{DESCRIPTION}}

## Overview

{{NAME_TITLE}} Kit wraps existing {{NAME}} plugins with a consistent abilities interface, enabling AI assistants and automation tools to manage {{NAME}} without knowing the specifics of each plugin.

**Abilities-First Design**: The wp-admin interface is read-only (status dashboard only). All configuration is performed via the WordPress Abilities API or REST API.

## Installation

### Via Composer
```bash
composer require thescubageek/{{SLUG}}
```

### Manual Installation
1. Download the latest release
2. Upload to `/wp-content/plugins/{{SLUG}}`
3. Activate in WordPress admin

## Quick Start

### Check Status
```bash
curl -X GET "https://yoursite.com/wp-json/{{SLUG}}/v1/status" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Get Settings
```bash
curl -X GET "https://yoursite.com/wp-json/{{SLUG}}/v1/settings" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Update Settings
```bash
curl -X POST "https://yoursite.com/wp-json/{{SLUG}}/v1/settings/{plugin}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"setting": "value"}'
```

## REST API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/{{SLUG}}/v1/status` | Get full status |
| GET | `/{{SLUG}}/v1/detect` | Detect installed plugins |
| GET | `/{{SLUG}}/v1/settings` | Get all settings |
| GET | `/{{SLUG}}/v1/settings/{plugin}` | Get plugin settings |
| POST | `/{{SLUG}}/v1/settings/{plugin}` | Update plugin settings |

## WordPress Abilities (6.9+)

If running WordPress 6.9+, the following abilities are registered:

- `{{SLUG}}/status` - Get status
- `{{SLUG}}/get-settings` - Get settings
- `{{SLUG}}/configure` - Update settings
- `{{SLUG}}/detect` - Detect plugins

## Architecture

```
{{SLUG}}/
├── {{SLUG}}.php                   # Main plugin
├── includes/
│   ├── class-detector.php         # Plugin detection
│   ├── class-adapter.php          # Base adapter
│   ├── class-manager.php          # Adapter orchestration
│   ├── class-abilities.php        # WP Abilities API
│   ├── class-rest-api.php         # REST endpoints
│   └── adapters/                  # Plugin-specific adapters
└── admin/
    └── class-admin.php            # Read-only dashboard
```

## Requirements

- WordPress 6.0+
- PHP 8.0+
- At least one supported plugin installed

## License

GPL v2 or later

## Contributing

Contributions welcome! Please read CONTRIBUTING.md before submitting PRs.
