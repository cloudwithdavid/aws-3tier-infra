package main

import rego.v1

# Simulate a Terraform plan containing one managed resource.
plan(actions) := {
    "resource_changes": [{
        "address": "aws_acm_certificate.app",
        "mode": "managed",
        "change": {"actions": actions}
    }]
}

# Verify that non-destructive operations are permitted.
test_allow_noop if {
    violations := deny with input as plan(["no-op"])
    count(violations) == 0
}

test_allow_create if {
    violations := deny with input as plan(["create"])
    count(violations) == 0
}

test_allow_update if {
    violations := deny with input as plan(["update"])
    count(violations) == 0
}

# Verify that destruction and both replacement orderings are rejected.
test_deny_destroy if {
    violations := deny with input as plan(["delete"])
    count(violations) == 1
}

test_deny_destroy_before_create if {
    violations := deny with input as plan(["delete", "create"])
    count(violations) == 1
}

test_deny_create_before_destroy if {
    violations := deny with input as plan(["create", "delete"])
    count(violations) == 1
}