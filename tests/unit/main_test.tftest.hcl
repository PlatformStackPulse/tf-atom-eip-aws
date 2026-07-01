# Unit Tests for tf-atom-eip-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (tf-label id string, resource
# counts, and enabled flag pass-throughs). Computed attributes such as the
# EIP allocation_id / public_ip are unknown under a mock provider, so they
# are intentionally not asserted on.
#
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"
}

# ---------------------------------------------------------------------------
# Test: module creates the EIP when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled == true by default"
  }

  assert {
    condition     = length(aws_eip.this) == 1
    error_message = "Exactly one aws_eip resource should be planned when enabled"
  }

  assert {
    condition     = aws_eip.this[0].domain == "vpc"
    error_message = "EIP must be allocated in the VPC domain"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled == false when disabled"
  }

  assert {
    condition     = length(aws_eip.this) == 0
    error_message = "No aws_eip resources should be planned when disabled"
  }

  assert {
    condition     = output.id == null
    error_message = "id output must be null when the module is disabled"
  }
}
