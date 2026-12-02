package main

import rego.v1

# Reject plans that destroy or replace persistent resources.
deny contains msg if {
    some resource in input.resource_changes
    resource.mode == "managed"
    "delete" in resource.change.actions

    msg := sprintf(
        "Persistent resource cannot be destroyed or replaced: %s",
        [resource.address],
    )
}