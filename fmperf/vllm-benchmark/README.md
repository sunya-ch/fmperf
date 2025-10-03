# Running VLLM Benchmark (as a client)

Before start, set the namespace to `NAMESPACE` variable.

1. Prepare secret

    set the hugging face token in `HF_TOKEN`, then run the following command to deploy K8s secret

    ```sh
    export HF_TOKEN_BASE64=$(echo -n "$HF_TOKEN" | base64)
    envsubst < secret.yaml.template | kubectl apply -n $NAMESPACE -f -
    ```

2. Deploy vllm-bash deployment

    Update `VLLM_ENDPOINT` in `deploy.yaml` as needed to the target vllm model service.

    ```sh
    kubectl apply -n $NAMESPACE -f deploy.yaml
    ```

3. Run the bench serve command inside the vllm-bash pod.

    ```sh
    # Check available MODEL by 
    #   curl ${VLLM_ENDPOINT}/v1/models
    export MODEL="RedHatAI/Llama-3.2-3B-Instruct-FP8-dynamic"

    vllm bench serve \
    --label my_benchmark_run \
    --model ${MODEL} \
    --base-url ${VLLM_ENDPOINT} \
    --dataset-path /tmp/dataset/ShareGPT_V3_unfiltered_cleaned_split.json \
    --dataset-name sharegpt \
    --request-rate 4 \
    --num-prompts 1000
    ```

Example output:

```
INFO 10-02 19:17:34 [__init__.py:241] Automatically detected platform cuda.
Namespace(subparser='bench', bench_type='serve', dispatch_function=<function BenchmarkServingSubcommand.cmd at 0x7fefe437bc40>, seed=0, num_prompts=1000, dataset_name='sharegpt', no_stream=False, dataset_path='/tmp/dataset/ShareGPT_V3_unfiltered_cleaned_split.json', custom_output_len=256, custom_skip_chat_template=False, sonnet_input_len=550, sonnet_output_len=150, sonnet_prefix_len=200, sharegpt_output_len=None, random_input_len=1024, random_output_len=128, random_range_ratio=0.0, random_prefix_len=0, hf_subset=None, hf_split=None, hf_output_len=None, prefix_repetition_prefix_len=256, prefix_repetition_suffix_len=256, prefix_repetition_num_prefixes=10, prefix_repetition_output_len=128, endpoint_type='openai', label='my_benchmark_run', backend='vllm', base_url='http://infra-pd-inference-gateway-istio.llm-d-pd.svc:80', host='127.0.0.1', port=8000, endpoint='/v1/completions', max_concurrency=None, model='RedHatAI/Llama-3.2-3B-Instruct-FP8-dynamic', tokenizer=None, use_beam_search=False, logprobs=None, request_rate=4.0, burstiness=1.0, trust_remote_code=False, disable_tqdm=False, profile=False, save_result=False, save_detailed=False, append_result=False, metadata=None, result_dir=None, result_filename=None, ignore_eos=False, percentile_metrics='ttft,tpot,itl', metric_percentiles='99', goodput=None, top_p=None, top_k=None, min_p=None, temperature=None, tokenizer_mode='auto', served_model_name=None, lora_modules=None, ramp_up_strategy=None, ramp_up_start_rps=None, ramp_up_end_rps=None, ready_check_timeout_sec=600)
tokenizer_config.json: 54.5kB [00:00, 162MB/s]
tokenizer.json: 100%|█████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████| 17.2M/17.2M [00:01<00:00, 10.2MB/s]
special_tokens_map.json: 100%|████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████| 296/296 [00:00<00:00, 4.63MB/s]
Starting initial single prompt test run...
Waiting for endpoint to become up in 600 seconds
 |                                                                                                                                                                                                                                  | 00:00 elapsed, 60:17:11 remaining
Initial test run completed. Starting main benchmark run...
Traffic request rate: 4.0
Burstiness factor: 1.0 (Poisson process)
Maximum request concurrency: None
100%|██████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████████| 1000/1000 [04:10<00:00,  3.99it/s]
============ Serving Benchmark Result ============
Successful requests:                     1000
Request rate configured (RPS):           4.00
Benchmark duration (s):                  250.60
Total input tokens:                      215196
Total generated tokens:                  189254
Request throughput (req/s):              3.99
Output token throughput (tok/s):         755.21
Total Token throughput (tok/s):          1613.93
---------------Time to First Token----------------
Mean TTFT (ms):                          77.68
Median TTFT (ms):                        74.37
P99 TTFT (ms):                           123.41
-----Time per Output Token (excl. 1st token)------
Mean TPOT (ms):                          2.60
Median TPOT (ms):                        2.58
P99 TPOT (ms):                           3.01
---------------Inter-token Latency----------------
Mean ITL (ms):                           2.64
Median ITL (ms):                         2.52
P99 ITL (ms):                            5.56
==================================================
```

### Add more metrics to DCGM exporter

1. Deploy custom DCGM configmap

    Edit `dcgm_config.yaml` as needed, then run
    
    ```sh
    kubectl apply -f dcgm_config.yaml
    ```

2. Update gpuclusterpolicy to refer to the deployed configmap

    ```sh
    kubectl edit clusterpolicies.nvidia.com gpu-cluster-policy
    ```

    Modify as below

    ```yaml
    spec:
        dcgmExporter:
            config:
                name: console-plugin-nvidia-gpu # <-- add configmap name here
    ```
