{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

{% if pbr.version and grains.os_family|lower == 'debian' %}
pgbackrest_package_pin:
  file.managed:
    - name: /etc/apt/preferences.d/pgbackrest
    - user: root
    - group: root
    - mode: 644
    - contents: |
        ## This file managed my Salt, {{ tplroot }} fromula, your changes will be overwritten.
        Package: pgbackrest
        Pin: version {{ pbr.version }}
        Pin-Priority: 1000

{% elif grains.os_family|lower != 'debian' %}
pgbackrest_package_pin:
  test.show_notification:
    - name: Available on Debian family OS-es only
    - text: Apt pinning available only on Debian based distributives
{% endif %}
