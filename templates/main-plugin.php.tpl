<?php
/**
 * Plugin Name: {{NAME_TITLE}} Kit - {{NAME_TITLE}} Abilities
 * Plugin URI: https://github.com/thescubageek/{{SLUG}}
 * Description: {{DESCRIPTION}}
 * Version: 1.0.0
 * Requires at least: 6.0
 * Requires PHP: 8.0
 * Author: {{AUTHOR}}
 * Author URI: {{AUTHOR_URI}}
 * License: GPL v2 or later
 * License URI: https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain: {{TEXT_DOMAIN}}
 * Domain Path: /languages
 */

namespace {{NAMESPACE}};

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

// Plugin constants
define('{{CONSTANT}}_VERSION', '1.0.0');
define('{{CONSTANT}}_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('{{CONSTANT}}_PLUGIN_URL', plugin_dir_url(__FILE__));
define('{{CONSTANT}}_PLUGIN_BASENAME', plugin_basename(__FILE__));

/**
 * Main Plugin Class
 */
final class {{NAMESPACE}} {

    private static ?{{NAMESPACE}} $instance = null;
    private ?Detector $detector = null;

    public static function instance(): {{NAMESPACE}} {
        if (is_null(self::$instance)) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    private function __construct() {
        $this->load_dependencies();
        $this->init_hooks();
    }

    private function load_dependencies(): void {
        // Core classes
        require_once {{CONSTANT}}_PLUGIN_DIR . 'includes/class-detector.php';
        require_once {{CONSTANT}}_PLUGIN_DIR . 'includes/class-adapter.php';
        require_once {{CONSTANT}}_PLUGIN_DIR . 'includes/class-manager.php';

        // Adapters
{{ADAPTER_REQUIRES}}

        // Abilities API (WordPress 6.9+)
        if (function_exists('wp_register_ability')) {
            require_once {{CONSTANT}}_PLUGIN_DIR . 'includes/class-abilities.php';
        }

        // REST API
        require_once {{CONSTANT}}_PLUGIN_DIR . 'includes/class-rest-api.php';

        // Admin
        if (is_admin()) {
            require_once {{CONSTANT}}_PLUGIN_DIR . 'admin/class-admin.php';
        }
    }

    private function init_hooks(): void {
        add_action('init', [$this, 'init']);
        add_action('rest_api_init', [$this, 'init_rest_api']);
        add_action('init', [$this, 'init_abilities'], 20);
    }

    public function init(): void {
        load_plugin_textdomain('{{TEXT_DOMAIN}}', false, dirname({{CONSTANT}}_PLUGIN_BASENAME) . '/languages');

        $this->detector = new Detector();
        Manager::instance()->init($this->detector);

        if (is_admin()) {
            $admin = new Admin();
            $admin->init();
        }
    }

    public function init_rest_api(): void {
        $rest_api = new REST_API();
        $rest_api->register_routes();
    }

    public function init_abilities(): void {
        if (function_exists('wp_register_ability')) {
            $abilities = new Abilities();
            $abilities->register();
        }
    }

    public function detector(): ?Detector {
        return $this->detector;
    }

    private function __clone() {}
    public function __wakeup() {
        throw new \Exception('Cannot unserialize singleton');
    }
}

function {{PREFIX}}(): {{NAMESPACE}} {
    return {{NAMESPACE}}::instance();
}

add_action('plugins_loaded', '{{NAMESPACE}}\\{{PREFIX}}', 20);

register_activation_hook(__FILE__, function() {
    flush_rewrite_rules();
});

register_deactivation_hook(__FILE__, function() {
    flush_rewrite_rules();
});
