{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

{%- if pbr.install %}
  {#- Check that host_type is correctly set #}
  {%- if pbr.host_type in ('dbhost', 'repohost') %}

pgbackrest_cron_host_type_{{ pbr.host_type }}:
  test.show_notification:
    - name: pgbackrest_cron_host_type_{{ pbr.host_type }}
    - text: |
        'pgbackrest.host_type': '{{ pbr.host_type|string }}'

{#- Manage pgbackrest cron jobs #}
{%- set valid_backup_types = pbr.lookup.valid_backup_types %}
{#- Iterate over all stanza skip 'name:command' variants and 'global' stanza #}
{% for s_name, s_data in pbr.stanza | dictsort if not (':' in s_name or s_name.startswith('global')) -%}
  {%- set s_cron  = s_data.get('cron', {}) %}
  {%- set s_config = s_data.get('config', {}) -%}

  {#- Proceed only when some cron jobs are defined #}
  {%- if s_cron %}
    {#- Add cron jobs only if this host is a repository host
        or if this host is a database host but local directory is used as a repository #}
    {%- if (pbr.host_type == 'repohost'
            or pbr.host_type == 'dbhost'
            and ('repo1-host' not in s_config
                  or (s_config['repo1-host'] == 'localhost' or s_config['repo1-host'] == ''))) %}

      {%- for backup_type, cron in s_data.cron.items() %}
        {#- Proceed only for valid backup types #}
        {%- if backup_type in valid_backup_types %}
          {#- If 'cmd' is set in cron job definition use it 'as is',
              otherwise build backup command from a backup type and stanza name #}
          {%- set cron_cmd = cron.cmd if 'cmd' in cron
                              else 'pgbackrest backup --type=' ~ backup_type ~ ' --stanza=' ~ s_name %}
pgbackrest_cron_{{ s_name }}_{{ backup_type }}:
  cron:
    - {{ cron.ensure }}
    - identifier: pgbackrest_cron_{{ s_name }}_{{ backup_type }}
    - name: '{{ cron_cmd }}'
    - user: {{ pbr.user }}
    - minute: '{{ cron.minute }}'
    - hour: '{{ cron.hour }}'
    - daymonth: '{{ cron.daymonth }}'
    - month: '{{ cron.month }}'
    - dayweek: '{{ cron.dayweek }}'

        {#- Invalid backup job type #}
        {%- else %}
pgbackrest_cron_{{ s_name }}_invalid_backup_type:
  test.fail_without_changes:
    - name: pgbackrest_cron_{{ s_name }}_invalid_backup_type
    - comment: |
        Invalid backup type '{{ backup_type }}' for stanza '{{ s_name }}'
        Valid backup types for cron jobs are:
        {{ valid_backup_types|yaml(false)|indent(width=8) }}

        {%- endif %}
      {%- endfor %}

    {%- else %}
pgbackrest_cron_{{ s_name }}_not_applicable:
  test.show_notification:
    - name: Cron tasks are not required on this host
    - text: Remote repository host specified ({{ s_config['repo1-host'] }}) no local cron tasks are required.
    {%- endif %}

  {#- Show info when no cron jobs are defined #}
  {%- else %}
pgbackrest_cron_{{ s_name }}_no_jobs:
  test.show_notification:
    - name: pgbackrest_cron_{{ s_name }}_no_jobs
    - text: |
        No valid cron jobs are defined for stanza '{{ s_name }}'
        Stanza '{{ s_name }}' cron configuration is:
        {{ s_cron|yaml(false)|indent(width=8) }}
  {%- endif %}

{%- endfor %}


  {%- else %}
pgbackrest_cron_host_type_notice:
  test.fail_without_changes:
    - name: pgbackrest_cron_host_type_notice
    - comment: |
        'pgbackrest.host_type' must be one of 'dbhost' or 'repohost'
        current value for 'pgbackrest.host_type': '{{ pbr.host_type|string }}',
        can't proceed with current value.

  {%- endif %}

{#- pgbackrest is not selected for installation #}
{%- else %}
pgbackrest_cron_install_notice:
  test.show_notification:
    - name: pgbackrest_cron_install_notice
    - text: |
        pgbackrest is not selected for installation, current value
        for 'pgbackrest:install': {{ pbr.install|string|lower }}, if you want to install pgbackrest
        you need to set it to 'true'.

{%- endif %}
