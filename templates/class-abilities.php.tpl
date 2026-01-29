<?php
/**
 * WordPress Abilities API Integration
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

class Abilities {

    public function register(): void {
        if (!function_exists('wp_register_ability')) {
            return;
        }

        $this->register_status_ability();
        $this->register_settings_ability();
        $this->register_configure_ability();
        $this->register_detect_ability();
    }

    private function register_status_ability(): void {
        wp_register_ability('{{SLUG}}/status', [
            'title' => __('Get Status', '{{TEXT_DOMAIN}}'),
            'description' => __('Get the current status across all detected plugins.', '{{TEXT_DOMAIN}}'),
            'category' => '{{CATEGORY}}',
            'callback' => [$this, 'handle_status'],
            'schema' => [
                'type' => 'object',
                'properties' => [],
            ],
        ]);
    }

    private function register_settings_ability(): void {
        wp_register_ability('{{SLUG}}/get-settings', [
            'title' => __('Get Settings', '{{TEXT_DOMAIN}}'),
            'description' => __('Get current settings from detected plugins.', '{{TEXT_DOMAIN}}'),
            'category' => '{{CATEGORY}}',
            'callback' => [$this, 'handle_get_settings'],
            'schema' => [
                'type' => 'object',
                'properties' => [
                    'plugin' => [
                        'type' => 'string',
                        'description' => 'Specific plugin to get settings from',
                    ],
                ],
            ],
        ]);
    }

    private function register_configure_ability(): void {
        wp_register_ability('{{SLUG}}/configure', [
            'title' => __('Configure Plugin', '{{TEXT_DOMAIN}}'),
            'description' => __('Update settings for a specific plugin.', '{{TEXT_DOMAIN}}'),
            'category' => '{{CATEGORY}}',
            'callback' => [$this, 'handle_configure'],
            'schema' => [
                'type' => 'object',
                'required' => ['plugin', 'settings'],
                'properties' => [
                    'plugin' => [
                        'type' => 'string',
                        'description' => 'Plugin to configure',
                    ],
                    'settings' => [
                        'type' => 'object',
                        'description' => 'Settings to update',
                    ],
                ],
            ],
        ]);
    }

    private function register_detect_ability(): void {
        wp_register_ability('{{SLUG}}/detect', [
            'title' => __('Detect Plugins', '{{TEXT_DOMAIN}}'),
            'description' => __('Detect which plugins are installed and active.', '{{TEXT_DOMAIN}}'),
            'category' => '{{CATEGORY}}',
            'callback' => [$this, 'handle_detect'],
            'schema' => [
                'type' => 'object',
                'properties' => [],
            ],
        ]);
    }

    // Callback handlers

    public function handle_status(array $params): array {
        $manager = Manager::instance();
        return $manager->get_status();
    }

    public function handle_get_settings(array $params): array {
        $manager = Manager::instance();
        $plugin = $params['plugin'] ?? null;

        if ($plugin) {
            $adapter = $manager->get_adapter($plugin);
            if (!$adapter) {
                return [
                    'success' => false,
                    'error' => sprintf('Plugin %s not found or not active', $plugin),
                ];
            }
            return [
                'success' => true,
                'plugin' => $plugin,
                'settings' => $adapter->get_settings(),
            ];
        }

        return [
            'success' => true,
            'settings' => $manager->get_all_settings(),
        ];
    }

    public function handle_configure(array $params): array {
        $manager = Manager::instance();
        $plugin = $params['plugin'] ?? '';
        $settings = $params['settings'] ?? [];

        if (empty($plugin)) {
            return [
                'success' => false,
                'error' => 'Plugin parameter is required',
            ];
        }

        return $manager->update_settings($plugin, $settings);
    }

    public function handle_detect(array $params): array {
        $detector = new Detector();
        return $detector->get_summary();
    }
}
