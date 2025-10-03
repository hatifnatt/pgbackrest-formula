{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

{%- if pbr.install %}
  {#- Check that host_type is correctly set #}
  {%- if pbr.host_type in ('dbhost', 'repohost') %}

# Create directories
pgbackrest_config_repo_dir:
  file.directory:
    - name: "{{ pbr.repo_dir }}"
    - user: {{ pbr.user }}
    - group: {{ pbr.user }}
    - dir_mode: {{ pbr.repo_dir_mode }}
    - makedirs: true

pgbackrest_config_spool_dir:
  file.directory:
    - name: "{{ pbr.spool_dir }}"
    - user: {{ pbr.user }}
    - group: {{ pbr.user }}
    - dir_mode: {{ pbr.spool_dir_mode }}
    - makedirs: true

pgbackrest_config_logs_dir:
  file.directory:
    - name: "{{ pbr.logs_dir }}"
    - user: {{ pbr.user }}
    - group: {{ pbr.user }}
    - dir_mode: {{ pbr.logs_dir_mode }}
    - makedirs: true

# Just for information - show host type
pgbackrest_config_host_type_{{ pbr.host_type }}:
  test.show_notification:
    - name: pgbackrest_config_host_type_{{ pbr.host_type }}
    - text: |
        'pgbackrest.host_type': '{{ pbr.host_type|string }}'

# Create pgBackRest configuration file
pgbackrest_config_file:
  file.managed:
    - name: {{ pbr.config_file }}
    - source: salt://{{ tplroot }}/files/pgbackrest_{{ pbr.host_type }}.jinja
    - user: {{ pbr.user }}
    - group: {{ pbr.group }}
    - mode: {{ pbr.config_file_mode }}
    - template: jinja
    - context:
        tplroot: {{ tplroot }}

    {#- Iterate over all stanza skip 'name:command' variants #}
    {%- for s_name, s_data in pbr.stanza | dictsort if ':' not in s_name %}
      {%- set s_params = s_data.get('params', {}) -%}
      {%- set s_config = s_data.get('config', {}) -%}

      {#- If spool-path is defined, create spool directory #}
      {%- if 'spool-path' in s_config and s_config['spool-path'] %}
pgbackrest_config_{{ s_name }}_create_spool_dir:
  file.directory:
    - name: {{ s_config['spool-path'] }}
    - user: {{ pbr.user }}
    - group: {{ pbr.group }}
    - mode: {{ pbr.spool_dir_mode }}
    - makedirs: true
      {%- endif %}

      {#- Create repository directory if this host is a repository host
          or if this host is a database host but local directory is used as a repository #}
      {%- if (pbr.host_type == 'repohost'
              or pbr.host_type == 'dbhost'
              and ('repo1-host' not in s_config
                    or (s_config['repo1-host'] == 'localhost' or s_config['repo1-host'] == ''))) %}

        {#- Show warning - avoid defining repo path in global section (stanza) #}
        {%- if s_name == 'global' and ('repo1-path' in s_config and s_config['repo1-path'])  %}
pgbackrest_config_{{ s_name }}_repo_path_in_global:
  test.fail_without_changes:
    - name: pgbackrest_config_{{ s_name }}_repo_path_in_global
    - comment: |
        Avoid defining 'repo1-path' in 'global' section
        Define 'repo1-path' for each stanza
        '{{ s_name }}' configuration:
        {{ s_config|yaml(false)|indent(width=8) }}

        {#- Show error when repo1-path is not defined and stanza is not 'global' #}
        {%- elif s_name != 'global' and 'repo1-path' not in s_config %}
pgbackrest_config_{{ s_name }}_no_repo_path:
  test.fail_without_changes:
    - name: pgbackrest_config_{{ s_name }}_no_repo_path
    - comment: |
        'repo1-path' must be defined for stanza '{{ s_name }}'
        '{{ s_name }}' configuration:
        {{ s_config|yaml(false)|indent(width=8) }}

        {#- When 'repo1-path' is defined - create directory #}
        {%- elif 'repo1-path' in s_config and s_config['repo1-path'] %}
pgbackrest_config_{{ s_name }}_create_repo_dir:
  file.directory:
    - name: {{ s_config['repo1-path'] }}
    - user: {{ pbr.user }}
    - group: {{ pbr.group }}
    - mode: {{ pbr.repo_dir_mode }}
    - makedirs: true

          {#- Initialize stanza except for 'global' #}
          {%- if not s_name.startswith('global') %}
pgbackrest_config_stanza_create_{{ s_name }}:
  cmd.run:
    - name: pgbackrest stanza-create --stanza={{ s_name }}{% if s_params.get('create_offline', true) %} --no-online{% endif %}
    - runas: {{ pbr.user }}
    - unless: test -d {{ s_config['repo1-path'] }}/backup/{{ s_name }}
    - require:
      - file: pgbackrest_config_{{ s_name }}_create_repo_dir

            {%  if s_params.get('check_after_create', false) -%}
# Check stanza if requested
pgbackrest_config_stanza_check_{{ s_name }}:
  cmd.run:
    - name: pgbackrest check --archive-timeout=20 --stanza={{ s_name }} --log-level-console info
    - runas: {{ pbr.user }}
    - onchanges:
      - cmd: pgbackrest_config_stanza_create_{{ s_name }}
            {%  endif -%}

          {%- endif %}

        {%- endif %}
      {%- endif %}
    {%- endfor %}

  {%- else %}
pgbackrest_config_host_type_notice:
  test.fail_without_changes:
    - name: pgbackrest_config_host_type_notice
    - comment: |
        'pgbackrest.host_type' must be one of 'dbhost' or 'repohost'
        current value for 'pgbackrest.host_type': '{{ pbr.host_type|string }}',
        can't proceed with current value.

  {%- endif %}

{#- pgbackrest is not selected for installation #}
{%- else %}
pgbackrest_config_install_notice:
  test.show_notification:
    - name: pgbackrest_config_install_notice
    - text: |
        pgbackrest is not selected for installation, current value
        for 'pgbackrest:install': {{ pbr.install|string|lower }}, if you want to install pgbackrest
        you need to set it to 'true'.

{%- endif %}
