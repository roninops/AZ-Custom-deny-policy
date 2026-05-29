# enveriomne arguments passed from the command line
$env = $args[0]

# Load parameter data from JSON file
$param_data_raw = Get-Content -Raw "..\parameters.json" | ConvertFrom-Json


# load base parameter values into the template file
$template = Get-Content -Raw "..\terraform.tfvars.baseline"

# Extract the environment-specific parameter data and replace environment variables in template file
foreach ($entry in ($param_data_raw | Get-Member -MemberType NoteProperty)) {
    $envVarName = $entry.Name
    $envVarValue = $param_data_raw.$envVarName.$env
    
    ForEach ($l in $template) {
        # Check if the line contains $envVarName and also not contains the character '"'
        if ($l -match $envVarName -and $l -notmatch '"') {
           $envVarValueList = $envVarValue -join '","'
           $envVarValue = '["' + $envVarValueList + '"]'
        }
    }  

    $template = $template.replace('$'+$envVarName, $envVarValue)}

# Write output to a file
$outfile_name = "..\terraform.${env}.tfvars"
Write-Output "Output file -> $outfile_name"
$template | Set-Content -Path $outfile_name