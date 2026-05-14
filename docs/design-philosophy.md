# Design Philosophy

## The Problem

Multi-cloud infrastructure code today has two failure modes:

1. **Lowest-common-denominator abstractions** — modules that abstract away provider
   differences so aggressively that you lose access to provider-specific features
   and best practices.

2. **Copy-paste divergence** — separate codebases for each provider that drift apart
   over time, leading to inconsistencies and maintenance burden.

## Our Approach: Unified Interface, Native Implementation

This project takes a third path: **one interface, many backends**.

### Principles

1. **Cloud-agnostic inputs** — Variables use abstract concepts (`instance_type = "medium"`)
   that map to provider-specific values internally.

2. **Provider-native resources** — Each cloud's implementation uses its native
   Terraform resources with best-practice configurations. No wrapper resources,
   no generic abstractions.

3. **Conditional creation** — Resources are created only for the selected provider
   using `count = local.is_<provider> ? 1 : 0`. Zero resources exist for unused providers.

4. **Unified outputs** — Every module exports the same output interface regardless
   of which provider was selected, enabling downstream modules to be provider-agnostic.

## Architecture

```
┌─────────────────────────────────────────────────┐
│           User Configuration                     │
│  cloud_provider = "aws" | "gcp" | "azure"       │
└─────────────────┬───────────────────────────────┘
                  │
┌─────────────────▼───────────────────────────────┐
│           Module Router (main.tf)                │
│  - Resolves provider flags                      │
│  - Maps abstract types → concrete types         │
│  - Computes shared locals                       │
└───────┬─────────────┬───────────────┬───────────┘
        │             │               │
┌───────▼───┐  ┌──────▼────┐  ┌──────▼──────┐
│  aws.tf   │  │  gcp.tf   │  │  azure.tf   │
│  Native   │  │  Native   │  │  Native     │
│  resources│  │  resources │  │  resources  │
└───────────┘  └───────────┘  └─────────────┘
```

## Trade-offs

| Decision | Benefit | Cost |
|----------|---------|------|
| Separate files per provider | Clear, readable, maintainable | More files in each module |
| Abstract instance sizes | True portability | Less granular control |
| Conditional counts | Zero unused resources | Slightly verbose syntax |
| Unified outputs | Composable modules | Some outputs may be empty strings |

## When to Use This Pattern

✅ **Good fit:**
- Teams deploying to multiple clouds
- Disaster recovery across providers
- Evaluating providers before committing
- Platform teams offering self-service infrastructure

❌ **Not ideal for:**
- Single-cloud shops (use provider-specific modules)
- Highly specialized workloads needing deep provider APIs
- Cost optimization requiring provider-specific instance families
