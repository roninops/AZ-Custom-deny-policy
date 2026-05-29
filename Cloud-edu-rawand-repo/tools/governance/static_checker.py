#!/usr/bin/env python3
import re, sys

filepath = sys.argv[1] if len(sys.argv) > 1 else "main.tf"

# Læs filen og fjern kommentarlinjer
lines = open(filepath).readlines()
content = "".join(line for line in lines if not line.strip().startswith("#"))

# Find alle VM ressource navne
vms = re.findall(r'resource "azurerm_windows_virtual_machine" "(\w+)"', content)

if not vms:
    print("Ingen Windows VM ressourcer fundet.")
    sys.exit(1)

for vm in vms:
    print(f"\nChecker VM: {vm}")

    start = content.index(f'"azurerm_windows_virtual_machine" "{vm}"')
    block = content[start:start+1000]

    checks = {
        "patch_mode":                '"AutomaticByPlatform"',
        "patch_assessment_mode":     '"AutomaticByPlatform"',
        "provision_vm_agent":        "true",
        "automatic_updates_enabled": "true",
    }

    for param, expected in checks.items():
        match = re.search(rf'{param}\s*=\s*(\S+)', block)
        if not match:
            print(f"  FAIL - {param} mangler")
        elif match.group(1).strip('"') != expected.strip('"'):
            print(f"  FAIL - {param} = {match.group(1)}  (forventet {expected})")
        else:
            print(f"  PASS - {param}")