<?php
/**
 * Base Adapter
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

interface AdapterInterface {

    public function get_slug(): string;
    public function get_name(): string;
    public function is_configured(): bool;

    /**
     * Get current status
     * @return array Status info
     */
    public function get_status(): array;

    /**
     * Get current settings
     * @return array Settings
     */
    public function get_settings(): array;

    /**
     * Update settings
     * @param array $settings Settings to update
     * @return array Result
     */
    public function update_settings(array $settings): array;

    /**
     * Get capabilities
     * @return array List of capabilities
     */
    public function get_capabilities(): array;
}

abstract class BaseAdapter implements AdapterInterface {

    protected string $slug;
    protected string $name;

    public function get_slug(): string {
        return $this->slug;
    }

    public function get_name(): string {
        return $this->name;
    }

    public function is_configured(): bool {
        return true;
    }

    public function get_capabilities(): array {
        return [];
    }

    public function has_capability(string $cap): bool {
        return in_array($cap, $this->get_capabilities(), true);
    }

    protected function format_bytes(int $bytes): string {
        $units = ['B', 'KB', 'MB', 'GB'];
        $i = 0;
        while ($bytes >= 1024 && $i < count($units) - 1) {
            $bytes /= 1024;
            $i++;
        }
        return round($bytes, 2) . ' ' . $units[$i];
    }

    protected function format_timestamp($timestamp): string {
        if (is_numeric($timestamp)) {
            return date('Y-m-d H:i:s', $timestamp);
        }
        return $timestamp;
    }

    protected function success(string $message, array $data = []): array {
        return array_merge([
            'success' => true,
            'message' => $message,
            'plugin' => $this->slug,
        ], $data);
    }

    protected function error(string $message, array $data = []): array {
        return array_merge([
            'success' => false,
            'error' => $message,
            'plugin' => $this->slug,
        ], $data);
    }
}
