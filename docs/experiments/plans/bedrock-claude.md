---
summary: "Plan guided Claude setup on Amazon Bedrock with AWS IAM credentials"
owner: "openclaw"
status: "draft"
last_updated: "2026-12-13"
title: "Claude on Amazon Bedrock"
---

# Claude on Amazon Bedrock

Some organizations require model requests to go through an approved AWS account and
region. An operator should be able to select Claude on Bedrock using an AWS role or
profile without creating or storing a direct Anthropic API key.

## Available today

The [Amazon Bedrock guide](/bedrock) covers manual setup and automatic discovery.
OpenClaw already supports the `amazon-bedrock` provider, the
`bedrock-converse-stream` API and `aws-sdk` authentication. Run
`openclaw models status` on the gateway host to check the resolved model,
fallbacks and reported credential source. A source label alone cannot prove
that the role can invoke a particular model.

The wizard, diagnostic checks and policy controls below are proposals.
AWS administrators retain control of model access, identity, audit logging
and network policy.

## Guided setup

1. Offer **Claude on Amazon Bedrock** in `openclaw onboard`. Explain which
   credentials the gateway process can use. Allow a named profile or the
   default AWS SDK credential chain, including a workload role.
2. Show the effective AWS region and ask the operator to confirm it. Keep
   discovery and inference regions consistent. A discovery override alone
   does not configure the SDK used for inference.
3. List available Claude models when permitted. Accept a model or inference
   profile ID manually if discovery is disabled or the role cannot list models.
4. Preview the selected region, model and credential source label. On
   confirmation, preserve existing provider entries and set
   `agents.defaults.model.primary` to `amazon-bedrock/<model-id>`. Use
   `auth: "aws-sdk"` and `api: "bedrock-converse-stream"` for the provider.
   Never prompt for a vendor key or copy AWS secrets into the model config.
5. Explain how to supply the chosen profile and region to the gateway service.
   Offer an explicit, optional inference check and disclose that it may incur
   AWS charges. Cancelling setup must leave the existing config unchanged.

## Doctor checks

When the selected model uses Bedrock, have `openclaw doctor` report the
effective region and warn if a default was inferred. Distinguish an expired
profile from a missing region, a denied discovery request, an inaccessible
model and an invalid model ID. A workload role may work without credential
environment variables. Avoid treating their absence as a failed login.

Show only source labels and remediation steps. Keep credential values, tokens,
request bodies and prompt text out of diagnostics. Do not invoke a model during
a routine diagnostic check.

## Optional provider policy

A future opt-in policy could reject direct Anthropic providers in primary
models, per-agent overrides and fallbacks. Define its scope before enabling it.
Bedrock selection alone leaves other routes and tools available. Provisioning
AWS identities, granting model access and enforcing network boundaries remain
outside this project.

## Acceptance tests

- Exercise profile, workload role and temporary credential paths with mocked
  SDK providers. Assert that status and errors never include credential values.
- Verify that a denied list request still permits manual model entry. Test
  region mismatches, bad IDs, cancellation and preservation of unrelated config.
- Use an approved AWS account for a separate manual check. With no direct
  Anthropic key, confirm the selected Bedrock model can stream a response and
  complete a tool call. Confirm the expected account and region in AWS logs
  where logging is configured.
