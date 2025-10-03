{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

pgbackrest_package_clean:
  pkg.removed:
    - pkgs:
    {%- for pkg in pbr.package.pkgs %}
      - {{ pkg }}
    {%- endfor %}
