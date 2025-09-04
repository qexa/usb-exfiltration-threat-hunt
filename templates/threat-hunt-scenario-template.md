# Threat Hunt Scenario Template

## Reason for the Hunt
(Management directive, regulatory requirement, recent CVE/news, unusual behavior, etc.)

## Threat Scenario
(Describe who, what, where, when, why, and how)

## Steps the "Bad Actor" Took
1.
2.
3.

## Log Sources & Expected Events
- Windows Security:
- Windows System:
- EDR / AV:
- Network / Proxy:

## Indicators of Compromise (IoCs)
- File paths:
- Process names / hashes:
- Registry keys:
- Network IoCs (domains, IPs, URIs):

## Hypothesis
(If X happens, then we should see Y in telemetry Z)

## Hunt Queries (KQL / Sigma / SPL)
```kql
// Query 1
```

## Detection Opportunity
(What analytic(s) or correlation rules can we build?)

## Expected Outcome
(What we expect to learn / detect and how to validate)
