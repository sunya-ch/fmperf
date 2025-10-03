#!/bin/bash

export MODEL="RedHatAI/Llama-3.2-3B-Instruct-FP8-dynamic"

vllm bench serve \
  --label my_benchmark_run \
  --model ${MODEL} \
  --base-url ${VLLM_ENDPOINT} \
  --dataset-path /tmp/dataset/ShareGPT_V3_unfiltered_cleaned_split.json \
  --dataset-name sharegpt \
  --request-rate 4 \
  --num-prompts 1000
