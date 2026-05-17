# yuna-comfyui-pulid-flux

RunPod Serverless ComfyUI worker for Yuna identity-control tests.

Base image:

`runpod/worker-comfyui:5.8.5-flux1-dev-fp8`

Adds:

- `ComfyUI_PuLID_Flux_ll`
- PuLID FLUX weights
- EVA CLIP
- FaceNet VGGFace2 checkpoint

Deploy with RunPod GitHub Integration:

1. Create a GitHub repository with this folder as the repository root.
2. In RunPod, connect GitHub under Settings -> Connections.
3. Create a new Serverless endpoint from this repository.
4. Keep workers at zero while idle.
5. Run exactly one approved Yuna identity test.

