{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

pgbackrest_repo_clean:
  test.show_notification:
    - name: pgbackrest_repo_clean
    - text: |
        Repo configuration and cleanup is not (yet) implemented in this formula.
