# HW4 Code Implementation Guide

## ✅ Phase 1: Baseline Results

### Completed Runs:
- **Seed 42:** Val BPB = 1.6353 ✅
- **Seed 123:** Running
- **Seed 999:** Running

### Key Metrics (Seed 42):
```
Final Val BPB:    1.6353
Final Loss:       2.7260
Accuracy:         40.19%
Training Time:    95.22 seconds
Peak Memory:      1587.9 MB
Artifact Size:    6.09 MB (int8+lzma) ✅ Fits budget
Tokens Seen:      40.96M (41M budget)
```

**Status:** ⏳ Waiting for seeds 123, 999 to complete, then we can proceed with ablations.

---

## 🔧 Implementation Task 1: Norm Bias

### What It Does
Adds a **learnable bias parameter** to RMSNorm, giving it an extra affine degree of freedom:
- Current: `x = x * weight`
- With bias: `x = x * weight + bias`

### Implementation (3 steps):

#### Step 1: Modify RMSNorm in `nanolm/models/gpt.py`

**Find this:**
```python
class RMSNorm(nn.Module):
    def __init__(self, dim: int, eps: float = 1e-6, affine: bool = True):
        super().__init__()
        self.eps = eps
        self.weight = nn.Parameter(torch.ones(dim)) if affine else None

    def forward(self, x):
        x = x * torch.rsqrt(x.float().pow(2).mean(-1, keepdim=True) + self.eps).to(x.dtype)
        return x * self.weight.to(x.dtype) if self.weight is not None else x
```

**Replace with:**
```python
class RMSNorm(nn.Module):
    def __init__(self, dim: int, eps: float = 1e-6, affine: bool = True, bias: bool = False):
        super().__init__()
        self.eps = eps
        self.weight = nn.Parameter(torch.ones(dim)) if affine else None
        self.bias = nn.Parameter(torch.zeros(dim)) if bias else None

    def forward(self, x):
        x = x * torch.rsqrt(x.float().pow(2).mean(-1, keepdim=True) + self.eps).to(x.dtype)
        if self.weight is not None:
            x = x * self.weight.to(x.dtype)
        if self.bias is not None:
            x = x + self.bias.to(x.dtype)
        return x
```

#### Step 2: Update `make_norm()` function

**Find this:**
```python
def make_norm(kind: str, dim: int, bias: bool):
    if kind == "layernorm":
        return nn.LayerNorm(dim, bias=bias)
    if kind == "rmsnorm":
        return RMSNorm(dim)
    raise ValueError(f"unknown norm {kind!r}")
```

**Replace with:**
```python
def make_norm(kind: str, dim: int, bias: bool):
    if kind == "layernorm":
        return nn.LayerNorm(dim, bias=bias)
    if kind == "rmsnorm":
        return RMSNorm(dim, bias=bias)
    raise ValueError(f"unknown norm {kind!r}")
```

#### Step 3: Verify config support

Check that `model.norm_bias` exists in `config.py`:
```bash
grep -n "norm_bias" nanolm/config.py
```

If not found, add to the GPTConfig class:
```python
norm_bias: bool = False  # Add learnable bias to RMSNorm
```

---

## ⚙️ Implementation Task 2: MoE Mini (Sparse Mixture of Experts)

### What It Does
Adds a **sparse MoE layer** with top-1 routing:
- Increases model capacity by using multiple experts
- Each token routes to only 1 expert (sparse)
- Can only be applied to specific layers

### Implementation (4 steps):

#### Step 1: Create MoELayer class

Add this to `nanolm/models/gpt.py` (after RMSNorm, before make_norm):

```python
class MoELayer(nn.Module):
    """Sparse Mixture of Experts with top-1 routing"""
    def __init__(self, cfg, dim: int, num_experts: int = 2, top_k: int = 1):
        super().__init__()
        self.dim = dim
        self.num_experts = num_experts
        self.top_k = top_k
        
        # Create expert MLPs
        self.experts = nn.ModuleList([
            nn.Sequential(
                nn.Linear(dim, dim * cfg.mlp_mult),
                nn.ReLU() if cfg.mlp == "relu2" else nn.GELU(),
                nn.Linear(dim * cfg.mlp_mult, dim)
            )
            for _ in range(num_experts)
        ])
        
        # Router: maps [B, T, D] -> [B, T, num_experts]
        self.router = nn.Linear(dim, num_experts)
        
    def forward(self, x):
        """
        Args:
            x: [B, T, D]
        Returns:
            out: [B, T, D] (same shape)
        """
        B, T, D = x.shape
        
        # Flatten: [B*T, D]
        x_flat = x.reshape(-1, D)
        
        # Route: [B*T, num_experts]
        logits = self.router(x_flat)
        
        # Top-1 routing
        expert_indices = torch.argmax(logits, dim=-1)  # [B*T]
        
        # Apply experts
        out_flat = torch.zeros_like(x_flat)
        for expert_id in range(self.num_experts):
            mask = expert_indices == expert_id
            if mask.any():
                out_flat[mask] = self.experts[expert_id](x_flat[mask])
        
        # Reshape back: [B, T, D]
        return out_flat.reshape(B, T, D)
```

