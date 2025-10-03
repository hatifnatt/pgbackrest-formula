{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

{%- if pbr.install %}
  {#- Check that host_type is correctly set #}
  {%- if pbr.host_type in ('dbhost', 'repohost') %}

# Ensure 'pgbackrest' is present in 'roles' grain
pgbackrest_role_set:
  grains.list_present:
    - name: roles
    - value: pgbackrest

  {%- else %}
pgbackrest_role_host_type_notice:
  test.fail_without_changes:
    - name: pgbackrest_role_host_type_notice
    - comment: |
        'roles' grain is not updated
        'pgbackrest.host_type' must be one of 'dbhost' or 'repohost'
        current value for 'pgbackrest.host_type': '{{ pbr.host_type|string }}',
        can't proceed with current value.

  {%- endif %}

{#- pgbackrest is not selected for installation #}
{%- else %}
pgbackrest_role_install_notice:
  test.show_notification:
    - name: pgbackrest_role_install_notice
    - text: |
        pgbackrest is not selected for installation, current value
        for 'pgbackrest:install': {{ pbr.install|string|lower }}, if you want to install pgbackrest
        you need to set it to 'true'.

{%- endif %}
