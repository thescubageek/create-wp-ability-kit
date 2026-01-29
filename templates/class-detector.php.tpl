<?php
/**
 * Plugin Detector
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

class Detector {

    private array $known_plugins = [
{{ADAPTER_CONFIGS}}
    ];

    private array $detected = [];
    private array $versions = [];

    public function __construct() {
        $this->detect();
    }

    public function detect(): void {
        $this->detected = [];
        $this->versions = [];

        foreach ($this->known_plugins as $slug => $config) {
            if ($this->is_plugin_active($config)) {
                $this->detected[$slug] = $config;
                $this->versions[$slug] = $this->get_plugin_version($config);
            }
        }
    }

    private function is_plugin_active(array $config): bool {
        switch ($config['detect_type']) {
            case 'constant':
                return defined($config['detect']);
            case 'class':
                return class_exists($config['detect']);
            case 'function':
                return function_exists($config['detect']);
            default:
                return false;
        }
    }

    private function get_plugin_version(array $config): string {
        if (!function_exists('get_plugin_data')) {
            require_once ABSPATH . 'wp-admin/includes/plugin.php';
        }

        $plugin_file = WP_PLUGIN_DIR . '/' . $config['plugin_file'];
        if (file_exists($plugin_file)) {
            $plugin_data = get_plugin_data($plugin_file);
            return $plugin_data['Version'] ?? 'unknown';
        }

        return 'unknown';
    }

    public function get_detected(): array {
        return $this->detected;
    }

    public function has(string $slug): bool {
        return isset($this->detected[$slug]);
    }

    public function get_adapter_class(string $slug): ?string {
        return $this->detected[$slug]['adapter'] ?? null;
    }

    public function get_adapter_classes(): array {
        $adapters = [];
        foreach ($this->detected as $slug => $config) {
            $adapters[$slug] = $config['adapter'];
        }
        return $adapters;
    }

    public function get_versions(): array {
        return $this->versions;
    }

    public function get_summary(): array {
        return [
            'total_detected' => count($this->detected),
            'plugins' => array_map(function($config, $slug) {
                return [
                    'slug' => $slug,
                    'name' => $config['name'],
                    'version' => $this->versions[$slug] ?? 'unknown',
                ];
            }, $this->detected, array_keys($this->detected)),
        ];
    }

    public function get_primary(): ?string {
        return $this->detected ? array_key_first($this->detected) : null;
    }
}
