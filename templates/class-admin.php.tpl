<?php
/**
 * Admin Dashboard (Read-only Status)
 *
 * @package {{NAMESPACE}}
 */

namespace {{NAMESPACE}};

class Admin {

    public function init(): void {
        add_action('admin_menu', [$this, 'add_menu']);
        add_action('admin_enqueue_scripts', [$this, 'enqueue_styles']);
    }

    public function add_menu(): void {
        add_management_page(
            __('{{NAME_TITLE}} Kit', '{{TEXT_DOMAIN}}'),
            __('{{NAME_TITLE}} Kit', '{{TEXT_DOMAIN}}'),
            'manage_options',
            '{{SLUG}}',
            [$this, 'render_page']
        );
    }

    public function enqueue_styles(string $hook): void {
        if ($hook !== 'tools_page_{{SLUG}}') {
            return;
        }

        wp_add_inline_style('common', $this->get_inline_styles());
    }

    public function render_page(): void {
        $manager = Manager::instance();
        $status = $manager->get_status();
        $detector = new Detector();
        $summary = $detector->get_summary();

        ?>
        <div class="wrap {{PREFIX}}-admin">
            <h1><?php esc_html_e('{{NAME_TITLE}} Kit - Status Dashboard', '{{TEXT_DOMAIN}}'); ?></h1>

            <div class="{{PREFIX}}-notice">
                <p>
                    <strong><?php esc_html_e('Abilities-First Plugin', '{{TEXT_DOMAIN}}'); ?></strong><br>
                    <?php esc_html_e('This dashboard is read-only. Configure via the WordPress Abilities API, REST API, or your AI assistant.', '{{TEXT_DOMAIN}}'); ?>
                </p>
            </div>

            <!-- Detected Plugins -->
            <div class="{{PREFIX}}-card">
                <h2><?php esc_html_e('Detected Plugins', '{{TEXT_DOMAIN}}'); ?></h2>
                <?php if (empty($summary['plugins'])) : ?>
                    <p class="{{PREFIX}}-empty">
                        <?php esc_html_e('No supported plugins detected.', '{{TEXT_DOMAIN}}'); ?>
                    </p>
                <?php else : ?>
                    <table class="{{PREFIX}}-table">
                        <thead>
                            <tr>
                                <th><?php esc_html_e('Plugin', '{{TEXT_DOMAIN}}'); ?></th>
                                <th><?php esc_html_e('Version', '{{TEXT_DOMAIN}}'); ?></th>
                                <th><?php esc_html_e('Status', '{{TEXT_DOMAIN}}'); ?></th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php foreach ($summary['plugins'] as $plugin) : ?>
                                <?php $adapter_status = $status['plugins'][$plugin['slug']] ?? []; ?>
                                <tr>
                                    <td>
                                        <strong><?php echo esc_html($plugin['name']); ?></strong>
                                        <br><code><?php echo esc_html($plugin['slug']); ?></code>
                                    </td>
                                    <td><?php echo esc_html($plugin['version']); ?></td>
                                    <td>
                                        <?php if ($adapter_status['success'] ?? false) : ?>
                                            <span class="{{PREFIX}}-status-ok">Active</span>
                                        <?php else : ?>
                                            <span class="{{PREFIX}}-status-error">Error</span>
                                        <?php endif; ?>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                <?php endif; ?>
            </div>

            <!-- Capabilities -->
            <div class="{{PREFIX}}-card">
                <h2><?php esc_html_e('Capabilities', '{{TEXT_DOMAIN}}'); ?></h2>
                <?php $all_caps = $status['capabilities'] ?? []; ?>
                <?php if (empty($all_caps)) : ?>
                    <p class="{{PREFIX}}-empty">
                        <?php esc_html_e('No capabilities available.', '{{TEXT_DOMAIN}}'); ?>
                    </p>
                <?php else : ?>
                    <?php foreach ($all_caps as $plugin_slug => $caps) : ?>
                        <div class="{{PREFIX}}-caps">
                            <strong><?php echo esc_html($plugin_slug); ?>:</strong>
                            <?php foreach ($caps as $cap) : ?>
                                <span class="{{PREFIX}}-cap"><?php echo esc_html($cap); ?></span>
                            <?php endforeach; ?>
                        </div>
                    <?php endforeach; ?>
                <?php endif; ?>
            </div>

            <!-- API Info -->
            <div class="{{PREFIX}}-card">
                <h2><?php esc_html_e('API Endpoints', '{{TEXT_DOMAIN}}'); ?></h2>
                <table class="{{PREFIX}}-table">
                    <thead>
                        <tr>
                            <th><?php esc_html_e('Method', '{{TEXT_DOMAIN}}'); ?></th>
                            <th><?php esc_html_e('Endpoint', '{{TEXT_DOMAIN}}'); ?></th>
                            <th><?php esc_html_e('Description', '{{TEXT_DOMAIN}}'); ?></th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><code>GET</code></td>
                            <td><code>/wp-json/{{SLUG}}/v1/status</code></td>
                            <td><?php esc_html_e('Get full status', '{{TEXT_DOMAIN}}'); ?></td>
                        </tr>
                        <tr>
                            <td><code>GET</code></td>
                            <td><code>/wp-json/{{SLUG}}/v1/detect</code></td>
                            <td><?php esc_html_e('Detect plugins', '{{TEXT_DOMAIN}}'); ?></td>
                        </tr>
                        <tr>
                            <td><code>GET</code></td>
                            <td><code>/wp-json/{{SLUG}}/v1/settings</code></td>
                            <td><?php esc_html_e('Get all settings', '{{TEXT_DOMAIN}}'); ?></td>
                        </tr>
                        <tr>
                            <td><code>POST</code></td>
                            <td><code>/wp-json/{{SLUG}}/v1/settings/{plugin}</code></td>
                            <td><?php esc_html_e('Update plugin settings', '{{TEXT_DOMAIN}}'); ?></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Abilities Info -->
            <div class="{{PREFIX}}-card">
                <h2><?php esc_html_e('WordPress Abilities', '{{TEXT_DOMAIN}}'); ?></h2>
                <?php if (function_exists('wp_register_ability')) : ?>
                    <p class="{{PREFIX}}-success">
                        <?php esc_html_e('WordPress 6.9+ Abilities API is available.', '{{TEXT_DOMAIN}}'); ?>
                    </p>
                    <ul class="{{PREFIX}}-abilities-list">
                        <li><code>{{SLUG}}/status</code> - <?php esc_html_e('Get status', '{{TEXT_DOMAIN}}'); ?></li>
                        <li><code>{{SLUG}}/get-settings</code> - <?php esc_html_e('Get settings', '{{TEXT_DOMAIN}}'); ?></li>
                        <li><code>{{SLUG}}/configure</code> - <?php esc_html_e('Configure plugin', '{{TEXT_DOMAIN}}'); ?></li>
                        <li><code>{{SLUG}}/detect</code> - <?php esc_html_e('Detect plugins', '{{TEXT_DOMAIN}}'); ?></li>
                    </ul>
                <?php else : ?>
                    <p class="{{PREFIX}}-notice-inline">
                        <?php esc_html_e('WordPress Abilities API not available. Upgrade to WordPress 6.9+ for full AI assistant integration.', '{{TEXT_DOMAIN}}'); ?>
                    </p>
                <?php endif; ?>
            </div>
        </div>
        <?php
    }

