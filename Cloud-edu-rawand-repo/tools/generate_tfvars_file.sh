#!/bin/bash

# Load parameter data from JSON file
param_data_raw=$(cat parameters.json)

# Set the environment name to use
environment="$1"

# Extract the environment-specific parameter data and format as environment variables.
# To loop over values with spaces in it, IFS needs to work only on newlines, not spaces and tabs.
OLDIFS=$IFS
IFS=$'\n'
for p in $( echo "$param_data_raw" | jq -r --arg env "$environment" 'to_entries | map("\(.key)=\(.value[$env])") | .[]'); do export $p; done
IFS=$OLDIFS

# Substitute the parameter values into the template file
template=$(cat terraform.tfvars.baseline)
output_text=$(echo "$template" | envsubst)

# Write the output to a file
outfile_name="terraform.${environment}.tfvars"
echo "$output_text" > "$outfile_name"
