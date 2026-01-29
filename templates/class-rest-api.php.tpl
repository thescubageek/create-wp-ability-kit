<?php
/**
 * REST API
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

class REST_API {

    private string $namespace = '{{SLUG}}/v1';

    public function register_routes(): void {
        // Status endpoint
        register_rest_route($this->namespace, '/status', [
            'methods' => 'GET',
            'callback' => [$this, 'get_status'],
            'permission_callback' => [$this, 'check_permissions'],
        ]);

        // Detect plugins endpoint
        register_rest_route($this->namespace, '/detect', [
            'methods' => 'GET',
            'callback' => [$this, 'detect_plugins'],
            'permission_callback' => [$this, 'check_permissions'],
        ]);

        // Settings endpoints
        register_rest_route($this->namespace, '/settings', [
            'methods' => 'GET',
            'callback' => [$this, 'get_settings'],
            'permission_callback' => [$this, 'check_permissions'],
        ]);

        register_rest_route($this->namespace, '/settings/(?P<plugin>[a-z0-9-]+)', [
            [
                'methods' => 'GET',
                'callback' => [$this, 'get_plugin_settings'],
                'permission_callback' => [$this, 'check_permissions'],
            ],
            [
                'methods' => 'POST',
                'callback' => [$this, 'update_plugin_settings'],
                'permission_callback' => [$this, 'check_permissions'],
            ],
        ]);

        // Webhook endpoint
        register_rest_route($this->namespace, '/webhook', [
            'methods' => 'POST',
            'callback' => [$this, 'handle_webhook'],
            'permission_callback' => [$this, 'check_webhook_permissions'],
        ]);
    }

    // Permission callbacks

    public function check_permissions(): bool {
        return current_user_can('manage_options');
    }

    public function check_webhook_permissions(\WP_REST_Request $request): bool {
        $secret = get_option('{{PREFIX}}_webhook_secret');

        if (empty($secret)) {
            return false;
        }

        $provided = $request->get_header('X-Webhook-Secret');

        return hash_equals($secret, $provided ?? '');
    }

    // Route handlers

    public function get_status(\WP_REST_Request $request): \WP_REST_Response {
        $manager = Manager::instance();
        $status = $manager->get_status();

        return new \WP_REST_Response($status, 200);
    }

    public function detect_plugins(\WP_REST_Request $request): \WP_REST_Response {
        $detector = new Detector();
        $summary = $detector->get_summary();

        return new \WP_REST_Response($summary, 200);
    }

    public function get_settings(\WP_REST_Request $request): \WP_REST_Response {
        $manager = Manager::instance();
        $settings = $manager->get_all_settings();

        return new \WP_REST_Response([
            'success' => true,
            'settings' => $settings,
        ], 200);
    }

    public function get_plugin_settings(\WP_REST_Request $request): \WP_REST_Response {
        $manager = Manager::instance();
        $plugin = $request->get_param('plugin');

        $adapter = $manager->get_adapter($plugin);
        if (!$adapter) {
            return new \WP_REST_Response([
                'success' => false,
                'error' => 'Plugin not found or not active',
            ], 404);
        }

        return new \WP_REST_Response([
            'success' => true,
            'plugin' => $plugin,
            'settings' => $adapter->get_settings(),
        ], 200);
    }

    public function update_plugin_settings(\WP_REST_Request $request): \WP_REST_Response {
        $manager = Manager::instance();
        $plugin = $request->get_param('plugin');
        $settings = $request->get_json_params();

        $result = $manager->update_settings($plugin, $settings);

        $status = ($result['success'] ?? false) ? 200 : 400;

        return new \WP_REST_Response($result, $status);
    }

    public function handle_webhook(\WP_REST_Request $request): \WP_REST_Response {
        $action = $request->get_param('action');
        $params = $request->get_json_params();

        do_action('{{PREFIX}}_webhook_triggered', $action, $params);

        return new \WP_REST_Response([
            'success' => true,
            'message' => 'Webhook received',
            'action' => $action,
        ], 200);
    }
}