    private function get_inline_styles(): string {
        return '
            .{{PREFIX}}-admin { max-width: 1200px; }
            .{{PREFIX}}-card {
                background: #fff;
                border: 1px solid #c3c4c7;
                border-radius: 4px;
                padding: 20px;
                margin: 20px 0;
            }
            .{{PREFIX}}-card h2 {
                margin-top: 0;
                padding-bottom: 10px;
                border-bottom: 1px solid #eee;
            }
            .{{PREFIX}}-table {
                width: 100%;
                border-collapse: collapse;
            }
            .{{PREFIX}}-table th,
            .{{PREFIX}}-table td {
                text-align: left;
                padding: 10px;
                border-bottom: 1px solid #eee;
            }
            .{{PREFIX}}-table th {
                font-weight: 600;
                background: #f6f7f7;
            }
            .{{PREFIX}}-notice {
                background: #fff8e5;
                border-left: 4px solid #ffb900;
                padding: 12px 20px;
                margin: 20px 0;
            }
            .{{PREFIX}}-empty {
                color: #666;
                font-style: italic;
            }
            .{{PREFIX}}-status-ok {
                color: #00a32a;
                font-weight: 600;
            }
            .{{PREFIX}}-status-error {
                color: #d63638;
                font-weight: 600;
            }
            .{{PREFIX}}-caps {
                margin: 10px 0;
            }
            .{{PREFIX}}-cap {
                display: inline-block;
                background: #f0f0f1;
                padding: 2px 8px;
                margin: 2px;
                border-radius: 3px;
                font-size: 12px;
            }
            .{{PREFIX}}-abilities-list {
                margin: 0;
                padding-left: 20px;
            }
            .{{PREFIX}}-abilities-list li {
                margin: 8px 0;
            }
            .{{PREFIX}}-success {
                color: #00a32a;
            }
            .{{PREFIX}}-notice-inline {
                color: #996800;
            }
        ';
    }
}
