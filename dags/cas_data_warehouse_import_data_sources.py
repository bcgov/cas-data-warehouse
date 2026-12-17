# -*- coding: utf-8 -*-
from dag_configuration import default_dag_args
from trigger_k8s_cronjob import trigger_k8s_cronjob
from airflow.sdk import dag, task
from datetime import datetime, timezone
import os


START_DATE = datetime(2025, 5, 1, tzinfo=timezone.utc)
DATA_WAREHOUSE_IMPORT_DAG_NAME = 'cas_data_warehouse_import_data_sources'

namespace = os.getenv('CIIP_NAMESPACE')

import_data_sources_args = {
    **default_dag_args,
    'start_date': START_DATE,
    'is_paused_upon_creation': False
}

DATA_WAREHOUSE_IMPORT_DAG_DOC = """
Import data sources into CAS Data Warehouse.
"""

@dag(
    dag_id=DATA_WAREHOUSE_IMPORT_DAG_NAME,
    default_args=import_data_sources_args,
    schedule="0 8 * * *",
    start_date=START_DATE,
    catchup=False,
    doc_md=DATA_WAREHOUSE_IMPORT_DAG_DOC,
)
def import_data_sources():
    
    @task(trigger_rule="all_done")
    def swrs_import_step():
        trigger_k8s_cronjob('cas-data-warehouse-swrs-import', namespace)

    @task(trigger_rule="all_done")
    def bciers_import_step():
        trigger_k8s_cronjob('cas-data-warehouse-bciers-import', namespace)

    @task(trigger_rule="all_done")
    def refresh_curated_schema_step():
        trigger_k8s_cronjob('cas-data-warehouse-refresh-curated-schema', namespace)

    swrs_import_step() >> bciers_import_step() >> refresh_curated_schema_step()

import_data_sources()
