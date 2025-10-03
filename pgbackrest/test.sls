# Some dirty print debug here
{%- set tplroot = tpldir.split('/')[0] %}
{%- from tplroot ~ '/map.jinja' import pgbackrest as pbr %}

pgbackrest_test_print_dict:
  test.configurable_test_state:
    - name: Print some dict
    - result: true
    - changes: false
    - comment: |
        {{ pbr|yaml(False)|indent(width=8) }}