#### Step 2: Add MoE to GPT class

In the GPT `__init__` method, after creating layers, add MoE:

```python
# After self.blocks = nn.ModuleList(...)
self.moe_blocks = nn.ModuleDict()
if cfg.moe_layers:
    for layer_id in cfg.moe_layers:
        self.moe_blocks[str(layer_id)] = MoELayer(
            cfg, 
            cfg.dim, 
            num_experts=cfg.moe_num_experts,
            top_k=cfg.moe_top_k
        )
```

Then in the forward pass, after each block, check if it has MoE:

```python
x = self.blocks[i](x)
if str(i) in self.moe_blocks:
    x = self.moe_blocks[str(i)](x)
```

#### Step 3: Add config fields

In `config.py`, add to GPTConfig:
```python
moe_layers: list[int] = []           # Layer indices to apply MoE
moe_num_experts: int = 2             # Number of experts
moe_top_k: int = 1                   # Top-k routing (1 for sparse)
moe_capacity_factor: float = 1.0     # Expert capacity multiplier
moe_routing: str = "sparse_top1"     # Routing type
```

#### Step 4: Add causality test

In `tests/test_nanolm.py`, add:

```python
def test_moe_causality():
    """Test that MoE layer produces valid outputs and gradients flow"""
    cfg = Config.load("nanolm/configs/laptop/L5_golf_mini.yaml")
    cfg.moe_layers = [2]
    cfg.moe_num_experts = 2
    
    model = GPT(cfg).to(device)
    
    # Forward pass
    idx = torch.randint(0, cfg.vocab_size, (2, 32)).to(device)
    logits = model(idx)
    loss = logits.sum()
    
    # Backward pass
    loss.backward()
    
    # Check gradients exist
    for name, param in model.named_parameters():
        if "moe" in name:
            assert param.grad is not None, f"No gradient for {name}"
    
    print("✓ MoE causality test passed")
```

---

## 📋 Phase 2: Ablation Plan

After both code implementations are complete, run ablations in this order:

### Without Code Changes (Can run immediately):

**1. RoPE Scaling**
```bash
bash run_hw4.sh rope_scaling
```
- Expected: +0.01-0.03 BPB improvement
- Time: ~3 hours
- Status: ✅ Config ready

**2. SwiGLU**
```bash
bash run_hw4.sh swiglu
```
- Expected: +0.02-0.04 BPB improvement
- Time: ~3 hours
- Status: ✅ Config ready

### After Code Implementations:

**3. Norm Bias** (After Step 1 implementation)
```bash
bash run_hw4.sh norm_bias
```
- Expected: +0.005-0.015 BPB improvement
- Time: ~3 hours
- Status: ⏳ Implementation needed

**4. MoE Mini** (After Step 2 implementation)
```bash
bash run_hw4.sh moe_mini
```
- Expected: +0.03-0.08 BPB improvement
- Time: ~3 hours
- Status: ⏳ Implementation needed

---

## 🗂️ File Locations

**Tutorial Repo (read-only):**
- Code: `/home/010945389@SJSUAD/Documents/hw3-llm/DeepDataMiningLearning/llm/nanolm/`
- Models: `models/gpt.py`
- Config: `config.py`
- Tests: `tests/test_nanolm.py`

**Your HW4 Repo (write):**
- Configs: `/home/010945389@SJSUAD/Documents/hw4-parameter-golf/configs/`
- Results: `/home/010945389@SJSUAD/Documents/hw4-parameter-golf/results/`

---

## ✅ Implementation Checklist

**Norm Bias:**
- [ ] Modify RMSNorm `__init__` to add `bias` parameter
- [ ] Update RMSNorm `forward` to apply bias
- [ ] Update `make_norm()` to pass `bias` to RMSNorm
- [ ] Add `norm_bias` to config.py
- [ ] Test with: `python3 -m pytest nanolm/tests -q -k test_norm`

**MoE Mini:**
- [ ] Create MoELayer class
- [ ] Add MoE to GPT forward pass
- [ ] Add config fields (moe_layers, moe_num_experts, etc.)
- [ ] Add causality test to tests/test_nanolm.py
- [ ] Test with: `python3 -m pytest nanolm/tests -q -k test_moe`

---

**Next:** Implement these changes while baselines 123 and 999 finish running! 🚀

