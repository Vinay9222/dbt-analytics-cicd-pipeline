# 🚀 dbt Databricks Analytics & CI/CD Project

Refer to the main [README.md](file:///C:/Users/vinay/Desktop/DBT/README.md) in the workspace root directory for complete architecture documentation, setup instructions, execution commands, and multi-environment configurations.

### Quick Start Commands
```bash
# Debug Databricks connection
dbt debug --project-dir dbt_tutorial

# Run full project in Development
dbt build --project-dir dbt_tutorial --target dev

# Run full project in Production
dbt build --project-dir dbt_tutorial --target prod
```
