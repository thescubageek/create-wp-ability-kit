# {{NAME_TITLE}} Kit Skill

Manage WordPress {{NAME}} through a unified interface.

## Trigger

Use this skill when the user wants to:
- Check {{NAME}} status
- Configure {{NAME}} settings
- Detect installed {{NAME}} plugins

## Available Actions

### Get Status
```
GET /wp-json/{{SLUG}}/v1/status
```

Returns detected plugins, their status, and capabilities.

### Get Settings
```
GET /wp-json/{{SLUG}}/v1/settings
```

Returns settings from all detected plugins.

### Get Plugin Settings
```
GET /wp-json/{{SLUG}}/v1/settings/{plugin}
```

Returns settings for a specific plugin.

### Configure Plugin
```
POST /wp-json/{{SLUG}}/v1/settings/{plugin}
Body: { "setting_name": "value" }
```

Updates settings for a specific plugin.

### Detect Plugins
```
GET /wp-json/{{SLUG}}/v1/detect
```

Returns list of detected and supported plugins.

## Workflow Examples

### "What {{NAME}} plugins are installed?"
1. Call `GET /detect`
2. Report detected plugins with versions

### "Check {{NAME}} status"
1. Call `GET /status`
2. Report status of each detected plugin

### "Configure {plugin}"
1. Call `GET /settings/{plugin}` to see current settings
2. Determine changes needed
3. Call `POST /settings/{plugin}` with new settings
4. Confirm changes applied

## Composability

{{NAME_TITLE}} Kit works with other ability kits:

```
# Example: After backup, clear cache
wp-backup-kit/create type=database
wp-perf-kit/clear-cache
```

## Error Handling

Common errors:
- "Plugin not found" - Check plugin slug spelling
- "Not configured" - Plugin is not active or properly set up
