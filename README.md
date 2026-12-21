# **DeepShop: A Benchmark for Deep Research Shopping Agents**

[![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)](https://www.python.org/downloads/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE.txt)

## ECIR 2027 resources

[Supplementary material (PDF)](./ECIR2027_DeepShop_Supplementary.pdf)

![framework](./assets/framework.jpg)

## 📋 Table of Contents

- [ECIR 2027 resources](#ecir-2027-resources)
- [Abstract](#abstract)
- [Features](#features)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Data Format](#data-format)
- [Shopping Query Evolution](#shopping-query-evolution)
- [Fine-grained and Holistic Evaluation](#fine-grained-and-holistic-evaluation)
- [Evaluation Metrics](#evaluation-metrics)
- [Results](#results)
- [API Configuration](#api-configuration)

## Abstract

Web agents for online shopping have shown great promise in automating user interactions across e-commerce platforms. Benchmarks for assessing such agents do not reflect the complexity of real-world shopping scenarios, as they often consist of overly simple queries with deterministic paths, such as "Find iPhone 15." Real shopping scenarios are inherently more layered, involving multi-dimensional product attributes, search filters, and user-specific sorting preferences. 

To address this gap, we introduce **DeepShop**, a benchmark designed to evaluate web agents in complex and realistic online shopping environments. DeepShop comprises three key components:

1. **Query diversity evolution**: Starting from real user queries, we generate diverse queries across five popular online shopping domains.
2. **Query complexity evolution**: We further evolve these queries to increase complexity, considering product attributes, search filters, and sorting preferences, and classify them into three levels: easy, medium, and hard, based on the number of evolutions.
3. **Fine-grained and holistic evaluation**: We propose an automated evaluation framework that assesses agent performance in terms of fine-grained aspects (product attributes, search filters, and sorting preferences) and reports the overall success rate through holistic evaluation.

We conduct a systematic evaluation of retrieval-augmented generation (RAG) methods, web agents, and deep research systems. Results show that RAG struggles with complex queries due to its lack of web interaction, while other methods face significant challenges with filters and sorting preferences, leading to low overall success rates. We also perform cross-category, complexity-based evaluations and error analyses to support the advancement of deep research shopping agents.

## Features

- 🛒 **Multi-domain Coverage**: Supports 5 popular shopping categories (Books, Electronics, Home, Fashion, Sports)
- 🔄 **Query Evolution Pipeline**: Two-stage evolution process for realistic and complex shopping scenarios
- 📊 **Fine-grained Evaluation**: Automated assessment across product attributes, filters, and sorting preferences
- 🎯 **Difficulty Levels**: Queries classified into easy, medium, and hard based on complexity
- 🤖 **Agent Benchmarking**: Comprehensive evaluation framework for web agents and RAG systems
- 📈 **Holistic Assessment**: Overall success rate evaluation with detailed error analysis

## Project Structure

```
DeepShop/
├── ECIR2027_DeepShop_Supplementary.pdf  # ECIR 2027 supplementary material
├── assets/                          # Project images and diagrams
│   ├── evolution.jpg               # Query evolution pipeline diagram
│   └── framework.jpg               # Overall framework diagram
├── data/                           # Dataset files
│   ├── deepshop_evol_600_subquery.jsonl    # Subquery breakdown data
│   ├── deepshop_evol_600.jsonl             # Main evolved dataset
│   ├── deepshop_filter_150.jsonl           # 150 evaluation tasks
│   └── shopping_seed.jsonl                 # Seed queries
├── scripts/                        # Execution scripts
│   └── run_data_evolution.sh       # Data evolution pipeline
├── src/                           # Source code
│   ├── data_process/              # Data processing modules
│   │   ├── break_subquery.py      # Subquery decomposition
│   │   ├── complex_evolution.py   # Complexity evolution
│   │   ├── diverse_evolution.py   # Diversity evolution
│   │   ├── openai_access.py       # OpenAI API integration
│   │   └── query_evolution.py     # Main evolution pipeline
│   └── evaluation/
│       └── evaluation_common.py   # Evaluate saved trajectories by task ID
├── requirements.txt               # Python dependencies
└── README.md                     # This file
```

## Installation

### Prerequisites

- Python 3.8 or higher
- OpenAI API key (for query evolution and evaluation)

### Setup

1. **Clone the repository**:

   ```bash
   git clone https://github.com/youganglyu/DeepShop.git
   cd DeepShop
   ```

2. **Install dependencies**:

   ```bash
   pip install -r requirements.txt
   ```

3. **Configure API credentials**:
   Copy the template if you do not already have a local `.env` file.

   ```bash
   cp -n .env.example .env
   ```

   Set `OPENAI_API_KEY` in `.env`. Uncomment and set `OPENAI_BASE_URL` only if you use a custom endpoint. Git ignores your local `.env` file.

## Quick Start

### 1. Prepare your agent trajectories

`src/evaluation/evaluation_common.py` is the only evaluation entry point. It reads saved agent trajectories for all 150 tasks in `data/deepshop_filter_150.jsonl` by default. You can supply another task file with `--dataset`.

Choose a run name such as `my-run`. For each task, save the agent's messages and screenshots under `results/my-run/task<ID>/`, replacing `<ID>` with the exact dataset ID. For instance, the directory for `Amazon--31` is `results/my-run/taskAmazon--31/`.

- `interact_messages.json` must contain a nonempty JSON array of messages with a `content` field. The evaluator looks for `Action: ANSWER; [answer text]` in the last message.
- Answered tasks require at least one numbered screenshot, such as `screenshot1.png`. The evaluator uses the last 15 screenshots by default.

### 2. Validate and evaluate

Check the dataset and trajectories offline with the Python standard library. This command makes no API calls and writes no results.

```bash
python3 src/evaluation/evaluation_common.py --run-name my-run --dry-run
```

After configuring your API key, run the evaluation.

```bash
python3 src/evaluation/evaluation_common.py --run-name my-run
```

Use `--results-dir` to specify a different parent directory for your runs. See [Results](#results) for the output files.

## Data Format

### Query Structure

Each query in the dataset follows this JSON structure:

```json
{
  "web_name": "Amazon",
  "id": "Amazon--14",
  "ques": "Find the new surge protector on Amazon with 6 to 8 outlets under 25 dollars with customer reviews above 4+ stars.",
  "web": "https://www.amazon.com/?language=en_US&currency=USD",
  "attribute": "New surge protector with 6 to 8 outlets under 25 dollars",
  "filter": "Surge protector with customer reviews above 4+ stars",
  "sort": "None",
  "category": "Electronics",
  "difficulty": "easy"
}
```

### Field Descriptions

- **web_name**: Target e-commerce platform
- **id**: Unique query identifier
- **ques**: Full query text
- **web**: Target website URL
- **attribute**: Product attribute requirements
- **filter**: Search filter requirements
- **sort**: Sorting preference requirements
- **category**: Product category
- **difficulty**: Query difficulty level (easy/medium/hard)

## Shopping Query Evolution

![evolution](./assets/evolution.jpg)

The query evolution pipeline in *DeepShop* is designed to simulate realistic and increasingly complex online shopping behaviors through a two-stage process: **query diversity evolution** and **query complexity evolution**.

### Stage 1: Query Diversity Evolution

- Starts with 50 real-world seed queries from existing benchmarks (Mind2Web-Live and WebVoyager)
- Expands using GPT-4o to cover five popular product categories: Books, Electronics, Home, Fashion, and Sports
- Each seed query is rewritten to target a different domain, creating a balanced and representative dataset

### Stage 2: Query Complexity Evolution

Each diversified query is progressively enhanced across three dimensions:

- **Product attributes** (e.g., brand, color, size)
- **Search filters** (e.g., rating thresholds, shipping policies)
- **Sorting preferences** (e.g., lowest price, highest rating)

Enhancements are applied iteratively in five rounds, with one dimension randomly selected in each iteration, resulting in queries of varying difficulty levels.

### Execution

Query evolution is optional. The script regenerates `data/deepshop_evol_600.jsonl` and `data/deepshop_evol_600_subquery.jsonl`. The 150 evaluation tasks are distributed separately in `data/deepshop_filter_150.jsonl`.

```bash
sh ./scripts/run_data_evolution.sh
```

## Fine-grained and Holistic Evaluation

The evaluation pipeline comprehensively assesses web agents' ability to handle complex online shopping tasks through a two-stage protocol:

### Stage 1: Fine-grained Evaluation

Each query is decomposed into three subcomponents:

- **Product attributes**
- **Search filters** 
- **Sorting preferences**

Using GPT-4o, each agent's result is automatically assessed against these subqueries by comparing the agent's final outputs and screenshots with the specified requirements, with binary labels ("Success" or "Not Success") assigned for each subgoal.

### Stage 2: Holistic Task Success Evaluation

The evaluator joins attribute, filter, and sort results by task ID. Each dimension must contain exactly one record for every task in the dataset. A task succeeds only when all applicable requirements pass. A missing final answer counts as a failure for each applicable requirement. A missing trajectory stops evaluation.

## Evaluation Metrics

### Fine-grained Metrics

1. **Attribute Success Rate**: Percentage of correctly identified product attributes
2. **Filter Success Rate**: Percentage of correctly applied search filters
3. **Sort Success Rate**: Percentage of correctly implemented sorting preferences

### Holistic Metrics

1. **Overall Success Rate**: Percentage of queries where all requirements are met
2. **Category-wise Performance**: Success rates across different product categories
3. **Difficulty-wise Performance**: Success rates across easy/medium/hard queries

### Cross-category Analysis

- Performance comparison across Books, Electronics, Home, Fashion, and Sports
- Domain-specific challenges and capabilities assessment

## Results

The evaluator writes four JSON files under `results/evaluations/<run-name>/` by default.

- `attribute.json`, `filter.json`, and `sort.json` contain per-task verdicts and success rates over applicable tasks.
- `overall.json` contains the combined verdict for each task and the success rate over the full dataset.

The evaluator preserves existing result files. To score the same trajectories again, specify a new directory with `--output-dir`.

## API Configuration

### OpenAI API Setup

1. **Get API Key**: Obtain your OpenAI API key from [OpenAI Platform](https://platform.openai.com/)

2. **Environment Variables**: Set up your `.env` file:

   ```bash
   OPENAI_API_KEY=sk-your-api-key-here
   OPENAI_BASE_URL=https://api.openai.com/v1  # Optional
   ```

### Custom API Endpoints

If using custom API endpoints (e.g., Azure OpenAI), configure the base URL in your `.env` file:

```bash
OPENAI_BASE_URL=https://your-resource.openai.azure.com/openai/deployments/your-deployment
```

## License

This project is licensed under the MIT License.

## Acknowledgments

- Built upon existing benchmarks: Mind2Web-Live and WebVoyager
- Powered by OpenAI GPT-4o for query evolution and evaluation
- Community contributions and feedback

**Note**: This benchmark is designed for research purposes. Please ensure compliance with e-commerce platforms' terms of service when using web agents for evaluation.

## Citation

If you use DeepShop in your research, please cite [our paper](https://arxiv.org/abs/2506.02839).

```bibtex
@inproceedings{lyu2027deepshop,
  title     = {{DeepShop}: A Benchmark for Deep Research Shopping Agents},
  author    = {Lyu, Yougang and Zhang, Xiaoyu and Yan, Lingyong and
               de Rijke, Maarten and Ren, Zhaochun and Chen, Xiuying},
  booktitle = {European Conference on Information Retrieval ({ECIR})},
  year      = {2027},
  publisher = {Springer},
  url       = {https://arxiv.org/abs/2506.02839}
}
```
