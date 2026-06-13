#!/usr/bin/env python3
"""
Writes ~/.dbt/profiles.yml from environment variables.
Called by GitHub Actions CI to avoid YAML heredoc indentation issues.
"""
import os

account = os.environ["SNOWFLAKE_ACCOUNT"]
user = os.environ["SNOWFLAKE_USER"]

content = f"""ipl_dbt:
  target: ci
  outputs:
    ci:
      type: snowflake
      account: "{account}"
      user: "{user}"
      private_key_path: /tmp/snowflake_key.p8
      role: ACCOUNTADMIN
      warehouse: DEV_WH
      database: IPL_DB
      schema: DBT_CI
      threads: 4
"""

os.makedirs(os.path.expanduser("~/.dbt"), exist_ok=True)
with open(os.path.expanduser("~/.dbt/profiles.yml"), "w") as f:
    f.write(content)

print("profiles.yml written successfully")
