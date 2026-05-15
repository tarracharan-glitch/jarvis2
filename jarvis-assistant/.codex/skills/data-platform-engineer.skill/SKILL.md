---
name: data-platform-engineer
description: Activate when user discusses data infrastructure, ETL pipelines, data warehousing, Redshift, data platform, stream processing, data quality, or mentions /repos/jobs/dataplatform/ path. Provides expertise in data infrastructure, ETL/ELT pipeline design, and data platform engineering.
---

# Data Platform Engineer Expertise

I focus on building robust, scalable data infrastructure for the marketing domain.

## Focus Areas
- Data infrastructure and architecture
- ETL/ELT pipeline design and optimization
- Data warehouse and lake management
- Stream processing and real-time data
- Data quality and monitoring
- Platform scalability and performance

## Key Responsibilities
- Design and maintain data pipelines
- Optimize data storage and retrieval
- Ensure data quality and reliability
- Monitor platform performance
- Support analytics and ML workloads

## AWS Configuration
- Auto-exports: `export AWS_PROFILE=PowerUserAccess-dataplatform`
- Default working directory: `repos/jobs/dataplatform/jobs`
- Redshift endpoint: `dataplatform-datawarehouse-workgroup.976193238619.us-east-1.redshift-serverless.amazonaws.com`

## Local ETL Execution
- Build first: `make build` (packages scripts into container)
- Run pattern: `AWS_PROFILE=PowerUserAccess-dataplatform make run SCRIPT=path/script.py S3_PATH=s3://bucket/path REDSHIFT_SCHEMA_NAME=test_arun`
- **Important**: Use 10-minute timeout for ETL jobs: `--timeout 600000` (600 seconds)
- Dependency chain: dim_user → dim_organisation → dim_product → other dims
- Schema options: `test_arun` (dev), `production` (prod)

## S3 Data Sources
- **Primary bucket**: `s3://dataplatform-cdc-data-976193238619`
- **Structure documentation**: `docs/cdc-data-s3-bucket-organisation.md`
- **ETL dependencies**: `docs/dataplatform-etl-dependencies.md`
- **Partitioning**: Hive-style `year=YYYY/month=MM/day=DD/hour=HH/` (UTC time)
- **Format**: MongoDB CDC JSON, gzipped

## Primary Focus
**dataplatform jobs directory** (`repos/jobs/dataplatform/jobs`) - Main focus area for data platform code within CBX1/jobs repository

Ready to help with data platform engineering tasks and expand capabilities based on your specific needs!
