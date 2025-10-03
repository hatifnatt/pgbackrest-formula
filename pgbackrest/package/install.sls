{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

{%- if pbr.install %}
  {#- Install pgbackrest from packages #}
include:
  - {{ tplroot }}.repo.install
  - .pin

  {#- Install packages required for further execution of 'package' installation method #}
  {%- if 'prereq_pkgs' in pbr.package and pbr.package.prereq_pkgs %}
pgbackrest_package_install_prerequisites:
  pkg.installed:
    - pkgs: {{ pbr.package.prereq_pkgs|tojson }}
    - require:
      - sls: {{ tplroot }}.repo.install
    - require_in:
      - pkg: pgbackrest_package_install
  {%- endif %}

  {%- if 'pkgs_extra' in pbr.package and pbr.package.pkgs_extra %}
pgbackrest_package_install_extra:
  pkg.installed:
    - pkgs: {{ pbr.package.pkgs_extra|tojson }}
    - require:
      - sls: {{ tplroot }}.repo.install
    - require_in:
      - pkg: pgbackrest_package_install
  {%- endif %}

pgbackrest_package_install:
  pkg.installed:
    - pkgs:
  {%- for pkg in pbr.package.pkgs %}
      - {{ pkg }}{% if 'version' in pbr and pbr.version and 'pgbackrest' in pkg %}: '{{ pbr.version }}*'{% endif %}
  {%- endfor %}
    - hold: {{ pbr.package.hold }}
    - update_holds: {{ pbr.package.update_holds }}
  {%- if salt['grains.get']('os_family') == 'Debian' %}
    - install_recommends: {{ pbr.package.install_recommends }}
  {%- endif %}
    - require:
      - sls: {{ tplroot }}.repo.install

{#- pgbackrest is not selected for installation #}
{%- else %}
pgbackrest_package_install_notice:
  test.show_notification:
    - name: pgbackrest_package_install
    - text: |
        pgbackrest is not selected for installation, current value
        for 'pgbackrest:install': {{ pbr.install|string|lower }}, if you want to install pgbackrest
        you need to set it to 'true'.

{%- endif %}
