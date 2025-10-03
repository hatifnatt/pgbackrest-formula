{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}
{%- from tplroot ~ '/macros.jinja' import format_kwargs %}

{#- If pgbackrest:use_upstream_repo is true official repo will be configured #}
{%- if pbr.use_upstream_repo and pbr.external_repo_sate %}
include:
  - {{ pbr.external_repo_sate }}

# Workaround for issue https://github.com/saltstack/salt/issues/65080
# require will fail if a requisite only include other .sls
# Adding dummy state as a workaround
pgbackrest_repo_install_external_repo_dummy:
  test.show_notification:
    - text: "Workaround for salt issue #65080"

{%- elif pbr.use_upstream_repo and not pbr.external_repo_sate %}
pgbackrest_repo_configuration:
  test.show_notification:
    - name: pgbackrest_repo_configuration
    - text: |
        Repo configuration is not (yet) implemented in this formula.
        Use postgresql.repo state to configure official PostgrSQL repository

{#- Official repo configuration is not requested #}
{%- else %}
pgbackrest_repo_install_method:
  test.show_notification:
    - name: pgbackrest_repo_install_method
    - text: |
        Official repo configuration is not requested.
        If you want to configure repository set 'pgbackrest:use_upstream_repo' to true.
        Current value of pgbackrest:use_upstream_repo: '{{ pbr.use_upstream_repo }}'
{%- endif %}
