# {{NAME_TITLE}} Kit - Claude Code Instructions

## Overview

{{NAME_TITLE}} Kit provides a unified abilities interface for WordPress {{NAME}} plugins. It wraps existing plugins with adapters, exposing consistent abilities regardless of which plugin is installed.

## Architecture

```
{{SLUG}}/
├── {{SLUG}}.php                   # Main plugin
├── includes/
│   ├── class-detector.php         # Detects installed plugins
│   ├── class-adapter.php          # Base adapter interface
│   ├── class-manager.php          # Manages all adapters
│   ├── class-abilities.php        # WordPress Abilities API
│   ├── class-rest-api.php         # REST endpoints
│   └── adapters/                  # Plugin-specific adapters
└── admin/
    └── class-admin.php            # Read-only status dashboard
```

## Key Concepts

### Adapter Pattern
Each plugin gets an adapter implementing `AdapterInterface`:
- `get_status()` - Current state
- `get_settings()` - Current configuration
- `update_settings()` - Change configuration
- `get_capabilities()` - What this adapter can do

### Manager
Orchestrates all adapters:
- `get_status()` - Status from all plugins
- `get_all_settings()` - Settings from all plugins
- `update_settings()` - Update specific plugin

## Adding New Adapters

1. Create `includes/adapters/class-adapter-{slug}.php`
2. Extend `BaseAdapter`, implement required methods
3. Add detection config to `Detector::$known_plugins`
4. Add require_once to main plugin file

## REST Endpoints

- `GET /{{SLUG}}/v1/status` - Full status
- `GET /{{SLUG}}/v1/detect` - Detected plugins
- `GET /{{SLUG}}/v1/settings` - All settings
- `GET /{{SLUG}}/v1/settings/{plugin}` - Plugin settings
- `POST /{{SLUG}}/v1/settings/{plugin}` - Update settings

## Abilities

- `{{SLUG}}/status`
- `{{SLUG}}/get-settings`
- `{{SLUG}}/configure`
- `{{SLUG}}/detect`
