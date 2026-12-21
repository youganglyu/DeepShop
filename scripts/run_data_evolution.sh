#!/bin/bash
set -e

echo "Running query_evolution.py..."
python3 ./src/data_process/query_evolution.py

echo "Running break_subquery.py..."
python3 ./src/data_process/break_subquery.py

echo "Query evolution and subquery decomposition completed."
