# Remove 'pgbackrest' from 'roles' grain
pgbackrest_role_clean:
  grains.list_absent:
    - name: roles
    - value: pgbackrest
