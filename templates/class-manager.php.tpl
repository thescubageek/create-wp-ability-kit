<?php
/**
 * Manager
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

class Manager {

    private static ?Manager $instance = null;
    private array $adapters = [];
    private ?Detector $detector = null;

    public static function instance(): Manager {
        if (is_null(self::$instance)) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    private function __construct() {}

    public function init(Detector $detector): void {
        $this->detector = $detector;
        $this->load_adapters();
    }

    private function load_adapters(): void {
        foreach ($this->detector->get_adapter_classes() as $slug => $class) {
            if (class_exists($class)) {
                $this->adapters[$slug] = new $class();
            }
        }
    }

    public function get_adapters(): array {
        return $this->adapters;
    }

    public function get_adapter(string $slug): ?AdapterInterface {
        return $this->adapters[$slug] ?? null;
    }

    public function has_adapter(string $slug): bool {
        return isset($this->adapters[$slug]);
    }

    public function get_primary_adapter(): ?AdapterInterface {
        $primary = $this->detector->get_primary();
        return $primary ? $this->get_adapter($primary) : null;
    }

    /**
     * Get full status from all adapters
     */
    public function get_status(): array {
        $status = [
            'plugins' => [],
            'capabilities' => $this->get_all_capabilities(),
        ];

        foreach ($this->adapters as $slug => $adapter) {
            $status['plugins'][$slug] = $adapter->get_status();
        }

        return $status;
    }

    /**
     * Get settings from all adapters
     */
    public function get_all_settings(): array {
        $settings = [];

        foreach ($this->adapters as $slug => $adapter) {
            $settings[$slug] = $adapter->get_settings();
        }

        return $settings;
    }

    /**
     * Update settings for a specific plugin
     */
    public function update_settings(string $plugin, array $settings): array {
        $adapter = $this->get_adapter($plugin);

        if (!$adapter) {
            return [
                'success' => false,
                'error' => sprintf('Plugin %s not found or not active', $plugin),
            ];
        }

        return $adapter->update_settings($settings);
    }

    /**
     * Get aggregated capabilities
     */
    public function get_all_capabilities(): array {
        $capabilities = [];

        foreach ($this->adapters as $slug => $adapter) {
            $capabilities[$slug] = $adapter->get_capabilities();
        }

        return $capabilities;
    }

    /**
     * Check if any adapter has a capability
     */
    public function has_capability(string $capability): bool {
        foreach ($this->adapters as $adapter) {
            if ($adapter->has_capability($capability)) {
                return true;
            }
        }
        return false;
    }
}
